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

module eth_f_pointer_synchronizer #(
    parameter WIDTH = 16,
parameter SIM_EMULATE = 1'b0
) (
    input   logic             clk_in,
    input   logic [WIDTH-1:0] ptr_in,

    input   logic             clk_out,
    output  logic [WIDTH-1:0] ptr_out
);

    logic [WIDTH-1:0] ptr_gray;
    logic [WIDTH-1:0] ptr_gray_reg;

    logic [WIDTH-1:0] ptr_gray_s1;
    logic [WIDTH-1:0] ptr_gray_s2;
    logic [WIDTH-1:0] ptr_gray_sync;

    logic [WIDTH-1:0] ptr_out_wire;

    eth_f_bin_to_gray #(
        .WIDTH      (WIDTH)
    ) b2g (
        .bin_value  (ptr_in),
        .gray_value (ptr_gray)
    );




//`ifdef ALTERA_RESERVED_QIS
//localparam SIM_EMULATE = 1'b0;
//`else
//localparam SIM_EMULATE = 1'b1;
//`endif
 
  

intc_sync6_m #(
	.SIM_EMULATE(SIM_EMULATE) 
 ) mlab_sync (
			   .din_clk(clk_in),
			   .din(ptr_gray),
			   .dout_clk(clk_out),
			   .dout(ptr_gray_sync)
		   );
			   

/* -----\/----- EXCLUDED -----\/-----
    always_ff @(posedge clk_in) begin
        ptr_gray_reg    <= ptr_gray;
    end

    always_ff @(posedge clk_out) begin
        ptr_gray_s1     <= ptr_gray_reg;
        ptr_gray_s2     <= ptr_gray_s1;
        ptr_gray_sync   <= ptr_gray_s2;
    end
 -----/\----- EXCLUDED -----/\----- */

    eth_f_gray_to_bin #(
        .WIDTH      (WIDTH)
    ) g2b_read (
        .gray_value (ptr_gray_sync),
        .bin_value  (ptr_out_wire)
    );

    always_ff @(posedge clk_out) begin
        ptr_out <= ptr_out_wire;
    end
endmodule

module eth_f_gray_to_bin #(
    parameter WIDTH = 8
) (
    input   logic   [WIDTH-1:0] gray_value,
    output  logic   [WIDTH-1:0] bin_value
);

    genvar i;
    generate
        for (i = 0; i < WIDTH; i=i+1) begin : bit_loop
            assign bin_value[i] = ^gray_value[(WIDTH-1):i];
        end
    endgenerate
endmodule

module eth_f_bin_to_gray #(
    parameter WIDTH = 8
) (
    input   logic   [WIDTH-1:0] bin_value,
    output  logic   [WIDTH-1:0] gray_value
);

    genvar i;
    generate
        for (i = 0; i < (WIDTH-1); i=i+1) begin : bit_loop
            assign gray_value[i] = bin_value[i] ^ bin_value[i+1];
        end
        assign gray_value[WIDTH-1] = bin_value[WIDTH-1];
    endgenerate
endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flChUZe3zK6nyD05SBallT2weMNnJw67xqQuyAy9nVlsHCoMZJUnztMgXV2Yzcg1+Y+8Fk4IMV9s7rYMTNtVZsvs6MmucOBbT8gOxW4yTIlOUST4LGLznxawlgLENBwKb8xuY4Khc23Goo7/2Z/x4nugCgCO52HClxVCpenn3CMt03DKKXfRp36jMOi1Z4LYLxxlP7tOhtRujaai3YYuX/7oK8gATrbsTy6QoEJl7jWGpDg7FadeiWoTjxinuLyZZZxNSZLRp0eU1iOWGy607lCtK7BtulwC8wEoeWv8CIIUjZvfefM/FlW0EYjl6OLtRl++nc5uo6+sofZlHKrk5lhWTTSMaEXxj/K3hJmV8gQZbyl5xNzwogBQtf+QvvRRMwqAaSOhUkXxi3OqCDvH1Hs9eXDqyT4uiBKVzpT2x8y5RyXlU6Q3LYnfKuNCgYnILTw3ZC7Ruja70ZpbocBunSCHEv3bK9vhuAil9vFFijXBhuU+Tquyf5CL0tc9BA9yQv6Wn/BBSlN2vez47pOoyJ6gSzCjKSMaIbWVB+LktzZAF8TRfAJuqR1jgvu0rCBoWbbL04WomvcslPSEbF9ASy6gxdhgzajS+QL/lDwrR0kRN94Mx/2rtIzk9/hSUJ9gnmwLI9oCDMljCQcZwP9a90htyCD/wjDUIU1KzNVF072qs6Zbqbd5UJQsSXr88hytj/ud09+E0zFFDCO4QINRkOEQg7PhIfm7bw8qK6S6Oskcsbx8gKXFBmpcz8alTUHhEQerpaxOnoBkgZJpn92dbi6"
`endif