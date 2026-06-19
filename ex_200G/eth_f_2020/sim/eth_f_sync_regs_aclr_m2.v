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
// a particular purpose, are Intel disclaimed.  By making this reference
// design file available, Intel expressly does not recommend, suggest or 
// require that this reference design file be used in combination with any 
// other product not provided by Intel.
/////////////////////////////////////////////////////////////////////////////


`timescale 1 ps / 1 ps

// baeckler - 01-08-2012

module eth_f_sync_regs_aclr_m2 #(
	parameter WIDTH = 32,
	parameter DEPTH = 2		// minimum of 2
)(
	input clk,
	input aclr,
	input [WIDTH-1:0] din,
	output [WIDTH-1:0] dout
);

reg [WIDTH-1:0] din_meta = 0;

reg [WIDTH*(DEPTH-1)-1:0] sync_sr = 0;


always @(posedge clk or posedge aclr) begin
	if (aclr) begin 
		din_meta <= {WIDTH{1'b0}};
		sync_sr <= {(WIDTH*(DEPTH-1)){1'b0}};
	end
	else begin
		din_meta <= din;
		sync_sr <= (sync_sr << WIDTH) | din_meta;
	end
end
assign dout = sync_sr[WIDTH*(DEPTH-1)-1:WIDTH*(DEPTH-2)];

endmodule

// BENCHMARK INFO :  5SGXEA7N2F45C2
// BENCHMARK INFO :  Max depth :  0.0 LUTs
// BENCHMARK INFO :  Total registers : 64
// BENCHMARK INFO :  Total pins : 66
// BENCHMARK INFO :  Total virtual pins : 0
// BENCHMARK INFO :  Total block memory bits : 0
// BENCHMARK INFO :  Comb ALUTs :                         ; 1               ;       ;
// BENCHMARK INFO :  ALMs : 17 / 234,720 ( < 1 % )
// BENCHMARK INFO :  Worst setup path @ 468.75MHz : 1.702 ns, From din_meta[22], To sync_sr[22]}
// BENCHMARK INFO :  Worst setup path @ 468.75MHz : 1.705 ns, From din_meta[13], To sync_sr[13]}
// BENCHMARK INFO :  Worst setup path @ 468.75MHz : 1.708 ns, From din_meta[13], To sync_sr[13]}
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqxDaQSuloL6wjmQXkgckeJzBte4Lva/Z52umS+k7nGxigJhIVd6xZzUoQ4oJnTHnZb7BMwEbuKjBWIX2qv6Kwu5gZjTzTFla2yiGQF+Y2kvU45iRZYiBGrdu9oEe27GTQc4CgWgJdcU/R6n6oqRV8Vtde3pZ5o/K67iVsVNXhkUFlKQ6bTU+zVxiaR9uuDh80bJGIzZb+3APCDrekdnsX4EvYmaQVRr29AdE7iGqkZMAF7mP1ozDLGDok12v0gDl+95JSve8Yiz0QBahAaudgE/7Y2vAzVvBd9mKwjScne7boEiS6ay7BK2Ar7l5tx+7F+7XR3KDup5vRvwAM84hQGza/3hFNZ6z7fY73aBxTHBCVSp6AYMDsSZElgXkfX3p4PXhfFX9C+GeIxext/xRX4VVofvCWUOeOlgEWN8sN8xpSM28V8FZdprdrFwQBycCqTy3RdalSoV9UnXdTnDm3tz748hPNgLShhdbFWP+mFYpgvB7NXAIyNwWBQgPA5ykiOObbmxrHrs3MLLBBFeiomMpoBdCVQtv3vO9hxzZr6ytSr5C7vpibzPhys1AXW46ZqBJrWDyX8pihxwv5a6HA5LTkxA2Kh+TEJllTbwHussRqEnMnAGER4y3xyQhGA/J2evct5MftJCevclfTIOse77q7SoI9Lm5yxdMAiIH8NxXUEcIQiWBTrNZKpngFKwx+AtbE9YD91wW57Pk1lgEAeBUXE8weXd1DfjfFIimoxnr4P3mp+du1GrVXULWp65eSSvbbiPqmSzXZ5HHmxakrps"
`endif