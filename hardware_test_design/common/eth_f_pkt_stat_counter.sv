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


module eth_f_pkt_stat_counter #(
        parameter CLIENT_IF_TYPE    = 1,
        parameter WORDS             = 8,
        parameter AVST_ERR_WIDTH    = 6,
        parameter SEG_ERR_WIDTH     = 16
    ) (
        input logic                   i_clk,
        input logic                   i_rst,
    
        //---MAC AVST---
        input logic                   i_valid,
        input logic                   i_sop,
        input logic                   i_eop,
        input logic [AVST_ERR_WIDTH-1:0]    i_error,

        //---MAC segmented---
        input logic                         i_mac_valid,
        input logic [WORDS-1:0]             i_mac_inframe,
        input logic [SEG_ERR_WIDTH-1:0]     i_mac_error,
        //input logic [WORDS-1:0]     i_mac_fcs_error,

        //---csr interface---
		  input  logic                   stat_cnt_clr,
        output  logic                  stat_lat_sop,
        output logic                   stat_cnt_vld,
        output logic [7:0]             stat_sop_cnt,
        output logic [7:0]             stat_eop_cnt,
        output logic [7:0]             stat_err_cnt
);

logic rst;
assign rst = i_rst | stat_cnt_clr;

//---------------------------------------------
logic avst_valid, avst_sop, avst_eop, avst_err;
logic seg_valid, seg_err;
logic [WORDS-1:0]  seg_inframe;
logic [WORDS-1:0] i_mac_err_2to1;
//---------------------------------------------
logic [WORDS-1:0]   seg_inframe_r, seg_pkt_boundary;
logic [WORDS-1:0]   seg_pkt_sop, seg_pkt_eop;
logic [WORDS-1:0]   seg_pkt_sop_r, seg_pkt_eop_r;
logic [1:0]         seg_sop_cnt_cyc_r, seg_eop_cnt_cyc_r;
logic seg_valid_r;

always @ (posedge i_clk) begin
    if (rst) begin
            avst_valid        <= 0;
            avst_sop          <= 0;
            avst_eop          <= 0;
            avst_err          <= 0;
            seg_valid         <= 0;
            seg_inframe       <= 0;
            seg_err           <= 0;
    end else begin
            avst_valid        <= i_valid;
            avst_sop          <= i_sop;
            avst_eop          <= i_eop;
            avst_err          <= |i_error;
            seg_valid         <= i_mac_valid;
            seg_inframe       <= i_mac_inframe & {WORDS{i_mac_valid}};
            seg_err           <= | (i_mac_err_2to1 & seg_pkt_eop );
    end
end

genvar k;
generate
    for (k=0; k<WORDS; k=k+1) begin:ERR_2_TO_1
       assign i_mac_err_2to1[k] = i_mac_error[k*2] | i_mac_error[k*2+1];
    end // ERR_2_TO_1
endgenerate

//---------------------------------------------
always @ (posedge i_clk)   seg_valid_r <= seg_valid;

always @ (posedge i_clk) begin
    if (rst) begin
            seg_inframe_r     <= 0;
            seg_pkt_sop_r     <= 0;
            seg_pkt_eop_r     <= 0;
    end else if (seg_valid) begin
            seg_inframe_r     <= seg_inframe;
            seg_pkt_sop_r     <= seg_pkt_sop;
            seg_pkt_eop_r     <= seg_pkt_eop;
    end
end

generate 
    if (WORDS==1) begin: WORDS_1
        assign seg_pkt_boundary = seg_inframe_r[WORDS-1] ^ seg_inframe;
    end else begin: WORDS_more
        assign seg_pkt_boundary = {seg_inframe[WORDS-2:0], seg_inframe_r[WORDS-1]} ^ seg_inframe;
    end
endgenerate

assign seg_pkt_sop = seg_pkt_boundary & seg_inframe;
assign seg_pkt_eop = seg_pkt_boundary & (~seg_inframe);

integer i;
always @* begin
    seg_sop_cnt_cyc_r = 0;
    seg_eop_cnt_cyc_r = 0;
    for (i=0; i<WORDS; i=i+1) begin
        seg_sop_cnt_cyc_r = seg_sop_cnt_cyc_r + seg_pkt_sop_r[i];
        seg_eop_cnt_cyc_r = seg_eop_cnt_cyc_r + seg_pkt_eop_r[i];
    end
end

//---------------------------------------------
logic stat_cnt_clr_sync, stat_cnt_clr_mac;
always @ (posedge i_clk) begin
    stat_cnt_clr_sync <= stat_cnt_clr;
    stat_cnt_clr_mac  <= stat_cnt_clr_sync;
