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
module eth_f_50g_rx_pp_wptr_gen (                    //need to merge
    input   logic               i_clk,
    input   logic               i_reset,
    input   logic               i_valid,
    output  logic   [0:1][4:0]  o_write_pointers,
    output  logic        [6:0]  o_block_pointer
);

    logic   [0:1][5:0]  write_pointer_phase;

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            write_pointer_phase <= {6'd1, 6'd0};
            o_block_pointer     <= 7'd0;
        end else begin
            if (i_valid) begin
                write_pointer_phase[0]  <= write_pointer_phase[0] + 6'd1;
                write_pointer_phase[1]  <= write_pointer_phase[1] + 6'd1;
                o_block_pointer         <= o_block_pointer + 7'd2;
            end else begin
                write_pointer_phase[0]  <= write_pointer_phase[0];
                write_pointer_phase[1]  <= write_pointer_phase[1];
                o_block_pointer         <= o_block_pointer;
            end
        end
    end

    assign o_write_pointers[0]  = write_pointer_phase[0][5:1];
    assign o_write_pointers[1]  = write_pointer_phase[1][5:1];
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fkpJ5TFxV/Bj/TvwuYn4yIX7OE+EcPtEQQk5Ljr/Z94CmCmXIHgcHgCfRsmr7+IvohDUXhWgWZB7gJh+yFxV5CU8H5GknJ7MHJyAVFf64vePjxl4Q1dtgmHicD4hDWYSVWC9u2RfZrcL/w7TKGgF92nH2Jdnz/ZiyORL4KnJW8dJ8BTSiu3d+ked6VyHzvVclf+YVrEno61p9aP78p2O6owA349n5LM0Uj+360pODDeTFcU/OjfgmjSejmcBJwdfohPazUn6/MdfLYsKZyFri1+76v3McOexfpwBMLuEeaX0xX4XarmsxuvjTL+3IbIo5P0B2k3gJwKvQj5Lprwa83yye3TFAmYT2ev4Jk0Rr5gyEe/j7aIFIzv+TAbFBVCCbChPjS16F74piL9wvkKYdlSa7qWCm0UcDIpk2PHsrbpAuO3nKv3ysWGbWR3sz5KRXtZGSJ+wAJS+yjRMj2QEirrPJw3/m8UF6DEuiY53YS9Edirg3MKtoa0Aipnz8M5oowrmdsKC8u8nlIFozl8bOqaDxwKCfwglXtMwfCS8R5rep0blyCmYCaYB1yjPOUyC1oiqsxGc+KHYaW+DtlAUyl+hp8/7pLieSt7NNAC4JpzkYZoq/tsfcZcSeHxggo++K1JES+SwrPIPZeCnjGxDm1RmnE1xp6LsottFaA4Um3k9YgEI8o/WeLDL6n+CZR4bOWdZij5qIwzUBDntdvFOS2wDu8ZirCLy1iw+NxQLFvCk9P9z6RCMJz1SIMA5G5TG7qjD7m2GKH1mwbhugs0GGBy"
`endif