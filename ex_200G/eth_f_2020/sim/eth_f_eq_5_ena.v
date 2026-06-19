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

module eth_f_eq_5_ena #(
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
defparam w1 .MASK = 64'h8020080200000000; // ({b,c} == {d,e}) && a && f
	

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
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqzAOR/lYx6n8yRxQTd62/hqS1r11k1iMUauILBGrIJJZe5oLjwopwZU2haDCwMHE9cd7pfjYxDqPsxO3ui1DH5BubXo9zc10t37D76ZP9l6rf054azQPye+KOMzSbQvR0I7swAMZd9fI2pF7ELsy0PdZBUywBqH5ZXknWULG9iW+4H5aXnIO7GUFCdMJbt98BU3qHUcuDeXRe/JsvnBMSz3qQExSjH5AHdcT4TUMrndcsdjyP3l8r2hqeZd0w4dbfhZ/FkGLNK6wTX7AmmIVc8zmC5LeDUISDZB9Lk/qENLDvmWMNbQcslBXIer6qBZh1j/ElGvqSP5DgP9+VcXLc6f2RZ1D/Nv1WQKAPkj1Km225jxMXecdFHqTevouZguRjSs/icaGe3kYoi+7vlvNwmVxbxudWz9ZrcRrC31oZQARUq9Cit3otqUAy1a2pzM0U3t+cK/hn2hVj10d4QTjNVuWZGJLWZXuNtWdOEZNA1nZNm+fsSNeygV7V+gEcvKtNs1NvXvmMwQzldl2NRQ9IvZ5LWkEDuNRWoRu+UgVeYhzBdkk+s44Njzf920xffbwjsqpUs3oNNUbldRfAw5msF4X7vrp8MQoBo1PUhcpqM7PHZ8lUQDHVljMm97FDs7vneCr4LO1+7KyOwZxAv1sEQ73iJdT//PzMmgJ69yRxo/RBeD4k3aq/li4+FdrJPBcVAZEQSgZb2LP1b5oE1lNBOpDY/SKKJ1GtHOGXOrGRX7XFV/1sbAbKqukueho1JKtcwrUF1Kl8clfRt9EmR4h4Oo"
`endif