end

logic [7:0]             stat_sop_cnt_t;
logic [7:0]             stat_eop_cnt_t;
logic [7:0]             stat_err_cnt_t;
generate
    if (CLIENT_IF_TYPE==0) begin: SEG_IF
        always @ (posedge i_clk) begin
            if (rst) begin
                stat_sop_cnt_t <= 0;
                stat_eop_cnt_t <= 0;
                stat_err_cnt_t <= 0;
					 stat_lat_sop   <= 0;
            end else begin
                if (seg_valid_r)       stat_sop_cnt_t <= stat_sop_cnt_t + seg_sop_cnt_cyc_r;
                if (seg_valid_r)       stat_eop_cnt_t <= stat_eop_cnt_t + seg_eop_cnt_cyc_r;
                if (seg_valid)         stat_err_cnt_t <= stat_err_cnt_t + seg_err;
					 if (seg_valid)         stat_lat_sop <= |seg_pkt_sop;
            end 
        end
    end else begin: AVST_IF
        always @ (posedge i_clk) begin
            if (rst) begin
                stat_sop_cnt_t <= 0;
                stat_eop_cnt_t <= 0;
                stat_err_cnt_t <= 0;
					 stat_lat_sop   <= 0;
            end else begin
                if (avst_valid)             stat_sop_cnt_t <= stat_sop_cnt_t + avst_sop;
                if (avst_valid)             stat_eop_cnt_t <= stat_eop_cnt_t + avst_eop;
                if (avst_valid)             stat_err_cnt_t <= stat_err_cnt_t + avst_err;
					 if (avst_valid)             stat_lat_sop <= avst_sop;
            end 
        end
    end
endgenerate

//---------------------------------------------
logic [3:0]     clk_cnt;
always @ (posedge i_clk) begin
    if (rst)    clk_cnt <= 4'b0;
    else        clk_cnt <= clk_cnt + 4'b1;
    if (rst)                       stat_cnt_vld <= 1'b0;
    else if (clk_cnt==4'h8)        stat_cnt_vld <= 1'b0;
    else if (clk_cnt==4'hF)        stat_cnt_vld <= 1'b1;
end

always @ (posedge i_clk) begin
    if (rst) begin
        stat_sop_cnt <= 0;
        stat_eop_cnt <= 0;
        stat_err_cnt <= 0;
    end else if (&clk_cnt) begin
        stat_sop_cnt <= stat_sop_cnt_t;
        stat_eop_cnt <= stat_eop_cnt_t;
        stat_err_cnt <= stat_err_cnt_t;
        
    end
end
 
//---------------------------------------------
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAqGtWYdTmXbjYyFt7hZb0IaOveAOY1lC4hVhE1D4MRoZC19l/sUDXcnBjx07qO+i4CHteFU9XG1CJQPJH1dtNSIVLhxzsdBlIqhcNssFJHV8QfEqy33pIDSi1KOKCOD2Ful1ptt+vswqP5XXMQZOpmoWjF6u6LXs10POmH5pRVhfG7m6OeaGPp+Q2sdrzg01ngNX5fOTyk2OPV4ajI11RZp/33k27oCrmWq1oasxJPwCAtlv8dRcEOMpzK/FDYMh2csBMySjDv2e8p1PfUljb148bWPznUeZ8GyZbmkAL7U9unIt2ATNAvYQ3Ngc5RSIdyhLlVSWsnt/OWc0x3kdMJOxUdckPgUFjibWZRiT4zNituaGuigUP/hzHgINOeVfv0/Z2yGC9U93JCn1hYvipGbwN2uMWCTVeBy8kD6PYHm/gYcxZ9ce3QbLeaM1/RkIMISBfluvPOkGJao2sM3jexiKJhwLjUH8yEVV6XUG5A8S17LH6uA3A0T4OgFPa5zxU39B465feU/Rx1VYsP+UNYhZxK4rCJYSwt01VTKH3oEA5qNMdQrktzqQnBcakzU8w3C2X0XX7C2SsmF2EjgpUUg3lvi245C+GGcEyHXyYUUfABLbXBnOQDF3GlriSK6NOvXqqtEsfeaGIhZLJhAvu5doB6OvGYEzJK+n2A9SorMCQD6BO6BNneOH9jXMRjDPjP2VBB2CcWTPAxg4L22D0Qt3UAZ0yGZHlsLHd6jraMHI78ZC+KaU+GR6xpZJnqWF24cFY06SLd2wnvd8DQ84fVB"
`endif