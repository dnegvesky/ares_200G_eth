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

module eth_f_reverse_2bits #(
	parameter NUM_SYMBOL = 32
)(
	input [NUM_SYMBOL*2-1:0] din,
	output [NUM_SYMBOL*2-1:0] dout
);

genvar i;
generate
	for (i=0; i<NUM_SYMBOL; i=i+1) begin : lp
		assign dout[(NUM_SYMBOL-1-i)*2+1:(NUM_SYMBOL-1-i)*2] = din[(i*2)+1:i*2];		
	end
endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flUGAK2jWYmQIMctKBYglOjlA/hxBsq71smtBlltiyJIZGdcXCdrVoiUAuXqcxmFs139KD7FQASKxJfw93hslLrcOUoqzTsf22E1jh8Cz6xRklNUoHrVUuujRcEe7ttkajbYMfCuXTv6m3RejZa9BHsvZ2V+kG7fIIXknTQuxdIDv0rzIXfVsB5pXeJSkTLgL4J1zcE3sVNacbAL9n+gH+Z+G74czV4SCB05ziHDHUHE2YOZwj7VL/bBeWjexreVemgIdrzOuwu10chjV0jo4e9PBQ1pzAbsQjIJDWHlJ6bJa5QV+TebwQCZBqvawwqo+ol1172eNpbEVL3atlCb4rWF29pFPGtRYdYnOn74MOX2yExMmcFuc+6Ek6swmqSTCrFXbA4C2U03SqxtckciNxLDE9IjA/MuNLj4zB7MkWeqCaRmjJDqjwNHVy736D5mDZbiQmNEFZUOUVcDj6FKmgLyPg4pChbPpZjkAdTk/9wsXjpYUNhah5wi2IhRA72ZxJGO6UUyg9e5u/arJohnAqW+qsTD6SD7FHZRb4VdCRaO1+BrIfS169qqlg6z/Z2kx5DJNBIDoMNJCCxU4qc3/LFzEnYQi1/XSRQT0U+7qK+rG3J7TJsbY8zrF2Pw9DDweLs2HsxHK8znGJAshzJCWZ5kTJ+xKRrPyUB14lpJYEM3Rr6yWu2FSOKBwAnfKNUb0XHTvSzkGpNbnuoZqa007jj1F4jQ7Eif/A8uNHBV8mIuRbzMNhmn78QqT6kIEW4Cb+uJI550kLX2tmpQl1wVZ3y"
`endif