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

module eth_f_pkt_gen_rom #(
        parameter INIT_FILE = "rom_init_file.hex",
        parameter data_width = 32,
        parameter addr_width = 8
    ) (
        input  logic           clk,
        input  logic           reset,
        input  logic           clken,

        input  logic [addr_width-1: 0]  address,
        input  logic                    chipselect,
        input  logic                    write,
        input  logic [data_width-1: 0]  writedata,
        output logic [data_width-1: 0]  readdata
);
 
logic  wren;
assign wren = chipselect & write;

altsyncram pkt_altsyncram
    (
        .clock0          (clk),
        .clocken0        (clken),
        .aclr0           (1'b0),
        .address_a       (address),
        .byteena_a       (1'b1),
        .wren_a          (wren),
        .rden_a          (1'b1),
        .data_a          (writedata),
        .q_a             (readdata),
        .addressstall_a  (1'b0),

        //.clock1          (1'b0),
        //.clocken1        (1'b0),
        .aclr1           (1'b0),
        .address_b       (1'b1),
        .byteena_b       (1'b1),
        .wren_b          (1'b0),
        .rden_b          (1'b1),
        .data_b          (1'b1),
        .q_b             (),
        .addressstall_b  (1'b0),

        .eccstatus       (),
        .clocken2        (1'b1)
        //.clocken3        (1'b0)
    );
 
  defparam pkt_altsyncram.init_file       = INIT_FILE,
           pkt_altsyncram.width_a         = data_width,
           pkt_altsyncram.widthad_a       = addr_width,
           pkt_altsyncram.width_byteena_a = 1,
           pkt_altsyncram.numwords_a      = 1 << addr_width,
           pkt_altsyncram.maximum_depth   = 24,
           pkt_altsyncram.lpm_type        = "altsyncram",
           pkt_altsyncram.operation_mode  = "SINGLE_PORT",
           //pkt_altsyncram.outdata_reg_a   = "UNREGISTERED",
           pkt_altsyncram.outdata_reg_a   = "CLOCK0",
           pkt_altsyncram.ram_block_type  = "M20K",
           pkt_altsyncram.read_during_write_mode_mixed_ports = "DONT_CARE",
           pkt_altsyncram.read_during_write_mode_port_a = "DONT_CARE",
           pkt_altsyncram.intended_device_family = "Agilex";

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMApsHaXDAwT5Aedhfb/S9pczYgTiewrX5/CW2FGEjYYOqFvzoB8DeaZVZa2+fwE85PH2mCJ64q44nK4vHthKj3gESxzP8NOQ9FPJvneJWyfl+/PnvJjg7ahP/sYP+IZdb306kU3nf+LZbwq3F4Jni0RQbT3HOAbLJhklvixJJvddRl/vsRSHpnVkqlIaFzDJ70Cgh0dsbsBgdStYimDffUcqRYVhGaMsZJ5DtWDwGRN/jdaE6ix1oBAj3sjyzEcTT7b5xf2p5Fib5i6omELZhgqybUtXArlT4tq+B1Tjb5JvcK8k86NoXl/5EG4gd0AjK2vFZ9L9psXu7T/mGWQ5w+JIYAHQLBl9cvvXYT790bIorkOwl1xNriWcvJ341RcC7glPGrcmvXBV4yukD/Z7Yk0DXsU+7MMbCST7avW4gHneZDxM42mt9wHOGOMXgZbvTi859XcnPDmJRB+8J5u7UGc8NhmubYap+ItjBbfjaEoPKmN15Apzmg5PEC9hfRq9DFHvK9To5DQELtRpio5l2hxqOhZhHo22Tam/AVutpGQ2wQs3FVF7MOr7T5AqPADzduMFTJxSF9h8CscLYlOxOkQYVa8r9Pv7n93XDHCH1j+1ndIjw1g36ziCdeFM/kbiNh+KcR56xfSrZ75/sXoC4e+dtfykPPcZ/jWLUmd9jC76hUOtOSlsCKeM+yhQZ+DrX4ebuIPRN5HvmJ3Rx8zHfdvERlvDxxJataiX8DJcXik0HvVjaAZkbQu1g5DSdFTtEkyKBrxQM6SnMrDfWxM2nBgQ"
`endif