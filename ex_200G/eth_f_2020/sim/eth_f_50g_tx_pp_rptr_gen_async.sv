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
module eth_f_50g_tx_pp_rptr_gen_async (
    input   logic               i_clk,
    input   logic               i_reset,
    input   logic               i_read,
    output  logic               o_rotate,
    output  logic   [0:1][3:0]  o_read_pointers
);

    genvar i;

    logic   [0:1][4:0]  read_phase;

    generate
        for (i = 0; i < 2; i++) begin : mem2_loop
            always_ff @(posedge i_clk) begin
                if (i_reset) begin
                    read_phase[i]  <= 5'd1 - i[4:0];
                end else begin
                    read_phase[i]  <= i_read ? read_phase[i] + 5'd1 : read_phase[i];
                end
            end

            assign o_read_pointers[i] = read_phase[i][4:1];
        end
    endgenerate

    assign o_rotate = read_phase[1][0];
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flwb4Qnz4VfsIuQc7Ak3vKhHbCDTqTN8koYxTjbu8EEznjKnu1MCuzw356Vr7ur+QqbPfgCqk7nGbzTpz8sSuEwB1c3tAV1RoskfcU+z8sOmS6EBdsdhiz183kiD8+FvPypL3/ig8Rx7nozD6Nyw29iL1ktNNE6oL3Sqkz+BIcd20FumuBs/vNvMcxQpRwV7wk87UfK5V45+QXNxK0yhqahmE6o4BtVQTx49EWqP4C0SyDkaKq1XC/VpNg2H+GkK0oyz3z/RuA1DrB6urjWzXN8/rCwXx7+z2d0T5kIcNae+WgGscCTckrNYJkPYeogEw2RX2Cb6+abFI9noK3Ea8zaEXWmxfU4h2vHvoulY4Ev0vljhBAgAQ/EOPGm9sZ7T0lmJys2B+1J+8ybugj8hW4nt8uMV9M7krv/x9nINZ3VqpRQhHnAwUoqSRRUXzb/M91GZpD1g4mWjDnGXBuekk9/+9p+Hq4mf2EfXtwpcXRz9oFxAugMBiR0764S40mrR16ivaLtKGiVOgx8t9ugniCAKPwAvjx3erezbCAFupuG0duq/XJ0Y/i6SM1UnhD3XbOtQv9jCUHmopJZOnYPgJ4Wkh3MkNHX2vdCKNTGgWHWD3KNYFkwv8QYuf61zmmUeLztEEeLwqNCcHNPSfPRifprtws25F849sxZh6x7HlcPcGWqoj+yTe2JXDabJ9YvX29J1ZGP8brummzAx37Xq+UUjVesp+DoEUpqz9a8tQuOUtZCHgc7kz6AIXO5wwZMr54k1OX/qypk+azwQ8QnEro4"
`endif