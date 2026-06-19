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
module eth_f_data_rotate_8to8_tx100a #(
    parameter WIDTH = 8
) (
    input   logic                       i_clk,
    input   logic        [2:0]          i_rotate,
    input   wire    [0:7][WIDTH-1:0]    i_data,
    output  logic   [0:7][WIDTH-1:0]    o_data
);

    logic   [0:7][WIDTH-1:0]    o_data_reg;

    always_ff @(posedge i_clk) begin
        case (i_rotate)
            3'd0 : o_data_reg   <= i_data;
            3'd1 : o_data_reg   <= {i_data[7], i_data[0:6]};
            3'd2 : o_data_reg   <= {i_data[6:7], i_data[0:5]};
            3'd3 : o_data_reg   <= {i_data[5:7], i_data[0:4]};
            3'd4 : o_data_reg   <= {i_data[4:7], i_data[0:3]};
            3'd5 : o_data_reg   <= {i_data[3:7], i_data[0:2]};
            3'd6 : o_data_reg   <= {i_data[2:7], i_data[0:1]};
            3'd7 : o_data_reg   <= {i_data[1:7], i_data[0]};
        endcase
        o_data <= o_data_reg;
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fk8OmfWXpzG+N3BC7tW3YBipY+z1DNm3aVeOUYlOTbVUVjQqhGS0TId6jFYCr3dRR2LV8mYjdebz8EaTwFDVMLeHxjkD2s7cPBC74q1exoNKYeLmKa450B03093NuiOPul4DYPGkM2ZHonqUPk/PKh+fesIUOm/AiZgIKUqt4yCCohGlShUUEFHfBPUvpkWXAN9sr9oHIfgfQnyT0mQyw8UH7JyDXSGt1q7MmQz+AGZj8iFPbqU9Nhx6MpYJHShJgTHu1BlMujkRq40EFcuRM9M5q61gh4QP5qY4gU1mFww5scvNQ2won3gkQ49XbsCSZewMQkgFK/5Lv+xDjOPDnGwdWCeh8jOb/PITa7lb4O6iAjUC4MDTRpS91C2sJlzeGiLqNWOGiu2XtoKARIQOtGlT+ATn4v2m3hhfM9C/7lDJVBU/Dch3J2ZPQy6JDtUg+J8OklAQwKXine7VItcEqF6LTQYeFnDnVU+Wx4CW/BTds2HCPk2ffmbpvNy2nW/kUZt9EJNiAyjakLA5ZMYOnxMKBW/VHnHsy2w89CFtlaiizytFWeubR29sVLVyi+N46i94P/ijAYfSuo8vmPDZQihHNM2AydcxKERdwawZNKt/IOSSQnXzpGYJPq1VpqVQtQIDVoBCFxOnENQpXqGG8kK8eVdZZu4/cbMIiRIttYhhWq1ojDgqp6EJnFIgOsMK5kHiLzExoFZ77aHZ2G1u6E+ppRvPbHDsADRddk/Lox5ojdK5mykcJ1CcOVHmvoNuyG+0R2rrPNOytUz4TxWWerC"
`endif