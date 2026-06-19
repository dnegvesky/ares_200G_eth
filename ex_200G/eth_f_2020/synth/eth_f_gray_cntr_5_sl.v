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


// Copyright 2012 Intel Corporation. All rights reserved.  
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

`timescale 1ps/1ps

module eth_f_gray_cntr_5_sl #(
	parameter SLD_VAL = 5'h0,
	parameter TARGET_CHIP = 2,
	parameter LOAD_IMPLIES_ENA = 1'b1
)(
	input clk,
	input ena,
	input sld,
	output [4:0] cntr
);

wire [5:0] din = {1'b1,cntr};
wire [4:0] dout_w;

eth_f_wys_lut w0 (.a(din[5]),.b(din[4]),.c(din[3]),.d(din[2]),.e(din[1]),.f(din[0]),.out(dout_w[0]));
defparam w0 .MASK = 64'hc33c3cc3c33c3cc3;
defparam w0 .TARGET_CHIP = TARGET_CHIP;

eth_f_wys_lut w1 (.a(din[5]),.b(din[4]),.c(din[3]),.d(din[2]),.e(din[1]),.f(din[0]),.out(dout_w[1]));
defparam w1 .MASK = 64'h3cc33cc3ffff0000;
defparam w1 .TARGET_CHIP = TARGET_CHIP;

eth_f_wys_lut w2 (.a(din[5]),.b(din[4]),.c(din[3]),.d(din[2]),.e(din[1]),.f(din[0]),.out(dout_w[2]));
defparam w2 .MASK = 64'hff00ff00c3c3ff00;
defparam w2 .TARGET_CHIP = TARGET_CHIP;

eth_f_wys_lut w3 (.a(din[5]),.b(din[4]),.c(din[3]),.d(din[2]),.e(din[1]),.f(din[0]),.out(dout_w[3]));
defparam w3 .MASK = 64'hf0f0f0f0f0f033f0;
defparam w3 .TARGET_CHIP = TARGET_CHIP;

eth_f_wys_lut w4 (.a(din[5]),.b(din[4]),.c(din[3]),.d(din[2]),.e(din[1]),.f(din[0]),.out(dout_w[4]));
defparam w4 .MASK = 64'hccccccccccccccf0;
defparam w4 .TARGET_CHIP = TARGET_CHIP;

wire mod_ena = LOAD_IMPLIES_ENA ? (sld | ena) : ena;

genvar i;

generate
for (i=0; i<5; i=i+1) begin : rl
		if(i == 0) begin
		dffeas df (.d(dout_w[i]),
					.clk(clk),
					.ena(mod_ena),
					.sload(1'b0),
					.sclr(1'b0),
					.clrn(1'b1),
					.prn(~sld),
				// synthesis translate off
					.devclrn(1'b1),
					.devpor(1'b1),
				// synthesis translate on					
					.asdata(1'b0),
					.aload(1'b0),
					.q(cntr[i])
		);
		defparam df .power_up = "low";
		defparam df .is_wysiwyg = "false";					
		end else begin
		dffeas df (.d(dout_w[i]),
					.clk(clk),
					.ena(mod_ena),
					.sload(1'b0),
					.sclr(1'b0),
					.clrn(~sld),
					.prn(1'b1),
				// synthesis translate off
					.devclrn(1'b1),
					.devpor(1'b1),
				// synthesis translate on					
					.asdata(1'b0),
					.aload(1'b0),
					.q(cntr[i])
		);
		defparam df .power_up = "low";
		defparam df .is_wysiwyg = "false";
		end
end
endgenerate

endmodule


// FIVEMARK INFO :  5SGXEA7N2F45C2
// FIVEMARK INFO :  Max depth :  1.0 LUTs
// FIVEMARK INFO :  Total registers : 5
// FIVEMARK INFO :  Total pins : 8
// FIVEMARK INFO :  Total virtual pins : 0
// FIVEMARK INFO :  Total block memory bits : 0
// FIVEMARK INFO :  Comb ALUTs :                         ; 8               ;       ;
// FIVEMARK INFO :  ALMs : 4 / 234,720 ( < 1 % )
// FIVEMARK INFO :  Worst setup path @ 468.75MHz : 1.487 ns, From rl[2].df, To rl[1].df}
// FIVEMARK INFO :  Worst setup path @ 468.75MHz : 1.520 ns, From rl[3].df, To rl[1].df}
// FIVEMARK INFO :  Worst setup path @ 468.75MHz : 1.525 ns, From rl[0].df, To rl[2].df}

// BENCHMARK INFO :  10AX115R2F40I2SGES
// BENCHMARK INFO :  Quartus II 64-Bit Version 13.1a10.0 Build 343 10/23/2013 SJ Full Version
// BENCHMARK INFO :  Total registers : 5
// BENCHMARK INFO :  Total pins : 8
// BENCHMARK INFO :  Total virtual pins : 0
// BENCHMARK INFO :  Total block memory bits : 0
// BENCHMARK INFO :  Comb ALUTs :  8              
// BENCHMARK INFO :  ALMs : 4 / 427,200 ( < 1 % )
// BENCHMARK INFO :  Worst setup path @ 468.75MHz : 1.678 ns, From rl[1].df, To rl[2].df}
// BENCHMARK INFO :  Worst setup path @ 468.75MHz : 1.677 ns, From rl[0].df, To rl[4].df}
// BENCHMARK INFO :  Worst setup path @ 468.75MHz : 1.659 ns, From rl[2].df, To rl[1].df}
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqzEvcEaaSGRPoq20kFLihc8O8zICda3NTDsaXpiKZh4/CINuZIMlBnVF0dEDXNJTL8k3E6f2KYWwmSDI7v5zsw/0udvnp4aSP7V0lsoWGCxwHxS8x4gMqp6JJQJGOsF5pYfAU8gLyGSM2rfH//sRkyWVupSF3jU6Ej6FUfbCkL9CxE/nBNVZL7ojVrsKYXcWHhKeVtuXGnYafGg93CaX5fn6hrnLDMYBGIvO/CcPJfWlzHD1epH8cTCvO/C3UsCN/0uJsOz8oNM6Y4cfp4jwzZy1R2GCnLUrvKoOWIoI66/bMaHQg0NXvo99uymps6QwqLNfZw0bdkPUSZG/chFxNFC+OL3YW1ldn4UaksZAY4lvPCSV98XzslbAAEAL9rhEXxMmz6AObmVsKhqEYgl9cNPW5e3icqy4rJPMbOx7NoOr1c92wcOWsR7uXDIcNTdWdVjBuAJoAmpxiemK2II+nptPNJKF07T3La8N71AQpoohV/0kGAtUSk69MjjvlrAk6m29so2qktWALqL5PAJvaW3Q/UYh60gZ9fyp6h+nXZOo7UzgrFBa1g4PbBiddwZQ3WQUCbYtNtunm3kWaxfAsIuhWg9L+mAUp9MUcWRCGXFgOm/tfuPhB7x7zhIbJrqs6rH3me22vaiGWhMLLw/R4Wd2SepiF7RDrEiIqomc2w0PPdIrwmC1VRF0ZvaEei6T6jdbRyzKZyORvjwq2MLl5PRB6m2g2tSnqMz45gL12al8uMFKcx/Zs820TVyD3bKUdKfleDfEqZECIkF2AVjHzkA"
`endif