// (C) 2001-2026 Altera Corporation. All rights reserved.
// Your use of Altera Corporation's design tools, logic functions and other 
// software and tools, and its AMPP partner logic functions, and any output 
// files from any of the foregoing (including device programming or simulation 
// files), and any associated documentation or information are expressly subject 
// to the terms and conditions of the Altera Program License Subscription 
// Agreement, Altera IP License Agreement, or other applicable 
// license agreement, including, without limitation, that your use is for the 
// sole purpose of programming logic devices manufactured by Altera and sold by 
// Altera or its authorized distributors.  Please refer to the applicable 
// agreement for further details.


`timescale 1 ps / 1 ps

module eth_f_packet_client_tx_interface #(
        parameter ENABLE_PTP        = 0,
        parameter PKT_CYL           = 0,
        parameter PTP_FP_WIDTH      = 0,
        parameter CLIENT_IF_TYPE    = 0,        // 0:Segmented; 1:AvST;
        parameter DATA_BCNT         = 8,
        parameter CTRL_BCNT         = 2,
        parameter PTP_BCNT          = 2,
        parameter WORDS             = 8,
        parameter AVST_EMPTY_WIDTH  = 6,
        parameter ENA_CRC_GAP_DA    = 1
    ) (
        input  logic        clk,
        input  logic        rst,
        input  logic        tx_en,

        output logic                         data_req,
        input  logic                         din_vld,
        input  logic [DATA_BCNT*8-1:0]       data_bus,
        input  logic [CTRL_BCNT*8-1:0]       ctrl_bus,
        input  logic [PTP_BCNT*8-1:0]        ptp_bus,

        //---packet interface---Segmented Client Interface---
        input  logic                         tx_mac_ready,
        output logic                         tx_mac_valid,
        output logic [WORDS-1:0]             tx_mac_inframe,
        output logic [WORDS*3-1:0]           tx_mac_eop_empty,
        output logic [WORDS*64-1:0]          tx_mac_data,
        output logic [WORDS-1:0]             tx_mac_error,
        output logic [WORDS-1:0]             tx_mac_skip_crc,

        //---packet interface---Avst Client Interface---MAC SOP-Aligned Client interface---
        input  logic                         tx_ready,
        output logic                         tx_valid,
        output logic                         tx_sop,
        output logic                         tx_eop,
        output logic [AVST_EMPTY_WIDTH-1:0]  tx_empty,
        output logic [WORDS*64-1:0]          tx_data,
        output logic                         tx_error,
        output logic                         tx_skip_crc,

        // PTP Command Interface, driving to DUT
        output logic [PKT_CYL*1-1:0]         ptp_ins_ets,
        output logic [PKT_CYL*1-1:0]         ptp_ins_cf,
        output logic [PKT_CYL*1-1:0]         ptp_ins_zero_csum,
        output logic [PKT_CYL*1-1:0]         ptp_ins_update_eb,
        output logic [PKT_CYL*16-1:0]        ptp_ins_ts_offset,
        output logic [PKT_CYL*16-1:0]        ptp_ins_cf_offset,
        output logic [PKT_CYL*16-1:0]        ptp_ins_csum_offset,
        output logic [PKT_CYL*1-1:0]         ptp_p2p,
        output logic [PKT_CYL*1-1:0]         ptp_asym,
        output logic [PKT_CYL*1-1:0]         ptp_asym_sign,
        output logic [PKT_CYL*7-1:0]         ptp_asym_p2p_idx,
        output logic [PKT_CYL*1-1:0]         ptp_ts_req,
        output logic [PKT_CYL*PTP_FP_WIDTH-1:0]  ptp_fp,

        //---csr interface---
        input  logic          stat_tx_cnt_clr,
		output logic          stat_tx_lat_sop,
        output logic          stat_tx_cnt_vld,
        output logic [7:0]    stat_tx_sop_cnt,
        output logic [7:0]    stat_tx_eop_cnt,
        output logic [7:0]    stat_tx_err_cnt,
        input logic  [48:0]   cfg_rom_dest_addr,
        input logic  [31:0]   cfg_rom_crc_pktgap
);

//---------------------------------------------
logic data_valid, tx_wr;
logic tx_vld, tx_vld_avst, tx_vld_seg, tx_mac_ready_t, tx_mac_valid_t, tx_valid_t, tx_ready_t ;
logic tx_en_reg;
		  
assign tx_vld = (CLIENT_IF_TYPE==0) ? tx_vld_seg : tx_vld_avst;

//---------------------------------------------
//assign data_req     = !data_valid | (!din_vld & tx_vld);
assign data_req     = (tx_vld | !data_valid) & tx_en_reg;
assign tx_wr        = din_vld & (!data_valid | tx_vld) & tx_en_reg; 
assign tx_valid_t     = data_valid & tx_ready_t;
assign tx_mac_valid_t = data_valid & tx_mac_ready_t;

always @ (posedge clk) begin
    if (rst)              data_valid <= 1'b0;
    else if (tx_wr)       data_valid <= 1'b1;
    else if (tx_vld)      data_valid <= 1'b0;
end

always @ (posedge clk) begin
    if (rst)              tx_en_reg <= 1'b0;
    else 						tx_en_reg <= tx_en;
end

generate 
  if (CLIENT_IF_TYPE == 0) begin:SEG 
    //---------------------------------------------
    ///---Segmented IF---
    //---------------------------------------------
    localparam  SEG_SOP_POS          = 0;
    localparam  SEG_EOP_POS          = 1;
    localparam  SEG_SKIP_CRC_POS     = 3;
    localparam  SEG_INFRAME_POS      = 8;
    localparam  SEG_INFRAME_WIDTH    = WORDS*1;
    localparam  SEG_EOP_EMPTY_POS    = SEG_INFRAME_POS + SEG_INFRAME_WIDTH;
    localparam  SEG_EOP_EMPTY_WIDTH  = WORDS*3;
    localparam  SEG_ERR_POS          = SEG_EOP_EMPTY_POS + SEG_EOP_EMPTY_WIDTH;
    localparam  SEG_ERR_WIDTH        = WORDS*1;
    //---------------------------------------------

    logic [WORDS*64-1:0] tx_mac_data_t;
    logic [WORDS-1:0] tx_mac_error_t, tx_mac_skip_crc_t, tx_mac_inframe_t;
    logic [WORDS*3-1:0] tx_mac_eop_empty_t;
    logic tx_mac_sop, tx_mac_eop;


    if (ENABLE_PTP == 0 & ENA_CRC_GAP_DA == 1) begin : SEG_GAP_DA_CRC_GEN

    logic ready_en;
    logic [4:0] ready_cnt;

    eth_f_seg_crc_da_tx_cal #(
        .NUM_SEG(WORDS)
    ) crc32_cal_da (
        .clk(clk),
        .rst(rst),
        .ena(cfg_rom_crc_pktgap[16]),
        .i_data(tx_mac_data_t),
        .i_empty(tx_mac_eop_empty_t),
        .i_inframe(tx_mac_inframe_t),
        .i_vld(tx_vld_seg),
        .i_ready(tx_mac_ready),
        .i_skip_crc(tx_mac_skip_crc_t),
        .i_error(tx_mac_error_t),
        .i_cfg_rom_dest_addr(cfg_rom_dest_addr),
        .o_data(tx_mac_data),
        .o_inframe(tx_mac_inframe),
        .o_error(tx_mac_error),
        .o_empty(tx_mac_eop_empty),
        .o_vld(tx_mac_valid),
        .o_ready(tx_mac_ready_t),
        .o_skip_crc(tx_mac_skip_crc)
    );

// Insert packet/cycle gap
    always_ff @(posedge clk) begin
        if (rst) begin
            ready_cnt           <= '0;
            ready_en            <= '0;
        end 
        else if (tx_mac_ready_t) begin
            if (tx_mac_eop & ready_en) begin
                ready_cnt           <= 1'b1;
                ready_en            <= '0 ;
            end
            else if (!(|(ready_cnt ^ cfg_rom_crc_pktgap[4:0]))) ready_en <= 1'b1;
            else ready_cnt <= ready_cnt + 1'b1;
        end
    end

    assign tx_vld_seg = (|cfg_rom_crc_pktgap[4:0])? (tx_mac_valid_t & ready_en) : tx_mac_valid_t;

    end else begin : SEG_PTP_NONCRC
    assign tx_mac_inframe   = tx_mac_inframe_t;
    assign tx_mac_skip_crc  = tx_mac_skip_crc_t;
    assign tx_mac_eop_empty = tx_mac_eop_empty_t;
    assign tx_mac_error     = tx_mac_error_t;
    assign tx_mac_data      = tx_mac_data_t;
    assign tx_mac_ready_t   = tx_mac_ready;
    assign tx_mac_valid     = tx_vld_seg;
    assign tx_vld_seg       = tx_mac_ready_t & tx_mac_valid_t;
    end

    logic [WORDS-1:0]             tx_mac_inframe_r;

    assign tx_mac_inframe_t = tx_vld_seg ? tx_mac_inframe_r : {WORDS{1'b0}};

    
    always @ (posedge clk) begin
        if (rst) begin
                tx_mac_sop          <= 0;
                tx_mac_eop          <= 0;
                tx_mac_inframe_r    <= 0;
                tx_mac_eop_empty_t  <= 0;
                tx_mac_error_t      <= 0;
                tx_mac_skip_crc_t   <= 0;
                tx_mac_data_t       <= 0;
        end else if (tx_wr) begin
                tx_mac_sop          <= ctrl_bus[SEG_SOP_POS];
                tx_mac_eop          <= ctrl_bus[SEG_EOP_POS];
                tx_mac_skip_crc_t   <= {WORDS{ctrl_bus[SEG_SKIP_CRC_POS]}};
                tx_mac_inframe_r    <= ctrl_bus[SEG_INFRAME_POS+SEG_INFRAME_WIDTH-1 : SEG_INFRAME_POS];
                tx_mac_eop_empty_t  <= ctrl_bus[SEG_EOP_EMPTY_POS+SEG_EOP_EMPTY_WIDTH-1 : SEG_EOP_EMPTY_POS];
                tx_mac_error_t      <= ctrl_bus[SEG_ERR_POS+SEG_ERR_WIDTH-1 : SEG_ERR_POS];
                tx_mac_data_t       <= data_bus;
        end
    end
    assign tx_sop      = 0;
    assign tx_eop      = 0;
    assign tx_vld_avst = 0;
    assign tx_empty    = 0;
    assign tx_error    = 0;
    assign tx_skip_crc = 0;
    assign tx_data     ='0;
    assign tx_ready_t  ='0;
    assign tx_valid    ='0;

    if (ENABLE_PTP == 1 & PKT_CYL == 2) begin : SEG_PTP_400G
    always @ (posedge clk) begin
        if (rst) begin
                ptp_ins_ets         <= 0;
                ptp_ins_cf          <= 0;
                ptp_ins_zero_csum   <= 0;
                ptp_ins_update_eb   <= 0;
                ptp_ins_ts_offset   <= 0;
                ptp_ins_cf_offset   <= 0;
                ptp_ins_csum_offset <= 0;
                ptp_p2p             <= 0;
                ptp_asym            <= 0;
                ptp_asym_sign       <= 0;
                ptp_asym_p2p_idx    <= 0;
                ptp_ts_req          <= 0;
                ptp_fp              <= 0;
        end else if (tx_wr) begin
                ptp_ins_ets         <= {ptp_bus[97]       , ptp_bus[1]    };
                ptp_ins_cf          <= {ptp_bus[98]       , ptp_bus[2]    };
                ptp_ins_zero_csum   <= {ptp_bus[99]       , ptp_bus[3]    };
                ptp_ins_update_eb   <= {ptp_bus[100]      , ptp_bus[4]    };
                ptp_ins_ts_offset   <= {ptp_bus[119:104]  , ptp_bus[23:8] };
                ptp_ins_cf_offset   <= {ptp_bus[135:120]  , ptp_bus[39:24]};
                ptp_ins_csum_offset <= {ptp_bus[151:136]  , ptp_bus[55:40]};
                ptp_p2p             <= {ptp_bus[101]      , ptp_bus[5]    };
                ptp_asym            <= {ptp_bus[102]      , ptp_bus[6]    };
                ptp_asym_sign       <= {ptp_bus[103]      , ptp_bus[7]    };
                ptp_asym_p2p_idx    <= {ptp_bus[190:184]  , ptp_bus[94:88]};
                ptp_ts_req          <= {ptp_bus[96]       , ptp_bus[0]    };
                ptp_fp              <= {ptp_bus[(152+PTP_FP_WIDTH-1):152]  , ptp_bus[(56+PTP_FP_WIDTH-1):56]};
        end
    end

    end else if (ENABLE_PTP == 1 & PKT_CYL == 1) begin : SEG_PTP
    always @ (posedge clk) begin
        if (rst) begin
                ptp_ins_ets         <= 0;
                ptp_ins_cf          <= 0;
                ptp_ins_zero_csum   <= 0;
                ptp_ins_update_eb   <= 0;
                ptp_ins_ts_offset   <= 0;
                ptp_ins_cf_offset   <= 0;
                ptp_ins_csum_offset <= 0;
                ptp_p2p             <= 0;
                ptp_asym            <= 0;
                ptp_asym_sign       <= 0;
                ptp_asym_p2p_idx    <= 0;
                ptp_ts_req          <= 0;
                ptp_fp              <= 0;
        end else if (tx_wr) begin
                ptp_ins_ets         <= ptp_bus[1];
                ptp_ins_cf          <= ptp_bus[2];
                ptp_ins_zero_csum   <= ptp_bus[3];
                ptp_ins_update_eb   <= ptp_bus[4];
                ptp_ins_ts_offset   <= ptp_bus[23:8];
                ptp_ins_cf_offset   <= ptp_bus[39:24];
                ptp_ins_csum_offset <= ptp_bus[55:40];
                ptp_p2p             <= ptp_bus[5];
                ptp_asym            <= ptp_bus[6];
                ptp_asym_sign       <= ptp_bus[7];
                ptp_asym_p2p_idx    <= ptp_bus[94:88];
                ptp_ts_req          <= ptp_bus[0];
                ptp_fp              <= ptp_bus[(56+PTP_FP_WIDTH-1):56];
        end
    end
    end else begin : SEG_NO_PTP
        assign ptp_ins_ets          = 0;
        assign ptp_ins_cf           = 0;
        assign ptp_ins_zero_csum    = 0;
        assign ptp_ins_update_eb    = 0;
        assign ptp_ins_ts_offset    = 0;
        assign ptp_ins_cf_offset    = 0;
        assign ptp_ins_csum_offset  = 0;
        assign ptp_p2p              = 0;
        assign ptp_asym             = 0;
        assign ptp_asym_sign        = 0;
        assign ptp_asym_p2p_idx     = 0;
        assign ptp_ts_req           = 0;
        assign ptp_fp               = 0;
    end
end else if (CLIENT_IF_TYPE == 1) begin:AVST
    //---------------------------------------------
    ///---AvST IF---
    //---------------------------------------------
    localparam  AVST_SOP_POS      = 0;
    localparam  AVST_EOP_POS      = 1;
    localparam  AVST_ERR_POS      = 2;
    localparam  AVST_CRC_POS      = 3;
    localparam  AVST_EMPTY_POS    = 8;
    //---------------------------------------------
    logic tx_sop_r, tx_eop_r;

    logic [WORDS*64-1:0] tx_data_t;
    logic [AVST_EMPTY_WIDTH-1:0] tx_empty_t;
    logic tx_sop_t, tx_eop_t, tx_error_t, tx_skip_crc_t;

    if (ENABLE_PTP == 0 & ENA_CRC_GAP_DA == 1) begin : AvST_GAP_DA_CRC_GEN

    logic ready_en;
    logic [4:0] ready_cnt;

    eth_f_avst_crc_da_tx_cal #(
    .WORDS(WORDS),
    .EMPTY_WIDTH(AVST_EMPTY_WIDTH)
    ) crc32_cal_da (
    .clk(clk),
    .rst(rst),
    .ena(cfg_rom_crc_pktgap[16]),
    .i_data(tx_data_t),
    .i_empty(tx_empty_t),
    .i_sop(tx_sop_t),
    .i_eop(tx_eop_t),
    .i_vld(tx_vld_avst),
    .i_ready(tx_ready),
    .i_skip_crc(tx_skip_crc_t),
    .i_error(tx_error_t),
    .i_cfg_rom_dest_addr(cfg_rom_dest_addr),
    .o_data(tx_data),
    .o_empty(tx_empty),
    .o_sop(tx_sop),
    .o_eop(tx_eop),
    .o_vld(tx_valid),
    .o_ready(tx_ready_t),
    .o_error(tx_error),
    .o_skip_crc(tx_skip_crc)
    );

// Insert packet/cycle gap
    always_ff @(posedge clk) begin
        if (rst) begin
            ready_cnt           <= '0;
            ready_en            <= '0;
        end 
        else if (tx_ready_t) begin
            if (tx_eop_t & ready_en) begin
                ready_cnt           <= 1'b1;
                ready_en            <= '0 ;
            end
            else if (!(|(ready_cnt ^ cfg_rom_crc_pktgap[4:0]))) ready_en <= 1'b1;
            else ready_cnt <= ready_cnt + 1'b1;
        end
    end

    assign tx_vld_avst = (!(|cfg_rom_crc_pktgap[4:0]))? tx_valid_t : (tx_valid_t & ready_en);
    
    end else begin : AvST_PTP_NONCRC
    assign tx_sop       = tx_sop_t;
    assign tx_eop       = tx_eop_t;
    assign tx_valid     = tx_vld_avst;
    assign tx_error     = tx_error_t;
    assign tx_skip_crc  = tx_skip_crc_t;
    assign tx_ready_t   = tx_ready;
    assign tx_empty     = tx_empty_t;
    assign tx_data      = tx_data_t;
    assign tx_vld_avst  = tx_ready_t & tx_valid_t;
    end

    assign tx_sop_t = tx_vld_avst & tx_sop_r;
    assign tx_eop_t = tx_vld_avst & tx_eop_r;


    always @ (posedge clk) begin
        if (rst) begin
            tx_sop_r        <= 0;
            tx_eop_r        <= 0;
            tx_empty_t      <= 0;
            tx_error_t      <= 0;
            tx_skip_crc_t   <= 0;
            tx_data_t       <= 0;
        end else if (tx_wr) begin
            tx_sop_r        <= ctrl_bus[AVST_SOP_POS];
            tx_eop_r        <= ctrl_bus[AVST_EOP_POS];
            tx_error_t      <= ctrl_bus[AVST_ERR_POS];
            tx_skip_crc_t   <= ctrl_bus[AVST_CRC_POS];
            tx_empty_t      <= ctrl_bus[AVST_EMPTY_POS+AVST_EMPTY_WIDTH-1 : AVST_EMPTY_POS];
            tx_data_t       <= data_bus;
        end
    end
    assign tx_mac_eop_empty = 0;
    assign tx_mac_error     = 0;
    assign tx_mac_skip_crc  = 0;
    assign tx_mac_data      = 0;
    assign tx_mac_inframe   = 0;
    assign tx_vld_seg       = 0;
    assign tx_mac_valid     = 0;
    assign tx_mac_ready_t   = 0;

    if (ENABLE_PTP == 1) begin : AVST_PTP
    always @ (posedge clk) begin
        if (rst) begin
                ptp_ins_ets         <= 0;
                ptp_ins_cf          <= 0;
                ptp_ins_zero_csum   <= 0;
                ptp_ins_update_eb   <= 0;
                ptp_ins_ts_offset   <= 0;
                ptp_ins_cf_offset   <= 0;
                ptp_ins_csum_offset <= 0;
                ptp_p2p             <= 0;
                ptp_asym            <= 0;
                ptp_asym_sign       <= 0;
                ptp_asym_p2p_idx    <= 0;
                ptp_ts_req          <= 0;
                ptp_fp              <= 0;
        end else if (tx_wr) begin
                ptp_ins_ets         <= ptp_bus[1];
                ptp_ins_cf          <= ptp_bus[2];
                ptp_ins_zero_csum   <= ptp_bus[3];
                ptp_ins_update_eb   <= ptp_bus[4];
                ptp_ins_ts_offset   <= ptp_bus[23:8];
                ptp_ins_cf_offset   <= ptp_bus[39:24];
                ptp_ins_csum_offset <= ptp_bus[55:40];
                ptp_p2p             <= ptp_bus[5];
                ptp_asym            <= ptp_bus[6];
                ptp_asym_sign       <= ptp_bus[7];
                ptp_asym_p2p_idx    <= ptp_bus[94:88];
                ptp_ts_req          <= ptp_bus[0];
                ptp_fp              <= ptp_bus[(56+PTP_FP_WIDTH-1):56];
        end
    end
    end else begin : AVST_NO_PTP
        assign ptp_ins_ets          = 0;
        assign ptp_ins_cf           = 0;
        assign ptp_ins_zero_csum    = 0;
        assign ptp_ins_update_eb    = 0;
        assign ptp_ins_ts_offset    = 0;
        assign ptp_ins_cf_offset    = 0;
        assign ptp_ins_csum_offset  = 0;
        assign ptp_p2p              = 0;
        assign ptp_asym             = 0;
        assign ptp_asym_sign        = 0;
        assign ptp_asym_p2p_idx     = 0;
        assign ptp_ts_req           = 0;
        assign ptp_fp               = 0;
    end
end 
endgenerate

//---------------------------------------------------------------
logic stat_tx_cnt_clr_sync, stat_tx_cnt_clr_mac;
always @ (posedge clk) begin
    stat_tx_cnt_clr_sync <= stat_tx_cnt_clr;
    stat_tx_cnt_clr_mac  <= stat_tx_cnt_clr_sync;
end

wire [2*WORDS-1:0] tx_mac_error_exp; //tx_mac_error expand double to match rx_mac_error

genvar i;
generate
    for (i=0;i<WORDS;i=i+1) begin: mac_error_expand
        assign tx_mac_error_exp[i*2] = tx_mac_error[i] ;
        assign tx_mac_error_exp[i*2+1] = 1'b0 ;
    end
endgenerate

eth_f_pkt_stat_counter stat_counter (
       .i_clk            (clk),
       .i_rst            (rst),

        //---MAC AVST---
       .i_valid          (tx_valid),
       .i_sop            (tx_sop),
       .i_eop            (tx_eop),
       .i_error          (tx_error),

        //---MAC segmented---
       .i_mac_valid      (tx_mac_valid),
       .i_mac_inframe    (tx_mac_inframe),
       .i_mac_error      (tx_mac_error_exp),

        //---csr interface---
       .stat_cnt_clr        (stat_tx_cnt_clr_mac),
		 .stat_lat_sop        (stat_tx_lat_sop),
       .stat_cnt_vld        (stat_tx_cnt_vld),
       .stat_sop_cnt        (stat_tx_sop_cnt),
       .stat_eop_cnt        (stat_tx_eop_cnt),
       .stat_err_cnt        (stat_tx_err_cnt)
);
defparam    stat_counter.CLIENT_IF_TYPE     = CLIENT_IF_TYPE;
defparam    stat_counter.WORDS              = WORDS;
defparam    stat_counter.AVST_ERR_WIDTH     = 1;
defparam    stat_counter.SEG_ERR_WIDTH      = 2*WORDS;

//---------------------------------------------
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMApww2lHkYUo1Tkzjzm97CuPdcMZD4GgCQFu7CZpcO0qVzMHKiauikuP6nF/zcSuw9GOEZBQLjLwn1cFBixBjmth7syW3Ue/sKTeF1BY/fuwSSzfsRjd4AmP6OVFbxwmv9WsqT+hJskhvzKmq7cZMLprMfSGXaGU/3bs90I1Bsyt3+fpHl2U8JKKPXeuLn0BCs18nz0epq7/75t4L+wzBXq7AOxgsYnxGWR9KpQNO6+JufVJIUhQmZFV6ZL8wv9q5ADsfHE0akueJZvIlcqXw5an3WLRyXqRCerRtDCXfEA2XwuH3A6PhdD1+CoZdDmRQGzKTyKjpynk3Ouy0UDq3OESeKZ8AOOAiK05lJGo3SY0eEXmEKSqaYsx8WaiVDU14tiWrvA4HvxyccNF8Wxtw7uOCN32uQzo5zLjXWOFlZsVoXMp5qEQDK3IeAxZxCQq5q8uIOiEc6CxnOl4xa9NnfXgipZJ/opmp+b9tLaKmGVxHsmLvasE/geRjStMz0Y+FydcxZ6ae14FweFjHQ+krGwCZV/6Uprg1+JnAQWgucjSJE2Tjd2Z6cK+UOffuqLaTZ/VGMrHytBEEHIcaCiQ9sUCAg6JPQixRSsWzBwEaBpTEvyA6nHC9S2Hw3IURA1rCB2crygCObReB0ZKxpqDfXjMNkn8MWs2NjUvQ2y0i8f6GqatfYcRYSSzauILKueQjdFgzpkkEkcFWxNtvbO21Y+fTqvnJoqWovoR4uLcB6R5zwbqwWf59iijyIDjtscsrd2vMYij1mewBSMVl1eSKagh"
`endif