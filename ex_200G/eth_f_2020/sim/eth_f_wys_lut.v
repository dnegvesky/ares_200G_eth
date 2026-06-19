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
// Copyright 2013 Intel Corporation. All rights reserved.  
// Intel products are protected under numerous U.S. and foreign patents, 
// maskwork rights, copyrights and other intellectual property laws.  
//
// This reference design file, and your use thereof, is subject to and governed
// by the terms and conditions of the applicable Intel Reference Design 
// License Agreement (either as signed by you or found at www.altera.com).  By
// using this reference design file, you indicate your acceptance of such terms
// and conditions between you and Intel Corporation.  In the event that you do
// not agree with such terms and conditions, you may not use the reference 
// design file and please promptly destroy any copies you have made.
//
// This reference design file is being provided on an "as-is" basis and as an 
// accommodation and therefore all warranties, representations or guarantees of 
// any kind (whether express, implied or statutory) including, without 
// limitation, warranties of merchantability, non-infringement, or fitness for
// a particular purpose, are specifically disclaimed.  By making this reference
// design file available, Intel expressly does not recommend, suggest or 
// require that this reference design file be used in combination with any 
// other product not provided by Intel.
/////////////////////////////////////////////////////////////////////////////

module eth_f_wys_lut #(
	parameter MASK = 64'h6996966996696996, // xor6
	parameter TARGET_CHIP = 7 // 0 generic, 1=S4, 2=S5, 3=A5, 4=C5, 5=A10
)
(
	input a,b,c,d,e,f,
	output out
);

// Handy masks - 
// 64'h8040201008040201 {a,b,c} == {d,e,f}
// 64'h6996966996696996 xor 6
// 64'h8020080200000000 ({b,c} == {d,e}) && a && f

generate
    if (TARGET_CHIP == 7) begin : fm
		tennm_lcell_comb s10c (
		  .dataa (a),.datab (b),.datac (c),.datad (d),.datae (e),.dataf (f),.datag(1'b1),.datah(1'b1),
		  .cin(1'b1),.sumout(),.cout(),.shareout(),
		  .combout(out));
		defparam s10c .lut_mask = MASK;
		defparam s10c .shared_arith = "off";
		defparam s10c .extended_lut = "off";
	end
	else begin
		// synthesis translate off
		initial begin
			$display ("ERROR: Illegal TARGET_CHIP");
			$stop();
		end
		// synthesis translate on
		assign out = 1'b0;
	end
endgenerate
	

endmodule

// BENCHMARK INFO :  10AX115R2F40I2SGES
// BENCHMARK INFO :  Quartus II 64-Bit Version 13.1a10.0 Build 343 10/23/2013 SJ Full Version
// BENCHMARK INFO :  Total registers : 0
// BENCHMARK INFO :  Total pins : 7
// BENCHMARK INFO :  Total virtual pins : 0
// BENCHMARK INFO :  Total block memory bits : 0
// BENCHMARK INFO :  Comb ALUTs :  2              
// BENCHMARK INFO :  ALMs : 2 / 427,200 ( < 1 % )
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqyYutcbhuE41Zz3sRsBotJKNz8ZeXlh/zYTqDhmG9RXkpcWtkSgH89BTRTLui1qsFbCywZQb9ZWWdALqVpefpz5xNipvWXMsjNsPXucqKfKOlnSLNcE/YHjIcHhimBDHMllvRFKs85T7lqtAbck+ppIGjVcrF4APC7kugImaOPb5SrMUHwKNLpsxcfDOHfgu2x4eL5qJbHf4Kpo6686Ef8TbUHWhe3kYRSHJcrIo+60qO0foaG9KNRFpr5StxzK5E8x3CpdTWcEh+LPdPreKjChQdsGT62jTdXLs2DKKzMxY56eY0hzati7Mnu36UFk8NKgvZ3dDrLBdjMxtOc/Xj5ur5x2Xuk3QCFwiWME35XxHODnutQ5ZRj8yfmzj693Zu4QjGbfJa3BpyfbzmNct8eX/p4MUZhwz+bFSbKhLwhYWM47b4WAHtRteUHS54FCzz6g9SoGFhuFMn4RBw8+0csIHpIcEei3FWqkvRkHyqDyGGx4qZ5QSge8EIVVGSB53iZmtagXziH/JZo30CNuPgQ/stFBgyxAs/iMOiW/SK/uDmo0WHpqrYxzp63cNyR8LUpSS3wtCOdRvzNoahEnhZpfZABuFSRGsmZgAhOANAU3U0CLxgzTlgBK5AXbOa+qysFeNCOY0HewydNjmcyVIVae1JoFsffNSh4I4O7PT7d5BLrP/1wjIpzO+oqdhu0JuiDzaXdmceSOFnw7TndjjnGGVjU54vx06qdkmp3YaeQ8FAmXXSmLuRCMXc6hfkCMaSAN7O3Dc7Ly17sqbqeoH5lL"
`endif