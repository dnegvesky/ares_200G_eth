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

module eth_f_packet_client_csr #(
        parameter CLIENT_IF_TYPE        = 0,
        parameter STATUS_BASE_ADDR      = 16'b0,
        parameter SIM_EMULATE           = 0,
        parameter ROM_ADDR_WIDTH        = 8
    )(
        input  logic                  i_clk_status,
        input  logic                  i_clk_status_rst,

        // status register bus
        input  logic   [22:0]         i_status_addr,
        input  logic                  i_status_read,
        input  logic                  i_status_write,
        input  logic   [31:0]         i_status_writedata,
        output logic   [31:0]         o_status_readdata,
        output logic                  o_status_readdata_valid,
        output logic                  o_status_waitrequest,

        //---csr ctrl
        output logic [15:0]           cfg_pkt_client_ctrl,   // [0]: start/stop sending pkt; 0: stop sending pkt;
        output logic [ROM_ADDR_WIDTH-1:0] cfg_rom_start_addr,    // Rom start addr for packet data;
        output logic [ROM_ADDR_WIDTH-1:0] cfg_rom_end_addr,      // define how many rows in Rom for packet data;
        output logic [ROM_ADDR_WIDTH-1:0] cfg_test_loop_cnt,     // define how many loops in total to read from Rom;
        output logic [48:0]           cfg_rom_dest_addr,     // destination address for ROM file;
        output logic [31:0]           cfg_rom_crc_pktgap,     // packet gap for ROM file;

	output logic stat_cntr_snapshot,
	output logic stat_cntr_clear,
	output logic stat_lat_en,
        //---stat interface---
        output logic                  stat_tx_cnt_clr,
        input  logic                  stat_tx_cnt_vld,
        input  logic [7:0]            stat_tx_sop_cnt,
        input  logic [7:0]            stat_tx_eop_cnt,
        input  logic [7:0]            stat_tx_err_cnt,

        output logic                  stat_rx_cnt_clr,
        input  logic                  stat_rx_cnt_vld,
        input  logic [7:0]            stat_rx_sop_cnt,
        input  logic [7:0]            stat_rx_eop_cnt,
        input  logic [7:0]            stat_rx_err_cnt,
		  
		  input  logic                  stat_lat_cnt_done,
        input  logic [7:0]            stat_lat_cnt,

        input  logic                  i_loopback_fifo_wr_full_err,
        input  logic                  i_loopback_fifo_rd_empty_err
);

//---------------------------------------------
logic [63:0]  stat_tx_sop_cnt_all, stat_tx_eop_cnt_all, stat_tx_err_cnt_all;
logic [63:0]  stat_rx_sop_cnt_all, stat_rx_eop_cnt_all, stat_rx_err_cnt_all;
logic [63:0]  stat_tx_sop_cnt_all_shadow, stat_tx_eop_cnt_all_shadow, stat_tx_err_cnt_all_shadow;
logic [63:0]  stat_rx_sop_cnt_all_shadow, stat_rx_eop_cnt_all_shadow, stat_rx_err_cnt_all_shadow;

logic         loopback_fifo_wr_full_err, loopback_fifo_rd_empty_err;

logic [7:0]   status_addr_r;
logic [31:0]  status_writedata_r;
logic         status_addr_sel, status_read, status_write;
logic         status_addr_sel_r, status_read_r, status_write_r;
logic         status_read_r2, status_write_r2;
logic         status_read_p, status_write_p;
logic         cfg_cnt_clr_clr; 
logic         status_waitrequest, status_waitrequest_r;

//---------------------------------------------
//---cfg_pkt_client_ctrl (reg_00)---
//---[0]: 1: start pkt generator; 0: stop pkt gen;
//---[4]: 0: send pkt generator data to MAC; 1: send loopback client data to MAC;
//---[8]: 1: clear pkt tx/rx counters; self-clean;

