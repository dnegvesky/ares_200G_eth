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

// Same as  ../../../altera_xcvr_generic/ctrl/alt_xcvr_arbiter.sv without timescale

//altera message_off 16753
module alt_xcvr_arbiter #(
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
`pragma questa_oem_00 "EjkVv/8yiotpCVxTBVDhs8xMEzQk92doIjAziJ7C818+v0ND3R/FI5d88o36YDVmZi8vg9bPmdNDX16InCcjSE1QZL2C74no5l9MP2rk71J6zKpRZ+HBM3dh9fOgl1x+aBfVU5lAyKemHZIRJveoWkmJAtdOxpGWMq4pFoumI8jO3Z0N5GUBuqGZJG5fLmyVSOHiFNjlUGdaqDEZ5oRhULX8TePZysGEJygdx/RUskHRzOS4HhxYm+NfH/WtqHx6w49cYm1L/iqPoA5Foucd/6x8PXpZWMWIOP0JvyOE2m2mhtBjpdgYnECC7y/tUia732j7+puKCZcf+NvKco1MTbf4DMqYmXi1OWsOAcTPFBOJSEytD2Ep/VijT/p7/4GbpPMePC/XF9vRVfkEtEfXjIKHsbJOZ9Q6PNx9P4z9JjxX90dFt/HHUn7i/WZ5jh6P+JcbRsVa2z85ZV3MLv7J22HVxhaJknuo3hYrxx8Qxe63U7hmwB7wOvlNq7hNB5FK0pkuk8wiS7YXlnFZFxq5pdYAG714CIsX65QT9IS0Bi44cikEpBZuk7gzSSwOlvAaJMSMmLNp5qpByDjLPkuuWRPQSDA0w/Q3DJ4WTnkLeYsH0pWuoDuFxrlAqpCx6tHHbnTt6/yAyvHp7JTVve5l0kTBq+mq6pA8UsTc26akEXJZsq2j5wlzHwdCCADs17E3FwRhqftyw0xkPwlAbKFgwt+rczwaAAcb4Oaapire7aBSYaWbs9cspGpd7oB0JCqYfySN1TlCAL39AeM/jMZRH8gzPiKJdKvKFsvLaEn2FTvQMRb/PiLUComQfO+oFoeLh8LuzMyJoFCZ7dwbGIDVn0W+NknkJMGfpf4x9dM+RTV3F4xE8JZOsQ3duIgu4wAOdJiiee/exbcjNE0OdEKdF/63Adwbz6zIfryG6P8ZN/FgPuy9b38vEOkHcgL4bxArH0wlEziDUiweFux0BRAGadSe48iKgbj3Sm9husQOMAtQwevmUx6HAFiV1QYlrvmz"
`endif