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


// synthesis translate_off
`timescale 1ns / 1ps
// synthesis translate_on
module eth_f_ready_gen_100g_a #(
    parameter READY_LATENCY         = 0,
	parameter EHIP_RATE             = "100G",
	parameter OUTBLOCKS             = 4,
	parameter MEMBLOCKS             = 8,
    parameter MEMDEPTH              = 'd32,
	parameter COMP1                = (EHIP_RATE == "100G") ? 8'd8 : 8'd2,
	parameter VIRTUAL_USED_PRAM    = (EHIP_RATE == "100G") ? 8'd39 : 6'd17	
) (
    input   logic                     i_reset,
    input   logic                     i_clk,
    input   logic   [OUTBLOCKS-1:0]   i_num_write,
    input   logic   [5:0]             i_read_ptr,
    output  logic                     o_ready
);

    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]   virtual_writes;
    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]   virtual_used;
    logic           partial_full;
    logic           ready_delay;

    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]   num_add;
    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]   num_remove;

generate 
	if (EHIP_RATE == "100G") begin
		assign virtual_used = 8'(virtual_writes - {i_read_ptr,2'd0});
	end
	else begin
	    assign virtual_used = 6'(virtual_writes - {i_read_ptr[4:0], 1'b0});
	end	
endgenerate
 


    assign partial_full = (virtual_used >= VIRTUAL_USED_PRAM);
    assign o_ready      = !partial_full;

	 assign num_add      = ready_delay ? 8'd0 : COMP1;
    assign num_remove   = o_ready ? 8'd0 : COMP1;

generate	
if (EHIP_RATE == "100G") begin
  always_ff @(posedge i_clk) begin	  
			if (i_reset) begin
				virtual_writes  <= 8'd0;
			end 
			else begin
				virtual_writes  <= 8'(virtual_writes + i_num_write + num_add - num_remove);
			end
	end
end
else begin
    always_ff @(posedge i_clk) begin
			if (i_reset) begin
				virtual_writes <= 6'd0;
			end 
			else begin
				virtual_writes <= 6'(virtual_writes + i_num_write + num_add - num_remove);
			end
	end
end	     
endgenerate

    eth_f_delay_reg #(
        .CYCLES (READY_LATENCY),
        .WIDTH  (1)
    ) delay_rdy_fb (
        .clk    (i_clk),
        .din    (o_ready),
        .dout   (ready_delay)
    );
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flyepzsknMlfWnXyFEuOTIhZ61aRYrSbo9x/9rwU0N1jS5scARTyzbHBdWDaZsQr43/On4icZZZwcqLBlDgMmYHrhLo2j4pw6tQ4yQIm3sL4IXaRpVkkTkrzOxZdEFU4k9hgZX/9aoBNaRxtn0hqGgIMHl4xwRt8Pf+ACXXnAYO4OGrE5H0z60le4mv5HDRwOgtfsqPiiJTwABMDcIAcoYrqGisJvfoCXmILFELoBmvoCwuhBVs5k0h5d1+Q8tQmHAPRhfW0IW7ubgoaf+RuTLsyHI4L+//Q1divUJwNTSVr12JV1eNxWiDoqdnVLLgluZKNvbANQIt93uMtW6kfGe+SH91cQSceYJzA5XTyjRZ9sdmAfENTBGQvrJ4TGUz4In5NQTmooGK987wufu2X880fLwe4uLbABNkOIzyNmmlmLSwk5NmuRq4rPYVHxcUEQ4thcx/3XwKdGcugS0GPb3Ae6QY9yNZ7j7KiK3KgIvq7Cu4zSNJguXnjnkZcx9AvFXIkMofm62PkTkgwd9jgzjY07h8jxP09ZjohAQ1pCUtHm5LkVirnKNy7h9OSCRwKVzvzQ97NFKZLhcDobN3TCh/7ftm0s1NOFKPNWFsud0CG8A7ibZ3+RMHl+8P5zB6GmA2HOla4ohSgMI9PElXM6F6zqLWf2+QK/Axi8VlcJvRsxb7Y/8D0zRZ9jKyDXx3aGWJL1DiOk6Siap8Fpw9nYKM/QaTSKaQCA84jJTf40L91R02D+TcTDl9w2acibR2HCEkObYmj8xgSzH7LSUZMQ4H"
`endif