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

module eth_f_accumulator_16b_1c (
    input   logic           clear,
    input   logic           clk,
    input   logic   [15:0]  din,
    input   logic           cin,
    output  logic   [15:0]  dout,
    output  logic           cout
);

    always_ff @(posedge clk) begin
        if (clear) begin
            {cout, dout} <= 17'(din + cin);
        end else begin
            {cout, dout} <= 17'(dout + din + cin);
        end
    end
endmodule

module eth_f_accumulator_32b_2c (
    input   logic           clear,
    input   logic           clk,
    input   logic   [31:0]  din,
    input   logic           cin,
    output  logic   [31:0]  dout,
    output  logic           cout
);

    logic           clear_reg;
    logic   [15:0]  din_reg;
    logic           cin_int;
    logic   [31:0]  dout_int;
    logic   [15:0]  dout_reg;

    always_ff @(posedge clk) begin
        clear_reg   <= clear;
        din_reg     <= din[31:16];
        dout_reg    <= dout_int[15:0];
    end

    eth_f_accumulator_16b_1c acc0 (
        .clear  (clear),
        .clk    (clk),
        .din    (din[15:0]),
        .cin    (cin),
        .dout   (dout_int[15:0]),
        .cout   (cin_int)
    );

    eth_f_accumulator_16b_1c acc1 (
        .clear  (clear_reg),
        .clk    (clk),
        .din    (din_reg),
        .cin    (cin_int),
        .dout   (dout_int[31:16]),
        .cout   (cout)
    );

    assign dout = {dout_int[31:16], dout_reg};
endmodule

module eth_f_accumulator_64b_4c (
    input   logic           clear,
    input   logic           clk,
    input   logic   [63:0]  din,
    input   logic           cin,
    output  logic   [63:0]  dout,
    output  logic           cout
);

    logic   [0:1]           clear_reg;
    logic   [0:1]   [31:0]  din_reg;
    logic                   cin_int;

    logic   [63:0]          dout_int;
    logic   [0:1]   [31:0]  dout_reg;

    always_ff @(posedge clk) begin
        clear_reg[0]    <= clear;
        din_reg[0]      <= din[63:32];

        clear_reg[1]    <= clear_reg[0];
        din_reg[1]      <= din_reg[0];
    end

    eth_f_accumulator_32b_2c acc0 (
        .clear  (clear),
        .clk    (clk),
        .din    (din[31:0]),
        .cin    (cin),
        .dout   (dout_int[31:0]),
        .cout   (cin_int)
    );

    eth_f_accumulator_32b_2c acc1 (
        .clear  (clear_reg[1]),
        .clk    (clk),
        .din    (din_reg[1]),
        .cin    (cin_int),
        .dout   (dout_int[63:32]),
        .cout   (cout)
    );

    always_ff @(posedge clk) begin
        dout_reg[0]     <= dout_int[31:0];
        dout_reg[1]     <= dout_reg[0];
    end

    assign dout = {dout_int[63:32], dout_reg[1]};
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fnqSHE5ZNmCsJKAj3YiEa3aItiPs76kzjx2v/41z7xbnRcPa+YpTFHXj7QttHxZO+EaYf8+9jRU69snVsVuwSpcBvNbW6kBR9JH5clfzxAFjF1gfdn/z7ov2kERYohxpYxUT49iLUeXd3j67vy+9DwZWxuxr59w7lnqTf2S1OLCSrm2+prhi84OGyHOPJm8gGOpAA8wHBIYkYVUu3KLalX1UWuMT+D/dkN+rF1PqHkRgCkml47kfzDBTe0zvlpZsTbtm+ZCIXGkZOySwxNhX+X5yznsZI9UAIpc9O+x3x8weTT9XfP77SgbHJIg9Jdm8ONNVapPrs0y9lxLoUIyNsQKdF9vP2hIN9HgLE+WKUcdAN65Pqe09wNF5fT0luozJst4xrmla1Fk/CyKQyuBG9oNLiw/glY9D4vSaGKTFMaPk2n2nRTCwtuTqLvopOka2rh/SShqFg782yjTG4+U6sxblxHaV32BBkq36tDBi1uJG+Rougj3fEhs6QJLHwsJj7FgdU24rjeSl0Bho9izSoDgW8GwEbfmCFTCNrU5d79j4zbbD9B6MG5YySIQm4mPu9E9S2tVfzbpmGzxOnADjLbOxo77WCCNnfWrTOKAIpr+MvTMQTDZsjzi5X2KRkE+eH7cjY+Mw3WHImQF5ynzjvxjYfkzYvtNne6iAcq+ujUsl09N5Sdj4E1h93343vIco+yU2k9zy06isJIL/1BV0cQ6DwmHBOfCdvdMmQ8X/W2OuVwDwGAW8C+H5o0Yo5UugBqbGCWrpEm0Esq78RRMIMIr"
`endif