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

// baeckler - 01-25-2012
// force the decomposition of 5 bit FIFO pointer compare with enable

module eth_f_neq_5_ena #(
 	parameter TARGET_CHIP = 1   // 0 generic, 1 S4, 2 S5
)(
	input [4:0] da,
	input [4:0] db,
	input ena,
	output eq
);

wire w0_o;
eth_f_wys_lut w0 (
	.a(da[0]),
	.b(da[1]),
	.c(da[2]),
	.d(db[0]),
	.e(db[1]),
	.f(db[2]),
	.out (w0_o)
);
defparam w0 .TARGET_CHIP = TARGET_CHIP;
defparam w0 .MASK = 64'h8040201008040201; // {a,b,c} == {d,e,f}
	
eth_f_wys_lut w1 (
	.a(ena),
	.b(da[3]),
	.c(da[4]),
	.d(db[3]),
	.e(db[4]),
	.f(w0_o),
	.out (eq)
);
defparam w1 .TARGET_CHIP = TARGET_CHIP;
defparam w1 .MASK = 64'h2a8aa2a8aaaaaaaa; // (!({b,c} == {d,e}) || !f) && a;
	

endmodule
// BENCHMARK INFO :  10AX115R2F40I2SGES
// BENCHMARK INFO :  Quartus II 64-Bit Version 13.1a10.0 Build 343 10/23/2013 SJ Full Version
// BENCHMARK INFO :  Total registers : 0
// BENCHMARK INFO :  Total pins : 12
// BENCHMARK INFO :  Total virtual pins : 0
// BENCHMARK INFO :  Total block memory bits : 0
// BENCHMARK INFO :  Comb ALUTs :  3              
// BENCHMARK INFO :  ALMs : 3 / 427,200 ( < 1 % )
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqzc+YFI+4VL9LaR093kgfy8TkZv/L8V8D8opeSTATM30sFVRn3wSd9zTo49xgrMQ1rxGrFTUxoZWCUHl/1tB2tbGGGlLe2kdDxu0AFmsXC+Uj4myY0rzUGT4TcnXmQQzDpjXq1TdOGDVrQaysTkT1NIIasYNMkKyf4WPD3odRPwcGgtki2BcYOQ3tRPBaq3iSg1SZogvXI4dhA1tjXYEMLvb3T5jbtg3NHiVFqvb7MpNWEFkG2cfXAcYEpE9v3oAFalmCYG/DVlsKzsjDx9IVHaVWYhTSg14PEBEV03hoq4Q340E0dTu0XpAOCnqjlaqnA+jM4KO4s8Tah2jLtWKvB3lPiRiu8UTLc8ncz3G2YjtHFGIN/RRs82bHd6bMEYzoYUZnZWEgDN9qKPFBia2dnoTd/2Bdxw37sbuL9PoE8G21cLcg6BN0GyonSaMy2jKmiQIdtP0c33f5GPcufJ06Uq5DulPcxB02jxz7tPgnHSP7+0AeNvXQNbTnkZkWa5OUaF5Q5OboW/QnVFJJ6jxaJJuflFQMRViHgbiMSe8RVnG9m2NvaHrcIx5zigdqMhvro2PaWj0LdDSvoQ67Rbqjx7emfTNOXLJ0MUWU7Xqs77v4VqAKw9Gl7XHkpmoTPFipAUc9x7lXbAY+DO2aJGeHhqHxg7Qyx58rbQyD+dxkMBd032/AtBi6tZ/UdvKqkg5XWZt9vBpqMBbco1yM9EBc8x3aEITl6mcHVBq+UEkt72X9mhP/ynVJBEHT2z5XP/ApPdQONOXQj8KqusQcX48QDI"
`endif