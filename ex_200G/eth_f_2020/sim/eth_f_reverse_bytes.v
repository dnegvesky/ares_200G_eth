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

module eth_f_reverse_bytes #(
	parameter NUM_BYTES = 32
)(
	input [NUM_BYTES*8-1:0] din,
	output [NUM_BYTES*8-1:0] dout
);

genvar i;
generate
	for (i=0; i<NUM_BYTES; i=i+1) begin : lp
		assign dout[(NUM_BYTES-1-i)*8+7:(NUM_BYTES-1-i)*8] = din[(i*8)+7:i*8];		
	end
endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flEPusVYf/7WSWL52QQHbvZDoTSN9mh9nUueM4UcvIMtk5KGZ5j54I1sRwoOweelcxEe0ZU/UjAfrEObLVsgn8N5cPcjFquGyGmlDiT/Uh/DPU8ifzUEkAqocRL1QFnUL9pvd/sAhquucRbEAtk1a01e7WdCY7Xmj1e9EpFoN5s070HqFSxC9yGM3cXEB17nPCXO5oX1YyuMDOi3RoSffrFEJhPqs2xSyJ1fRGBM0j7Dk8eo/Wd2BBoWHXFX/vQcVLA6/XXikMUD9KPDEPn2PnXINbTvNYMdVAG4QVkuftxlGYAIwadoGmYLKzLdWDBiiyJ/30MMH9OvKAZTMfv4iwH52y6B/AZzxfY9sjfO2C52eM8gg1Au7UxvdUWq5HbHRXNZ8aWy9moV+tbdPJg6IvXWBTj8X3NFlGvxdMHrSyZP/0r9vCpP0Ma6ZDfnKVcRx8ETQZmML0zMmSLrOO+6XTGuS1vOGq7PonN+zpAITVXYSX2ioFcPqotsQJ6ZLjkOy9wA5hhxoA7YDwC+Vdrwfe3Dp2ZwYcIXoPnjOeEa4hz7D+mcrT2upyYvDYcJw/0vqZlapHCZwinuuI5CYey8ebelTkOXkOacwMmVuFd5tHkgtk4UB5+jt17IGn6AR+vCdPpxmhPZcYHeNpbTWSu/LUeDR6rMQ5Pb8hpI8Zp9dKxtFFsVQ70S46jmbW51YvfolL4EPDS4EA1obNS+dsap6iH1GLSTI2WtQPmh++d32WJxMFfnADcEcYRkQ1irJAHPlVINRfT31zYQJGbYDxX+TTz"
`endif