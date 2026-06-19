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

module eth_f_dropped_frame_count #(
    parameter LANES         = 4,
    parameter FRAME_MARKERS = "sop"
) (
    input   logic               clk,
    input   logic               reset,
    input   logic               clear_count,
    input   logic               valid,
    input   logic   [0:LANES-1] inframe_unfiltered,
    input   logic   [0:LANES-1] inframe_filtered,
    output  logic   [63:0]      dropped_frames
);

    logic               valid_delay;
    logic               if_last_uf;
    logic               if_last_f;
    logic   [0:LANES]   if_vec_uf;
    logic   [0:LANES]   if_vec_f;
    logic   [0:LANES-1] edges_uf;
    logic   [0:LANES-1] edges_f;
    logic   [2:0]       frames_f;
    logic   [2:0]       frames_uf;
    logic   [2:0]       drops;
    logic   [2:0]       valid_drops;
    logic               clear_count_int;

    eth_f_delay_reg #(
        .CYCLES (3),
        .WIDTH  (1)
    ) valid_delay_inst (
        .clk    (clk),
        .din    (valid),
        .dout   (valid_delay)
    );

    assign if_vec_uf = {if_last_uf, inframe_unfiltered};
    assign if_vec_f  = {if_last_f,  inframe_filtered};

    always_ff @(posedge clk) begin
        clear_count_int <= clear_count || reset;
        if (FRAME_MARKERS == "sop") begin   // Use SOPs
            edges_uf       <= ~if_vec_uf[0+:LANES] & if_vec_uf[1+:LANES];
            edges_f        <= ~if_vec_f [0+:LANES] & if_vec_f [1+:LANES];
        end else begin          // Use EOPs
            edges_uf       <= ~if_vec_uf[1+:LANES] & if_vec_uf[0+:LANES];
            edges_f        <= ~if_vec_f [1+:LANES] & if_vec_f [0+:LANES];
        end
        frames_uf       <= count_ones(edges_uf);
        frames_f        <= count_ones(edges_f);
        drops           <= 3'(frames_uf - frames_f);
        valid_drops     <= valid_delay ? drops : 3'd0;
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            if_last_uf  <= 1'b0;
            if_last_f   <= 1'b0;
        end else begin
            if (valid) begin
                if_last_uf  <= inframe_unfiltered[LANES-1];
                if_last_f   <= inframe_filtered[LANES-1];
            end else begin
                if_last_uf  <= if_last_uf;
                if_last_f   <= if_last_f;
            end
        end
    end

    eth_f_accumulator_64b_4c acc0 (
        .clear  (clear_count_int),
        .clk    (clk),
        .din    ({61'd0, valid_drops}),
        .cin    (1'b0),
        .dout   (dropped_frames),
        .cout   (/* unused */)
    );

    function automatic [2:0] count_ones;
        input   logic   [3:0]   din;
        case (din)
            4'b0000 : count_ones = 3'd0;
            4'b0001 : count_ones = 3'd1;
            4'b0010 : count_ones = 3'd1;
            4'b0011 : count_ones = 3'd2;
            4'b0100 : count_ones = 3'd1;
            4'b0101 : count_ones = 3'd2;
            4'b0110 : count_ones = 3'd2;
            4'b0111 : count_ones = 3'd3;
            4'b1000 : count_ones = 3'd1;
            4'b1001 : count_ones = 3'd2;
            4'b1010 : count_ones = 3'd2;
            4'b1011 : count_ones = 3'd3;
            4'b1100 : count_ones = 3'd2;
            4'b1101 : count_ones = 3'd3;
            4'b1110 : count_ones = 3'd3;
            4'b1111 : count_ones = 3'd4;
        endcase
    endfunction
endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "G5LSFfDtTOcWDhzVgKUQI/LZDGMtm1ADfTR0f6twomJCB/Va2OAD/PjvPNCPHOaETdJN7C/xLuvVF+RCUrKQ7+lRwOP/3Casl50GvCOl9KlEsFd+dxH3jZfKVFZN+JMsvLq9gYeCtbVQ+p82lFaAeHt9Jdj8iOol6g6PPB4+Are8AVHkwSKVEORdkY5ZOqTrs4BMnBjj7xhWAUGzZBkMljl3290UFFLNlsyHvroIPHDDa5CISg/yyXHvELDrKBIQUfUVWr3GtgGpFPrUs0WchMWceeYnS+Rk4H+iFyb9uXN3RjnxesZd9ob9EU0VY7ctmWeqS8FCAPmLmA6oScqSR0G2TPDz9arZ6xnwF9C2rCKp/I30oPBpxwvrl36io6o9pmhznGxgsfNQQfpO/oGZeq+8ngRUZp2LSUZz1POtLaMfYWqg5GMv8Gs34ojkRJKu7duMiovXagAe48S1ZOhakBy5toz4517BCmYsKJBIhJRwy7mYnzSmOLdQ1w+qnz1LDlTGDosLNVZmelwsvyEo1oVGzQHZ7qC5/2r13fQxHfa0Pxxilb6hX7Rf5+uSbFwhSwbt7g+1jGrSMN9w15677atABMy3GFvRTd7NK7HrWWWfH8buCgUxid2EL+GsJ/KyDw6OEJdWfee+xEQQvO5Gg041V10K62WMotmv6lpoY1BfCWcK3TWj74xsVfVwGhkSFQjFNwp6Q8cJkY1PxVnjzkzYx4ePXDE206OJbCIsiHzWa+gcp6wEwQ45Zq2EfFQyudFAP+bdGjN5/Vy36nWOHtlQV0ti8wQqB/T9CQQYif+cBa/3B4IfDqDcrp6Jgz/tObL96dtw6vObCID6l8VBB6N7v2u0sylxqEOBrgIvM/5x2pvvzpqN+I3F5KW6SNWS7dQu2wMQLUOP3ggQyLFT7+YqetC5NNw44NDQReXjb5Nj3LDi6aDDVOLJYG2MxWJ1l8ZYSNpieSobvz/P2oYfxdwhGmTfHA976MkzQEaSeZ7S96p1yQd0UUoacGF1NOik"
`endif