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




module mem_ram #(parameter DW = 8, DEPTH = 16)

   (
     
    input  var logic clk,
    input  var logic wren,
    input  var logic [DW-1:0] wdata,
    input  var logic [$clog2(DEPTH)-1:0] waddr,

    input  var logic rden,
    input  var logic [$clog2(DEPTH)-1:0] raddr,
    
    output var logic [DW-1:0] rdata

     );

    logic [DEPTH-1:0] [DW-1:0] mem;


    always_ff @(posedge clk) begin
	if (wren)
	    mem[waddr] <= wdata;	
    end

    always_ff @(posedge clk) begin
	if (rden)
	    rdata <= mem[raddr];
    end


endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMApId60vpN5wWYZKy9dOVgP48TsZUvWBRnNhSJuTAY5AG2OpRcAPvViIHjHgDVZ/y662o6S6w2cwhCSDQWd92Q8SkfKWAd/JaOCEUKM06ULFH0zeENRW9DHorVBe8+VzwhXzl5vaRGrT5trr+4kdp1Cajd1fGBMxB7RT4EanyF+cQKWAIaBL+FyoMlKbOFuqFQIk9VZTngz1MFon+yemcAX5J9L8WpJoH5QUJgZnv9vCgMpFkH1s657AvFBaKs6HlIK3jRbp4HCMNj+EqYIjaJhfUTPYmDQDH5anu31hFgREB9Y0lBP59da/nqjnDaiZZpn1n2uy8b2GCs8NdrolJIPC8jF1otXUg8QE11uqonaXaQbxdq5TmU7TqoWnElLuwgCViMZrXFDxa9WF4m7UBgQDHoR4E3Kmlonza0JbdyijWyLrXwfmj+XiInPlH52HtcVao9EMJorOj20YKTtNlbBgZ4/b0+pJljiY7vT0m0hcrYWmrFzbtBBSqI52yVUWu92eySl7v6GoS0iMObe7lrRi3z41zuI++vKnlCmWzECUpBcSB+NOuVlx4OACcFSNhfzWtzGTvAurOSiTNg4bb88D8MXY/a2Atlv6oqseBRSj97764eY1kdXcYN+dUlr+PpIP2lP/f+YDxjvfSs6w44r7BNk4wxKz7VdxlffNejBNj85WPuUfRsuj/Z+0kcAsSInuPxo94bZpHt3qfkbNj8G2EC/wKkhU5CLb+X2pSKbAYBdLwejiRVf+ooEMhbA59UjfEUWJB9ilJqzhYkNcB3Cg"
`endif