//---------------------------------------------
logic [31:0]  reg_00;   //---cfg_pkt_client_ctrl
logic [31:0]  reg_01;   //---cfg_test_loop_cnt
logic [31:0]  reg_02;   //---Rom start/end address;
logic [31:0]  reg_03;   //---some status signals;
logic [31:0]  reg_04;   //latency measure register, bit 31 is used as enable
logic [31:0]  reg_05;   // Custom DA for ROM file L
logic [31:0]  reg_06;   // Custom DA for ROM file H
logic [31:0]  reg_07;   // Packet gap for ROM file H
//---------------------------------------------
assign cfg_pkt_client_ctrl  = reg_00[15:0];
assign cfg_test_loop_cnt    = reg_01[0+:ROM_ADDR_WIDTH];
assign cfg_rom_start_addr   = reg_02[0+:ROM_ADDR_WIDTH];
assign cfg_rom_end_addr     = reg_02[16+:ROM_ADDR_WIDTH];
assign stat_lat_en          = reg_04[31];
assign cfg_rom_dest_addr    = {reg_06[16:0],reg_05};
assign cfg_rom_crc_pktgap      = (reg_00[4] == 1)? 32'h0000_0000:reg_07; // CRC and gap insertion logic set to 0 when packet client loopback is enabled

