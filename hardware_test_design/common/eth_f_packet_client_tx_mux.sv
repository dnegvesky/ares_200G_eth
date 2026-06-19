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


// (C) 2001-2019 Intel Corporation. All rights reserved.
// Your use of Intel Corporation's design tools, logic functions and other 
// software and tools, and its AMPP partner logic functions, and any output 
// files from any of the foregoing (including device programming or simulation 
// files), and any associated documentation or information are expressly subject 
// to the terms and conditions of the Intel Program License Subscription 
// Agreement, Intel FPGA IP License Agreement, or other applicable 
// license agreement, including, without limitation, that your use is for the 
// sole purpose of programming logic devices manufactured by Intel and sold by 
// Intel or its authorized distributors.  Please refer to the applicable 
// agreement for further details.


`timescale 1 ps / 1 ps

module eth_f_packet_client_tx_mux #(
        parameter DATA_BCNT     = 8,
        parameter CTRL_BCNT     = 2,
        parameter PTP_BCNT      = 0
    )(
        input   logic                       i_clk_tx,
        input   logic                       i_rst,
        input   logic                       cfg_m0_select,

        //---Master 0 interface---
        output logic                        m0_tx_req,
        input  logic                        m0_tx_data_vld,
        input  logic [DATA_BCNT*8-1:0]      m0_tx_data,
        input  logic [CTRL_BCNT*8-1:0]      m0_tx_ctrl,
        input  logic [PTP_BCNT *8-1:0]      m0_tx_ptp,

        //---Master 1 interface---
        output logic                        m1_tx_req,
        input  logic                        m1_tx_data_vld,
        input  logic [DATA_BCNT*8-1:0]      m1_tx_data,
        input  logic [CTRL_BCNT*8-1:0]      m1_tx_ctrl,
        input  logic [PTP_BCNT *8-1:0]      m1_tx_ptp,

        //---Output interface---
        input  logic                        i_tx_req,
        output logic                        o_tx_data_vld,
        output logic [DATA_BCNT*8-1:0]      o_tx_data,
        output logic [CTRL_BCNT*8-1:0]      o_tx_ctrl,
        output logic [PTP_BCNT *8-1:0]      o_tx_ptp
);

assign m0_tx_req =  cfg_m0_select & i_tx_req;
assign m1_tx_req = !cfg_m0_select & i_tx_req;

//---------------------------------------------------------------
always @* begin
    if (cfg_m0_select) begin
            o_tx_data_vld    = m0_tx_data_vld;
            o_tx_data        = m0_tx_data;
            o_tx_ctrl        = m0_tx_ctrl;
            o_tx_ptp         = m0_tx_ptp;
    end else begin
            o_tx_data_vld    = m1_tx_data_vld;
            o_tx_data        = m1_tx_data;
            o_tx_ctrl        = m1_tx_ctrl;
            o_tx_ptp         = m1_tx_ptp;
    end
end

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAo8HGaoJoEta4bYWo7/Bo3PguAnHkX+AMdPdZg/0KewfUiNXdlTcqAHbzEOpjLMHClcSHSyirW6OTc77jnIFLzql9lg8l2sOGeSz8SGR6AwBIy+Wbe8lVPhtTGhl/4VZKZrQeVTreHxPb0NrdrHf+833xxV2wQdVXis533NZPYoyGLiE8WV+XAAKBnMQKz2yB+R4pa/LJhxHtszGU6ImJjJ6pUdf3QrmQpb2lsyCM1Zl9v9+zJCxswycnnaM6sghc1/50GCgvqMcdmWLKFDxdDpqN8Tbjiu/lIm0kYMm23I1WMZ2rKjcE6hKCyLm4SITTGws04HTtrW03DV8Qgq6tjndT7MZR8iBhWxDC68yXFwiByfbIgOQBxiDUBNBJJixtxoreqWQmv9RQYtRn8qvJlcrO2EZ6pcaFumV8dQsACG+eqYns5p5yqCOg45bGiiWY1E/2Quh1Bjvpn6+PeIx4ynhF9Mbu1BGfQ8/sljMUncFEKdmxaZL8jjOV4LwYBmzhRrqRTac7g70AzZTabBZP6ZkwKwDKbxZ6X9qifPgppmdJOwriFcipWGE1LRMYxyAK32Q1YV1VTPRn8jVEHR3Rj8qmvMEE23DaPOFkn/i0rzWCDEw1rtlcK9QAhPA/s2Jj+6u8kuX5020DZkrL6h+PWhDqJ+DVEhqakY4p5jRqdg4Tb3+KTIA8cltY7g/GmtK77xiVNk/gcrZVh/trYe3q7cmTCv74ckq4ooQjUWDnkY6ApAu83HlKZqqaHHz8bIgrlhkGDvLW35Z24uPN5O8L4H"
`endif