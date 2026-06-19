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


//=============================================================================
//Description
//custom cadence controller implemented using efifo_f
//=============================================================================
//Declaration
 
//synthesis translate_off
`timescale 1ns / 1ps
//synthesis translate_on
 
module eth_f_custom_cadence_controller #(
    parameter EHIP_RATE 			= "40G",
    parameter CLIENT_INT                        = 2,
    parameter SIM_EMULATE = 1'b0 
)(

    //input clocks and resets
    input   logic            i_tx_rd_clk,   //o_clk_pll
	 input   logic            i_tx_wr_clk,   //clk_tx_div
	 input   logic            i_reset,       //tx_pll_locked
    // output
    output  logic      o_custom_cadence
	 
);

wire tx_wr_en;
wire xcvr_if_data_valid_w;

generate
if(EHIP_RATE == "40G" && (CLIENT_INT==0 || CLIENT_INT==1))begin
wire reset_sync;

  eth_f_xcvr_resync_std #(
    .SYNC_CHAIN_LENGTH(3),
    .WIDTH(1),
    .INIT_VALUE(0)
) tx_pll_locked_synchro (

    .clk        (i_tx_wr_clk),
    .reset  (1'b0),
    .d        (i_reset), 
    .q       (reset_sync)
  );
  
logic tx_wr_clk_2;
always_ff @(posedge i_tx_wr_clk) begin
	if (reset_sync) begin
		tx_wr_clk_2 <= 1'b0;
	end else begin
		tx_wr_clk_2 <= ~tx_wr_clk_2;
	end
end
			
assign tx_wr_en = tx_wr_clk_2;

end else begin
assign tx_wr_en= 1'b1;
end
endgenerate
		  		
localparam CCC_DWIDTH = 65; //64 +dv on MSB
logic [(((CCC_DWIDTH/20) + 1) * 20)-1:0] write_data_local;
assign write_data_local = 'd0;

//custom cadence controller with it's ram disabled
        eth_f_ccc_w_fifo # (
            .WIDTH       (((CCC_DWIDTH/20) + 1) * 20),
            .DISABLE_RAM (1),
	    .SIM_EMULATE(SIM_EMULATE) 
        ) ccc (
            .aclr   (i_reset),    
            .wclk   (i_tx_wr_clk),
            .wreq   (tx_wr_en),  
            .rclk   (i_tx_rd_clk),
            .rreq   (1'b1),
            .rempty (),
            .data_valid (xcvr_if_data_valid_w),
            .wdata (write_data_local)
        );

always_ff @(posedge i_tx_rd_clk) begin
o_custom_cadence <= xcvr_if_data_valid_w;
end

endmodule 
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "K8GKddhxiK6cM0w3TyMOel1wJnGbgFraLLVUus4+OR4vUEdp2Fhq5vNwvX+OmHL9oxdNP+7xqbxBNfVqvi9oIk65u0sJFF5xGWUegWZfixjDd+/eISNj8dSYnEHfpe3nPN/xZk7LT8VIgZeENYKak2sGMthVw8BUD7blolnfyoB/o+Ce9ZPpdXyMuWrKKcx844QiriZ6vjU5HW7B1RlN1bl5DgZjn4Ni5c5rF+VjGOI8mGDr9w7FC79+DJwDp5jtf0Zb/grnI5ePiVwn2YH4NacTYMkvZTZI7fjrCc7AfaFsP4QhH2Yb8VJCGGoOIH5Jt8YCUMSif3iPfP31+Ddm1P76w+gjQUdKoaFMcFcQmPCP2vnPlEQnGijwmtwiZaun6vJ9/Cj8gfQpheyvO8v6DVn2mWTfpk+ag8vPbX75lXT0bKWWwQsiCHEtmiEmIR8WIMgbL1gGUTVKs6QHQG/JmO1sYuGLxYB32HdYpr27LIP3V1IWTyMkTwRuFOHfATtfWxoAIPPVdhOsTGDA2EJj2uebFjjII+jd0x/of0T9MSijHAO7s0n9OseBg3S084lJNWSyqxt7A7TOA8+hBTqyULsPg9/XawHAIoMljP27YG3sA9ycUih2v9255inJ2YARtvojkZvdRHEI5JC2VsTK6so8g7GSMBwWEcVjAkoBiirNe3HbAu+ve7oE5Fd2oPJci7cJDOMqIpFr4F1orvsbhCD4ttiL1/rBz0/c/pSFCP2M8y0Mziy8tNKolD7o7YdrPiLkAM/Iua41RL0tNTuXEQKFOAC+jWO4V9xeRFD/sN5D0WVhl+UkUvDThp5/RokNcCaAM+3zk3fNHlCGZl5T/CklRF23VJfH/qbjDmfH9pqGNxy0QZDjwxkf0bVWQI5K6RVkcJGEH74vNWQ4tXX0rM3bcE7Ynn8AAyY2ay6GTDvZZrzjFt1+jGaIcdi4yFcI+jZfjxKrs4gDoyla/RfG32FDwH1UFkE+3YUim0a02+Y5OR54RoZpXVwET540LG0I"
`endif