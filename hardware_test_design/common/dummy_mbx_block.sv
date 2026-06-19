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


`timescale 1ps/1ps
 
module dummy_mbx_block 
(
        input  wire       i_reconfig_clk, 
        input  wire       i_reset,
		  input  wire       start_f_tile_reconfig,
		  output logic      f_tile_reconfig_done
);		  
logic [7:0] counter;
always_ff @ (posedge i_reconfig_clk) begin 
	if (i_reset == 1'b1) begin
		counter <= 8'd0;
		f_tile_reconfig_done <= 1'b0;
	end else begin
		if (start_f_tile_reconfig == 1'b1) begin
			if (counter == 8'h64)
				f_tile_reconfig_done <= 1;
			else
				counter <= counter + 8'd1;
		end else
		      counter <= 8'd0;
	end
end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAreKT3FxYM4NKHzefjfzeX9jo0cNVa2K4HBjLnWBb+F90O99axBUO0evVIFyfixO1qi7GZjhemeRB+uvKLsSlvFRgX0b5ytGID7N5EhuzEDuGad8iG65aoZoqMM3Zsg8AzS0oGC9F3YozlXglmWzOWvb5lpMr3q2Df+fGtSLPDKwghyG8nG13Ryjp/lG5hJN53uk0jvvgBy5CTACEG3RfZNub1vMrubGYCzU0pb53jfFHHBRfICaNYG+0rEh52JhFoYm028aphykg6UduYeuPVK3ZCsTJbSSEJ4UD9Ktug5ofmUEZOfZuNA5utxqXMZxpduPbS+UVEvye+UTRqwBJoMyVt4sltErofPGpg4YFMzAWAqsZBqEuAAWX13jQ6Uq0dtrzNfyKQDbRa+I+AS0eWRIBODA1FAGdX8z83fmaYtSlsrksB3Cyw/disi4qr0Ya1Q2PyqytX8AMR6lC/zks1o6nwNcQ2VWvpvJwgCSZcVSAgE+lREfVzsKYtejP81E1xXXYezrhuOc+L9EkaR3iBINn77/sIugbME59aPefIM16vnHBZfmpvc2gGW7sdsNQr8ac4QFWBHPmt5jroKSWXbhfGefyaxZbVJ3EtrSaZjLHsvf70j5RFZid8Qdobz58mgEmBMuE0CIi2sA06pDpkoK0UKJ9awomdddaB5iTGHFHqxK8zraC9T/VjYKsEQXMFuyQ5U0e29F9y9T0vBLbPTdtRo0k45/QDZC9rv74ELR3PNF30qJO2Yz066qoBQF7hN6+ttDCERRppqLi7cUX05"
`endif