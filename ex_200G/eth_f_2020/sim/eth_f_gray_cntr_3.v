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

module eth_f_gray_cntr_3 #(
	parameter INIT_VAL = 4'h0
)(
	input clk,
	input ena,
	input aclr,
	output reg [2:0] cntr
);

initial cntr = INIT_VAL;

always @(posedge clk or posedge aclr) begin
	if (aclr) cntr <= INIT_VAL;
	else begin
		if (ena) begin
			case (cntr) 
				3'h0 : cntr <= 3'h1;
				3'h1 : cntr <= 3'h3;
				3'h2 : cntr <= 3'h6;
				3'h3 : cntr <= 3'h2;
				3'h4 : cntr <= 3'h0;
				3'h5 : cntr <= 3'h4;
				3'h6 : cntr <= 3'h7;
				3'h7 : cntr <= 3'h5;
			endcase
		end
	end
end

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqy93AWYmGwvQDoffDwv2si6lGtbk0b60kXZ3aIZUcTJBCpZ9cuQ+3zjai9PCKerVACmgN/3P3lf1sZU5mjX6Chkaz97UHEmxEN8vfa7H/5qHmDMEvL5+FtAagVzJ0FlpPwBe8M706ncRd7E6Ap4VEL2V3CPXIl7J9QE5LfQrYmbg4bj1P8qGJ/dwPhDeMIFqJ6abAlMhAObPKDC00K8acLjHd9r8m/JfG7aCP7CkL7NKq74Scylhi/RRe+O0eFQkvG6JnUWFZ4eIycXDd92cpI24TCjl7FclMB4e9m5PyNDNsnD3w9FSDwwbLavB9yIG3zxZaDGkhuuYNJVVfy4Epg23VoG+EUQ3Ije2h+5Bvx/HuA2ePPib3k3xvurBuAqTb8WqAiHgIyvTONqPY1dXYMbimpieVvCZOs5ZlQn9wxtLzLlu9MAs7WBYMJ9BP1PrQTPTAZPCLub/gacH74ccaw2WSfMCyj5UlteuE6SGUqVbQr4iP8Qh/zy8fc/v1uZv48H1fKhJY8Jr7/3X769656OK7GpWhuhfpjSYhKhALUNpcsl3lEVpRfkIELFcY79Qi+SFQMfgSYhsWJQ2v+j+i3398iTjCT/YIRemFl43KnaZCWTGoX8BjwHfzpuqB+MpgxbYT2a/4g1qzLe8Iwvx9/NnO+uk8I8fNbh+XhdZ3MQqXqmd8ggEPim4qDYaTm2ma+e9sxZr5qSKUa7KVtind+g1+RTO4dVxsCQiEtlfBMH020LeepT4YJHsn1Bw6NQ8t38oB1B8Izf5INrLmNNU3ZM"
`endif