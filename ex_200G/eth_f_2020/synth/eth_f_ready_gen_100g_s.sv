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
module eth_f_ready_gen_100g_s #(
    parameter READY_LATENCY         = 0,
	parameter EHIP_RATE             = "100G",
	parameter OUTBLOCKS 		    = 4, 
	parameter MEMBLOCKS 			=  8 ,
    parameter MEMDEPTH  			= 'd32 ,
	parameter COMP                 = (EHIP_RATE == "100G") ? 8'd8 : 8'd2,
    parameter O_READY_USED         = (EHIP_RATE == "100G") ? 8'd11 : 6'd5
) (
    input   logic                    i_reset,
    input   logic                    i_clk,
    input   logic   [OUTBLOCKS-1:0]  i_num_write,
    input   logic                    i_read,
    output  logic                    o_ready
);

    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]  num_write;
    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]  num_read;
    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]   num_add;
    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]   num_remove;

    logic   [$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]  used;
    logic           ready_delay;

generate 
	if (EHIP_RATE == "100G") begin
		assign num_read     = {5'd0, i_read, 2'd0};
	end
	else begin
	    assign num_read     = {4'd0, i_read, 1'b0};
	end	
endgenerate

    assign num_write    = {4'd0, i_num_write};
    
    assign num_add      = ready_delay ? 8'd0 : COMP;
    assign num_remove   = o_ready ? 8'd0 : COMP;
	
generate 
if (EHIP_RATE == "100G") begin
    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            used <= 8'd0;
        end else begin
            used <= 8'(used + num_write + num_add - num_read - num_remove);
        end
    end
end
else begin
always_ff @(posedge i_clk) begin
        if (i_reset) begin
            used <= 6'd0;
        end else begin
            used <= 6'(used + num_write + num_add - num_read - num_remove);
        end
    end
end
endgenerate
	
    assign o_ready = (used < O_READY_USED);

    eth_f_delay_reg #(
        .CYCLES (READY_LATENCY),
        .WIDTH  (1)
    ) dv (
        .clk    (i_clk),
        .din    (o_ready),
        .dout   (ready_delay)
    );

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flExIjLYRiSW1KAEIxGSoQqPjEafQ6xUd8GUyloCcP9k5XCnMqhPxY1Pe6h8s9X6a3tOhObX2krQAth3sNkyXphVItum6d3+VnbJMvQX5kUhlixzx3C07/TbMQnrYyO7FvHcRpxJxkJ3CMgT+fkDk7ee21PFbBKI7SB8qtvZey+sQ8NYEMWGLyng1dskIPUuYuoes/3Cjr+CCo/Ksxs5F4lGe1lDeaIdhJCrZ3s5RQX6VhfPrOcXVAP6q+AuOvdXgPZ4XKOQyddNpp2RCGXrMVUeX5ksDKBLiOjvvq1Vz+/3M3IEArnjAK0uaqY5KidV8/xIpMwetUOKrl9b0dJsj1illJ6eM2F+haVf5ygeAp3KpP47Rqpi6zmj05caX0QZcBW5sJ2XYc6RQvN+enPH/HdSPGknTDA4aLmbcpDaU9tCsL3bkDMtGU9xHoq1EU/8OC7LRv2LN9dukK1+bO4aMsm2mf3YhOg+q6HcOJ5uygcWuy5uUEWwWUF8buAelqojmbwzqV7/5F1pcaDq53thptQ/vLhP093v+4MIc94BEjn9XSbY/wMudVXgFjma16sJxOjnT0kCcGV+wpJk8Teeusftl2MLcg3QJ5jkhvX/8y/d68/fUJTnZ3vaIQvT4ZUjWnEkkB2IdMfg9ItKMcHlUkHyEdeAZH6ZbUPsQuv+DwyyLHqJDzXyg+jp0FSULC7Z9240dTIKtiox4U0TBuT7Dpq9MB6X/rliGQ29Qb7Z3WjZub0UAS56IxaDLhUp4AUaryeUsBuHqNaIFBCvx9InjNV"
`endif