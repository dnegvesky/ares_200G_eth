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


module eth_f_hw_pointer_synchronizer #(
    parameter WIDTH = 8
) (
    input              input_clk,
    input  [WIDTH-1:0] input_ptr,

    input              output_clk,
    output [WIDTH-1:0] output_ptr
);
    wire [WIDTH-1:0] input_ptr_gray;
    eth_f_hw_bin_to_gray_reg #(
        .WIDTH      (WIDTH)
    ) b2g_input_ptr (
        .clk        (input_clk),
        .bin_value  (input_ptr),
        .gray_value (input_ptr_gray)
    );

    wire [WIDTH-1:0] input_ptr_gray_sync;
    eth_f_hw_delay_reg #(
        .CYCLES (3),
        .WIDTH  (WIDTH)
    ) ptr_sync (
        .clk    (output_clk),
        .din    (input_ptr_gray),
        .dout   (input_ptr_gray_sync)
    );

    eth_f_hw_gray_to_bin_reg #(
        .WIDTH  (WIDTH)
    ) g2b_output_ptr (
        .clk        (output_clk),
        .gray_value (input_ptr_gray_sync),
        .bin_value  (output_ptr)
    );
endmodule

module eth_f_hw_bin_to_gray_reg #(
    parameter WIDTH = 8
) (
    input                   clk,
    input      [WIDTH-1:0]  bin_value,
    output reg [WIDTH-1:0]  gray_value
);
    genvar i;
    generate
        for (i = 0; i < (WIDTH-1); i=i+1) begin : bit_loop
            always @(posedge clk) gray_value[i] <= bin_value[i] ^ bin_value[i+1];
        end
        always @(posedge clk) gray_value[WIDTH-1] <= bin_value[WIDTH-1];
    endgenerate
endmodule

module eth_f_hw_gray_to_bin_reg #(
    parameter WIDTH = 8
) (
    input                   clk,
    input      [WIDTH-1:0]  gray_value,
    output reg [WIDTH-1:0]  bin_value
);
    genvar i;
    generate
        for (i = 0; i < WIDTH; i=i+1) begin : bit_loop
            always @(posedge clk) bin_value[i] <= ^gray_value[(WIDTH-1):i];
        end
    endgenerate
endmodule

module eth_f_hw_delay_reg #(
    parameter CYCLES = 3,
    parameter WIDTH = 1
) (
    input              clk,
    input  [WIDTH-1:0] din,
    output [WIDTH-1:0] dout
);

    genvar i;
    generate
        for (i = 0; i < WIDTH; i=i+1) begin : bit_loop
            eth_f_hw_delay_reg_1b #(
                .DEPTH  (CYCLES)
            ) sync (
                .clk    (clk),
                .din    (din[i]),
                .dout   (dout[i])
            );
        end
    endgenerate
endmodule

module eth_f_hw_delay_reg_1b #(
    parameter DEPTH = 3
) (
    input  clk,
    input  din,
    output dout
);

    reg [DEPTH-1:0] mem;
    always @(posedge clk) begin
        mem <= {mem[DEPTH-2:0], din};
    end

    assign dout = mem[DEPTH-1];
endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMApUS+igVfYxzfokfY4VqLuO8Amh1c74skzmFSD/mP64CdQ+qQQFMAS0AFa1OFprUw0yCrtXiUvWBfa9P1lwWWhcPb8RdYa282OgEP3xrpt4jFUbxq67Sh3JfMM3TBeuqGxAsfnOPKlDqpVeGM+hAskMKlCLV33HDWzgQEvvus9ka9AeW15sRDttdOQS3NNJMvFvEL5B4LIACn2xEtQGb2aIHHhdTpybZNpV9sq28kv+9lGEimQ1BtU6duMJXWzJEb7i15+iGYd5L1BMwQaK145KbixDkhqdx6/PxjxtJE9Ib5TNuLK1Hsf50WhYj+8Yvmhe7j1b1pNzi1mUgQxX+jI83LaPvN9I7TIfisolK/TJsqQhTR/GXEe0x842qNz3ecOUOf8gr51m183y4sJ+Fjy1n5tTGtiq8+6ikDisneqJHwmayx1KQanvbHmLxcy98cZdZ/eYzNC+vypkiy778rCsuXPw905waygF7zwayesKpCodAqT8Mwo0kyGONYqomcbWyc3Ti5uUZ/lnDCsT7Sm/o4sHabziBI6nRVgnbzUHvmaoKJfXlTv4JPiPgoM6I5K69hit26GFwdnbZLuC9L+IML4cQLGOwDzaeGuTnQiId9oSCKfJ9Wlal30V24AnlGdnGwp48jt92YeYbi47EUdTqGEgjP49dTEj2s0yV3YO8HdS67kJbpL/0wxKHUgw41PO01cVIiqRZw1NPhwOvF0QMqoyS4juYSgrhwpWTBg6290z65t6p8C+1j+i5chAzz9CAeMPqHsev89cJZJ0iCeb"
`endif