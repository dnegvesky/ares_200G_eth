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


// Clocked priority encoder with state
//
// On each clock cycle, updates state to show which request is granted.
// Most recent grant holder is always the highest priority.
// If current grant holder is not making a request, while others are, 
// then new grant holder is always the requester with lowest bit number.
// If no requests, current grant holder retains grant state

// $Header$

`timescale 1 ns / 1 ns
//altera message_off 16753
module eth_f_alt_xcvr_arbiter #(
	parameter width = 2
) (
	input  wire clock,
	input  wire [width-1:0] req,	// req[n] requests for this cycle
	output reg  [width-1:0] grant	// grant[n] means requester n is grantee in this cycle
);

	wire idle;	// idle when no requests
	wire [width-1:0] keep;	// keep[n] means requester n is requesting, and already has the grant
							// Note: current grantee is always highest priority for next grant
	wire [width-1:0] take;	// take[n] means requester n is requesting, and there are no higher-priority requests

	assign keep = req & grant;	// current grantee is always highest priority for next grant
	assign idle = ~| req;		// idle when no requests

	initial begin
		grant = 0;
	end

	// grant next state depends on current grant and take priority
	always @(posedge clock) begin
		grant <= 
// synthesis translate_off
                    (grant === {width{1'bx}})? {width{1'b0}} :
// synthesis translate_on
				keep				// if current grantee is requesting, gets to keep grant
				 | ({width{idle}} & grant)	// if no requests, grant state remains unchanged
				 | take;			// take applies only if current grantee is not requesting
	end

	// 'take' bus encodes priority.  Request with lowest bit number wins when current grantee not requesting
	assign take[0] = req[0]
					 & (~| (keep & ({width{1'b1}} << 1)));	// no 'keep' from lower-priority inputs
	genvar i;
	generate
	for (i=1; i < width; i = i + 1) begin : arb
		assign take[i] = req[i]
						 & (~| (keep & ({width{1'b1}} << (i+1))))	// no 'keep' from lower-priority inputs
						 & (~| (req & {i{1'b1}}));	// no 'req' from higher-priority inputs
	end
	endgenerate
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "VkZYR0XFOa8aD0fwxj/ERa21vYlJAZ9BXVOgVMWJi8I8btBfk9I6artcMZCwumun7FZDMm63AFXV8hVwqNwMplIP4nIVOxvJcPemz3oP2qHNmfdY4/jh0dNMnfNxzdl3HGI4HZdOASLg3/rpDaVvdbK2WNg8/1YAotb/KSFMiSODKgPu0prDoERx9Z8ZPCGv9OiNv0zZtlU73wHvyi/PMHUJkwXQO5ST/CpYgRqXkkWM+i2uxl7rMASY/RvubkqbZLKjLyGwb2UYxtjoRjVV0QLzYKaxogJPcW5FxPcSZWfilUUgOhTc9fcycrE/kNjXmwpByTd2HOUinNxn0MNhRGqTPnC6k5tVI2CL6E7iAZhGcwXH9Re8PrRwEV3joh+FvoPrYWqLK7t7LGgCupI2+COwEWG8b866lZr7ohIO/SmRM9IpNOH0v1QfEATT0PQ3juuSHjakKoIZ5/0Udwz+GNBzNxf8cnk/9BgO6TYYItJL7lxSlkHet9dVrBZC8HIwoyDAHyAknRCVXInW9zXtz/s7fdbWIk5mhuZKt90L2+xCrldN8UeRZicG771Lw12+Hjc6eOcZBnzlqWNbTQM2rgpcplRbKrO6jKrA5hXh+ThmAoWjKqdwSl6Pkt6nKlVJYKKF+eiWaNWSZTxSae+hppr3rVpRATTfADpP1kuNQjI4+8hDh57cX3DTImcjSGt3JPmXmGFNAGC4D6uOW1y5SqnXSrwRCBrmnt+gUKr2QzmJFSd1bDg07QNw1zZTZYavu5PO6VaarQsLwLvOlVVSPihQ4I+g6P3jKRv5lSE0RSM9Jzpvg/TSDatf7lHLPFZ5D5sMQm1myJP0gUis73Se9ef/WIiuEbhrc0FiVX13nyI4uOouMlst7TuK6EFxGRoTDA81JTYTbAEdXUi7iNJLS7eurYC6vUUXdQVyabsPNDN1n7Rgq5v1XuLX+jXR44NpVA5gjVi9U3qoUax7tf1zKGOeGGfbj2DCGQxMwQ4AJv55nmpiE24Yhu742eLYFMGp"
`endif