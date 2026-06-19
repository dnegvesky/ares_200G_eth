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

// baeckler - 01-17-2012
// separated in case we want to force the LUT decomposition

module eth_f_gray_to_bin_5 (
	input [4:0] gray,
	output [4:0] bin
);

assign bin[4] = gray[4];
assign bin[3] = ^gray[4:3];
assign bin[2] = ^gray[4:2];
assign bin[1] = ^gray[4:1];
assign bin[0] = ^gray[4:0];

endmodule
// BENCHMARK INFO :  5SGXEA7N2F45C2
// BENCHMARK INFO :  Max depth :  2.0 LUTs
// BENCHMARK INFO :  Total registers : 0
// BENCHMARK INFO :  Total pins : 10
// BENCHMARK INFO :  Total virtual pins : 0
// BENCHMARK INFO :  Total block memory bits : 0
// BENCHMARK INFO :  Comb ALUTs :                         ; 5               ;       ;
// BENCHMARK INFO :  ALMs : 3 / 234,720 ( < 1 % )
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqx6SXl5J1nGD1e8Bn2RHgITsxgl8QU/YZTa0DdE2oc2RtfTV5qroey4wZz5V53Q/WciB+aRn5owpxHOfqz7eX3hz63g7adNmGf5J/WqUR4riS+D4OsTXPSye7if8xDHreN4lC0NYiCIkLbApj6T9qbEY+p7qPdN6SeHDGRNHkzyLO/dj8urNAs83gAcgB5P30QHDn9oBmYCaclk1xOD+IuzXUovJulJus9uWSCKwna3gGiPM/RfBiJtNPwdwmcl1raUd+4237y6LGltThhBKR9HzrrNQ/rMlhFzP/utqb5RbQgxWp+d0c71cweYHjXa+44idrr5J6NqX7JQxxLLI4vZBwEegvMw1pVGxqZywDoAK3cbmIFf94ASgfFvlAtXlZb7m25nNzfLRF8T45l8dPwwxAgnMSLTyx2uTHIKaw0wxJ8RHJ2obxIsyCo3yDqPyy2ZzoNko1pcSrxZ5tLCEnuQ55PPpodXQMmoTcPcX/QlI6wdV6EYylL24I3j5vmylH8cK+wFyqJq/t4t1N7puuCDDTSrW/I294ahk6c9Ri92gz89KqCi56DyixFd5zdL4wI4O1at/eVUT31Te44GBzDz0U5PFcn6fbV2Wj4/hsuu3SXCivrOTuFeoQsPYGl4M+qo1CJXeYuHe7irvpVeHzPI7kI8YifFTDf34K2bwNak3Aj/xqd+PWZhzb8OQzDVfk/iO7D0FsJv/zyoEYUoNzDIe/GrxvqxE6px1LE3TjOuRvVTm6eBQl+hYV/CZ3nyJvUSZlq3bWrux4FwxNhRaxLM"
`endif