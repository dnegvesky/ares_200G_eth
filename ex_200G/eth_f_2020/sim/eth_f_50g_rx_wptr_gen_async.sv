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
module eth_f_50g_rx_wptr_gen_async (
    input   logic           i_reset,
    input   logic           i_clk,
    input   logic           i_valid,
    output  logic   [4:0]   write_pointer
);

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            write_pointer   <= 5'd0;
        end else begin
            if (i_valid) begin
                write_pointer   <= write_pointer + 5'd1;
            end else begin
                write_pointer   <= write_pointer;
            end
        end
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fkZWWJWNSCx/6N/4kQNa05gg669KfyqJ/ufQfYKL51Gok6JNCL9OLlhdEQ+xrLTqWMYOTvL9xd40XqySHZX/avajJRu39yF8USxLRAHilw1kOVxw9jCYWW8MvqHXiSQ+/YaQiorlYSjz1Ojz9pHynvDicDFh8Ys4WcHWBSnWpmK89ZVgWg12ab1l8/nRr6GhsnWNh8iqDSVPadf9kQULoq9FJ49apPecD6RaHMFT7KN7TMU8SIZhxABtczg9r5D+Ah5aPXgVqmBR/NAuSxwpMGSkgxcqNHCwtygMl2KJzq4LJNCw31ckU/eFUID88/NpCE1Psul9Y8qKPeEKoqjfj+oTgPsjoQnWzxq3HYHXd1BD+LCrAj/AdWavhwHouIqcDLkNUvXY3DjDEfqM4wFjlVYNOzD2GLqSXX+Ez948xc3456bbAdCxzCqKiX6C6Qgr02RaEYbzwNo3C8ap4UNwNjbmeLUgCOdyKZuNW7BCsm/hcLLDJDBh3sWmHg0nhLQPmnwwDcNjKTSBb0YTH/cxh4m5khcI+V5bzx+Y+w2voC2T6zkNC13tWcdKGuFv0NAyjn/c3PoRZGwceh1PXF1cFZdix+zTC3YCWRYF5JymczPXoj95GqALRx3NWKb5CPg8mKzV4JkbEVUlZLX2fT715T9bfuUXSMGWyri/9VcLXJv/zgu8+JRYzc/K6/dHf/m/yaJmJryNCJLYR/DFgvZmiyzOxaNmG//J8Pbn2giE5gdb0qYe7Dqh0dGhp3NZNY9NUFk2aYH42kXhrQXsSPZtp94"
`endif