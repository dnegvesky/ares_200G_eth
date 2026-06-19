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


// $Id: $
// $Revision: $
// $Date: $
// $Author: $
//-----------------------------------------------------------------------------

`timescale 1 ps / 1 ps
// baeckler - 10-15-2012

module eth_f_reverse_3bits #(
	parameter NUM_SYMBOL = 32
)(
	input [NUM_SYMBOL*3-1:0] din,
	output [NUM_SYMBOL*3-1:0] dout
);

genvar i;
generate
	for (i=0; i<NUM_SYMBOL; i=i+1) begin : lp
		assign dout[(NUM_SYMBOL-1-i)*3+2:(NUM_SYMBOL-1-i)*3] = din[(i*3)+2:i*3];		
	end
endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fnXDYArWFdAgNbsdNNCxisdEyXuHyy3+vBiKjApWrGezWH025UH4LGfRsuGS1lACCb1QgR3TYPAFGxLZBFCyCdTjUq49/5v8osw33ot6Uoxg851irRXdBk9sK6oBd7QTDWQO1WUOCflEdp4Yw/Y0DpqjH+P7TNvvpO1qXteVOgShiinDXR7g1sXyMVGR+Cjizz8rKL1jyimUcLkXw2ABzdiysHsSgNQMVeWvWnR4eMPLZOXC2bAhq4RKrg52EwlJ39BDnzBFeDC+KuXO8+z3h0KWjc0KQKcUemlBsPbxKARkVk0T2WoTTZy+EUDwj/pcwC0WFEiSXtXRAeCiiEdmECBgaSmliZ2hH3/lQLlw7zJ5ekPFrIR0nJGtRjrc5NJ3syZb1v/gt3ywWfEvzrT15W3uh8WpUFig/8AVzhpBcF8hbXMz/PnW5VG4Oek65YkLmsjz/zvLBZGdRapF/MM7iXn5NdrsKORRB96TnXwrnKQ+jrKS4aAp4/lDitWnOsgpIH1TmQKKhwmKsrbnWp7XvZOqeb7A3D/vp2yvxgC7+5j5kknoHhL+Cd/PxbJBc7KgFcl3ESlbIuDPLylH94vVdrxBShW4L9q9r7MsSyhhErDaNgVq+ffZt80EYYxwbXZQkchlyiDdWgGpZjMwMg7mtWFcJuxrvI/J47nxkAWLJEpp3XqidlAikUKN32n2f4V6q0jiAIQ5ZP9eWIXZX9603J3XN4sUTLT79UD2YYYwFaHxjaQPChV0Nr1q41gYlqy0OhrMK5WqFuKB2hFkPdIQ635"
`endif