//---------------------------------------------
assign status_addr_sel = ({i_status_addr[15:8], 8'b0} == STATUS_BASE_ADDR);
assign status_read  = i_status_read & status_addr_sel;
assign status_write = i_status_write & status_addr_sel;

assign status_read_p = status_read_r & !status_read_r2;
assign status_write_p = status_write_r & !status_write_r2;

//---------------------------------------------
always @(posedge i_clk_status) begin
        status_addr_r           <= i_status_addr[9:2];
        status_addr_sel_r       <= status_addr_sel;
        status_read_r           <= status_read;
        status_write_r          <= status_write;
        status_writedata_r      <= i_status_writedata;
        status_read_r2          <= status_read_r;
        status_write_r2         <= status_write_r;
end

always @(posedge i_clk_status) begin
    status_waitrequest_r <= status_waitrequest;
    if (i_clk_status_rst)     status_waitrequest <= 1'b1;
	else         status_waitrequest <= !(status_read_p | status_write_p);
end
assign o_status_waitrequest = status_waitrequest & status_waitrequest_r;

//---------------------------------------------
logic  stat_tx_sop_cnt_sel, stat_tx_eop_cnt_sel;
assign stat_tx_sop_cnt_sel = status_addr_sel_r & (status_addr_r == 8'h8);
assign stat_tx_eop_cnt_sel = status_addr_sel_r & (status_addr_r == 8'h9);

//---------------------------------------------
always @(posedge i_clk_status) begin
    if (i_clk_status_rst) begin
                   reg_00 <= 32'h0000_0000;
                   reg_01 <= 32'h0000_0001;
                   reg_02 <= 32'h007F_0000;
                   reg_03 <= 32'h0000_0000;
		   reg_04[31] <= 1'b0;
                   reg_05 <= 32'h0000_0000;
                   reg_06 <= 32'h0000_0000;
                   reg_07 <= (CLIENT_IF_TYPE == 1)? 32'h0001_0000 : 32'h0001_0001;  //MAC SEG requires packet gap to be minimum as 1 for SIP CRC to work.
    end else if (status_write_r & status_addr_sel_r) begin
        case (status_addr_r)
            8'h00:  reg_00 <= status_writedata_r;
            8'h01:  reg_01 <= status_writedata_r;
            8'h02:  reg_02 <= status_writedata_r;
            8'h03:  reg_03 <= status_writedata_r;
	    8'h04:  reg_04[31] <= status_writedata_r[31];
            8'h05:  reg_05 <= status_writedata_r;
            8'h06:  reg_06 <= status_writedata_r;
            8'h07:  reg_07 <= status_writedata_r;   
        endcase
    end else begin
        if (cfg_cnt_clr_clr)  reg_00[8] <= 1'b0;
		  if (stat_lat_cnt_done) reg_04[31] <= 1'b0;
        reg_03[0] <= loopback_fifo_wr_full_err;
        reg_03[1] <= loopback_fifo_rd_empty_err;
    end
end

//---------------------------------------------
always @(posedge i_clk_status) begin
        o_status_readdata_valid <= status_read_r2 & !status_waitrequest_r;
    if (status_read_p) begin
        if (status_addr_sel_r) begin
            case (status_addr_r)
                8'h00:     o_status_readdata <= reg_00;
                8'h01:     o_status_readdata <= reg_01;
                8'h02:     o_status_readdata <= reg_02;
                8'h03:     o_status_readdata <= reg_03;
		8'h04:     o_status_readdata <= {24'b0,stat_lat_cnt};
                8'h05:     o_status_readdata <= reg_05;
                8'h06:     o_status_readdata <= reg_06;
                8'h07:     o_status_readdata <= reg_07;

                8'h8:     o_status_readdata <= stat_tx_sop_cnt_all_shadow[31:0];
		8'h9:     o_status_readdata <= stat_tx_sop_cnt_all_shadow[63:32];

                8'ha:     o_status_readdata <= stat_tx_eop_cnt_all_shadow[31:0];
 		8'hb:    o_status_readdata <= stat_tx_eop_cnt_all_shadow[63:32];

                8'hc:     o_status_readdata <= stat_tx_err_cnt_all_shadow[31:0];
		8'hd:    o_status_readdata <= stat_tx_err_cnt_all_shadow[63:32];

                8'he:     o_status_readdata <= stat_rx_sop_cnt_all_shadow[31:0];
		8'hf:    o_status_readdata <= stat_rx_sop_cnt_all_shadow[63:32];

                8'h10:     o_status_readdata <= stat_rx_eop_cnt_all_shadow[31:0];
		8'h11:    o_status_readdata <= stat_rx_eop_cnt_all_shadow[63:32];

                8'h12:     o_status_readdata <= stat_rx_err_cnt_all_shadow[31:0];
		8'h13:    o_status_readdata <= stat_rx_err_cnt_all_shadow[63:32];


                default:  o_status_readdata <= 32'hdeadc0de;
            endcase
        end else begin
            o_status_readdata <= 32'hdeadc0de;
		end
    end
end

//---------------------------------------------
always @(posedge i_clk_status) begin
    loopback_fifo_wr_full_err  <= i_loopback_fifo_wr_full_err;
    loopback_fifo_rd_empty_err <= i_loopback_fifo_rd_empty_err;
end

//---------------------------------------------
logic [7:0] cfg_cnt_clr;
always @(posedge i_clk_status) begin
    cfg_cnt_clr <= {cfg_cnt_clr[6:0], reg_00[8]};
end

assign stat_rx_cnt_clr = reg_00[8];
assign stat_tx_cnt_clr = reg_00[8];
assign cfg_cnt_clr_clr = cfg_cnt_clr[7];   // for self-clear;
assign stat_cntr_snapshot = reg_00[6]; //for snapshot
assign stat_cntr_clear = reg_00[7]; //for clear


  always_ff @(posedge i_clk_status) begin
    if (stat_cntr_clear) begin
	 stat_tx_sop_cnt_all_shadow <= 0;
	 stat_tx_eop_cnt_all_shadow <= 0;
	 stat_tx_err_cnt_all_shadow <= 0;
	 stat_rx_sop_cnt_all_shadow <= 0;
	 stat_rx_eop_cnt_all_shadow <= 0;
	 stat_rx_err_cnt_all_shadow <= 0;
    end else begin
    if (stat_cntr_snapshot) begin 
        stat_tx_sop_cnt_all_shadow  <= stat_tx_sop_cnt_all_shadow;
		  stat_tx_eop_cnt_all_shadow  <= stat_tx_eop_cnt_all_shadow;
		  stat_tx_err_cnt_all_shadow  <= stat_tx_err_cnt_all_shadow;
		  stat_rx_sop_cnt_all_shadow  <= stat_rx_sop_cnt_all_shadow;
		  stat_rx_eop_cnt_all_shadow  <= stat_rx_eop_cnt_all_shadow;
		  stat_rx_err_cnt_all_shadow  <= stat_rx_err_cnt_all_shadow;
    end else begin
        stat_tx_sop_cnt_all_shadow  <= stat_tx_sop_cnt_all;
		  stat_tx_eop_cnt_all_shadow  <= stat_tx_eop_cnt_all;
		  stat_tx_err_cnt_all_shadow  <= stat_tx_err_cnt_all;
		  stat_rx_sop_cnt_all_shadow  <= stat_rx_sop_cnt_all;
		  stat_rx_eop_cnt_all_shadow  <= stat_rx_eop_cnt_all;
		  stat_rx_err_cnt_all_shadow  <= stat_rx_err_cnt_all;
    end
    
  end
  end


//---------------------------------------------
eth_f_packet_client_csr_pkt_cnt  u_tx_sop_cnt (
        .clk        (i_clk_status),
        .rst        (i_clk_status_rst),
        .cnt_clr    (stat_tx_cnt_clr),
        .cnt_in_vld (stat_tx_cnt_vld),
        .cnt_in     (stat_tx_sop_cnt),
        .cnt_out    (stat_tx_sop_cnt_all)
);


eth_f_packet_client_csr_pkt_cnt  u_tx_eop_cnt (
        .clk        (i_clk_status),
        .rst        (i_clk_status_rst),
        .cnt_clr    (stat_tx_cnt_clr),
        .cnt_in_vld (stat_tx_cnt_vld),
        .cnt_in     (stat_tx_eop_cnt),
        .cnt_out    (stat_tx_eop_cnt_all)
);



eth_f_packet_client_csr_pkt_cnt  u_tx_err_cnt (
        .clk        (i_clk_status),
        .rst        (i_clk_status_rst),
        .cnt_clr    (stat_tx_cnt_clr),
        .cnt_in_vld (stat_tx_cnt_vld),
        .cnt_in     (stat_tx_err_cnt),
        .cnt_out    (stat_tx_err_cnt_all)
);


//---------------------------------------------
eth_f_packet_client_csr_pkt_cnt  u_rx_sop_cnt (
        .clk        (i_clk_status),
        .rst        (i_clk_status_rst),
        .cnt_clr    (stat_rx_cnt_clr),
        .cnt_in_vld (stat_rx_cnt_vld),
        .cnt_in     (stat_rx_sop_cnt),
        .cnt_out    (stat_rx_sop_cnt_all)
);


eth_f_packet_client_csr_pkt_cnt  u_rx_eop_cnt (
        .clk        (i_clk_status),
        .rst        (i_clk_status_rst),
        .cnt_clr    (stat_rx_cnt_clr),
        .cnt_in_vld (stat_rx_cnt_vld),
        .cnt_in     (stat_rx_eop_cnt),
        .cnt_out    (stat_rx_eop_cnt_all)
);

eth_f_packet_client_csr_pkt_cnt  u_rx_err_cnt (
        .clk        (i_clk_status),
        .rst        (i_clk_status_rst),
        .cnt_clr    (stat_rx_cnt_clr),
        .cnt_in_vld (stat_rx_cnt_vld),
        .cnt_in     (stat_rx_err_cnt),
        .cnt_out    (stat_rx_err_cnt_all)
);

//---------------------------------------------
endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAr7rtcY625ej0C8H8HRQdq2JYHEh1K9MtPcbHtq4M7cjXPEBH1TBUlnjTeTDFVNCJPC3dqH0fiB9IUApfWCL1MW5uBmh3aQIGqUIwidE5cbJHh1d5bAZhbwh23xTW7bg4/lEJ9OcnlG6O26fXOgm8lB0dzzmcfBrsHbESo4bSpw1EdCrrv9n2mFHs1WBOOoh5vvKdTgiyeNXbDtrlvcLrcTzW+6dxHSaiQrZni2n+dNdUcesKPAuWJpGqvt2E/Kgnrbwk3SMwM2LKUhZDfW3r5nA5YdvsTeqH6tMWurGFFynwLPH0lQ8DeFCp6qW2psEQ2fCwZhU0EnXAaHRjLc5rtnUn2AO0/lvlm0tAM2n6RQNlgm46xUCd0qV7glQgB6PmibB3LLFpegCyZJX3goVHjAPN+m4YEUQby1KCtMmLLthpmGjg6hONcJcS2O5JyA3yM1S38ZXdMgYZfYptl8DZ+arsQnWQPNljqpXH+uukeOeuVKTHL0LxFVYzO2GBCpF7FQokr3UR9uPmfA9bW7PMawZr/d/bxuIvTzFCwC53i8NGZ834fEu9ChGGnatBGWkL6jPmWIKNsi1EpxgCfdSGb1GYZ1SUndo/EWlbHXXfht3nH5/NzPbjJM6PuBRPDP0EwvADTRPuPQv2FytXMNuSWsCs3ZoPeQb5LyF5jEyRXlSYYmzoeNPqcDeRZjkC0ZoSCo2qs/Y5W/qeUeupEEgL4w1sVHDAd+rwwm6GbVf4JvFWINrEsq2owd4ck2lVSFgu3uXmWqMgm4kLMX13/bWpcE"
`endif