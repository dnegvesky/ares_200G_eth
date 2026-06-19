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


module eth_f_pointer_synchronizer #(
    parameter WIDTH = 16
) (
    input   logic               clk_in,
    input   logic   [WIDTH-1:0] ptr_in,
    input   logic               clk_out,
    output  logic   [WIDTH-1:0] ptr_out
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

    always_ff @(posedge clk_in) begin
        ptr_gray_reg    <= ptr_gray;
    end

    always_ff @(posedge clk_out) begin
        ptr_gray_s1   <= ptr_gray_reg;
        ptr_gray_s2   <= ptr_gray_s1;
        ptr_gray_sync <= ptr_gray_s2;
    end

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
    input  logic    [WIDTH-1:0] gray_value,
    output logic    [WIDTH-1:0] bin_value
);

    genvar i;
    generate
        for (i = 0; i < WIDTH; i++) begin : bit_loop
            assign bin_value[i] = ^gray_value[(WIDTH-1):i];
        end
    endgenerate
endmodule

module eth_f_bin_to_gray #(
    parameter WIDTH = 8
) (
    input  logic [WIDTH-1:0] bin_value,
    output logic [WIDTH-1:0] gray_value
);

    genvar i;
    generate
        for (i = 0; i < (WIDTH-1); i++) begin : bit_loop
            assign gray_value[i] = bin_value[i] ^ bin_value[i+1];
        end
        assign gray_value[WIDTH-1] = bin_value[WIDTH-1];
    endgenerate
endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAql76/GMX6sADBjRUg2PTYqofRMgvYxuwOxKZT3w+f8VDx8t3KeeSKToRjI2VkkRgR826cZavp+1OcCgvRwxxol/Z9fYU429RlH2GOjkF/WNemhbfFVH1IUqnfvnNsiTfabGQyJKQIrt+diwo4vMhlIXz/muGNdtYCEQhoIajINr1SATMejJdAt1jsILJb3nHm3vfd9K8yhCrK9IF+F2Y6pveSmeY3pubOytS5yQSgZ6Oj2Mw5PNITpjnw+h2NdF8CWdpSZ8imjz0xuLuHVJu/Cx9JL3GVIKwkqzG1k5LNPcCu5AWj+TrI1zYF5OaFt3Luza0ilgsJ4NuRk0IqY1YwQDwKVL/kmYNqT2jTRuMJNtzGSNkahDOJCYfLbW3+Q6Vh9jA2XioOSS9ttEHhGskAhe820YnhHG7bLbUsqk2u731AEkpDBEkWPie6LaCEQkyqRG/fWRP/3sbJaWLUbIHc6Lf/6mrL9vaWxbU+0LNfeph05smdh/D4AflT0qS0uldL0Udl5/RjuBRWeunA1wqtpcsKE2GkZlMK3AW+5faPcIdXm0HY6N/bXXsvszsiozm4sbJ+5AE1ck1BwEps7QeMY8F5TjsddxuD45hOoFfyNpjTBRo3lmO6lcuHIThbLDlCOHPwmNig0driTrcoqdQ7Z4q9SQgob/f5UzEcfcJps3ZDWBNwiUGMM24L7Ue/3uxYIqBXiucAcJNxdni6ak0EXvLvTZaSu0jM2wsRNKotf2GvraM8ff1kUVcfZcG2aoXWjsp2VXx6Xb/PGR2tf+FIg"
`endif