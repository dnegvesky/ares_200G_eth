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
// baeckler - 06-06-2012

module eth_f_reverse_bits #(
	parameter WIDTH = 20
)(
	input [WIDTH-1:0] din,
	output [WIDTH-1:0] dout
);

genvar i;
generate
	for (i=0; i<WIDTH; i=i+1) begin : lp
		assign dout[WIDTH-1-i] = din[i];		
	end
endgenerate

endmodule
// BENCHMARK INFO :  5SGXEA7N2F45C2
// BENCHMARK INFO :  Max depth :  0.0 LUTs
// BENCHMARK INFO :  Total registers : 0
// BENCHMARK INFO :  Total pins : 40
// BENCHMARK INFO :  Total virtual pins : 0
// BENCHMARK INFO :  Total block memory bits : 0
// BENCHMARK INFO :  Comb ALUTs :                         ; 1               ;       ;
// BENCHMARK INFO :  ALMs : 1 / 234,720 ( < 1 % )
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fmP3f6mcqMmfWmGEp48+wL+0ndbX+SEaQAS+5WlDfFfxzBnTVc9s9jRhgXbv1VDSwDXDni0xM3By+7DR/d6u8l6zo/kc00227gnMatZppWN4wz1FN2jzmyW0q2Jn5NibeE/TnqayWI9qI06KojNSW8uNcY7wDoBjeikoYJeb5IOWqpOsugEwrzpNIReIDLF64/HIFFNsXtmmdIcOlTYJXd446LxZErQd+3SGYNcnp2e7MTPuiMC/n+BRGS1H3mofGWGSkNrMwui1CJI3tHtbxNp9kaQq7jiPqqAN2lNyoeNb1cxkg3ps/jYmEaW0Wdh4yGWRKlVRhWj+C2xKopeQtOeXMbwC3zcR1XF3KmAWifqBpR9qeWl1sHYsULSfVMoOxDvCJY41EFHrpwszL555WrZZzS+C0F+nB/ZMqtewZEkdgNkg+9uDmmITxpsURqcohlAHAbaNFGwIiHF2AyABY8fhWyKYMXVNiEoURV3PXmHnV8ElUGmJmUURdXd16sjW4hbvfXv4M+kXUViUciWaRzgbZlTvMYVeQbnZgX/UXRJD37BiCX0GKpJcXl0lLG77X3QYLdiAiPF+HSfvNiKzqZZHJaJvrS+/06C64yYOK1DmFoN1kBoL8fcrtnU6cQYXjV6RY+2Za8LfHlBtXP5A5JsaA+0ibwgPOszo1GSILxkOffoIXoZhnapg1I2I7N6y2XFEKQnEpU20znIcLfeMGpcBXoy8uJw7NZ1TnwP4SUWA8rq34Io+8ggAjqGBRvapsGtcGGePvplYt3NtfvFuyRT"
`endif