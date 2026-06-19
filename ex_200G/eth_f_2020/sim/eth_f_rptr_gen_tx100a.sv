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
module eth_f_rptr_gen_tx100a (
    input   logic               i_reset,
    input   logic               i_clk,
    input   logic               i_read,
    output  logic   [0:1][4:0]  o_read_pointers,
    output  logic               o_rotation
);
    logic   [0:1][5:0]  phase;

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            phase[0]    <= 6'd1;
            phase[1]    <= 6'd0;
        end else begin
            if (i_read) begin
                phase[0]    <= phase[0] + 6'd1;
                phase[1]    <= phase[1] + 6'd1;
            end else begin
                phase[0]    <= phase[0];
                phase[1]    <= phase[1];
            end
        end
    end

    assign o_read_pointers[0] = phase[0][5:1];
    assign o_read_pointers[1] = phase[1][5:1];
    assign o_rotation         = phase[1][0];
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fnu+LSdODWjjzfawCh4d+LCRSOQV8j2g03cW21tl3td9tFOiM64A0ncjT7uJJD4AXwwkeLnp0xyYyAEItJm+dwRaNKrMMI8eaIU5UPZek6Plxrj5Q34GIaUTeRFsg/u5sPdwIFLKeW4AtCANwLY/uAZnzacKpU7LUMxc0OJvFRhPDIzksmn0Q8CI3G3Q4AVzreeIncwWVjCcbG/wpI8LpixA9Kf7L4dF0yZGdHLI/DGWiegWNbdCGi3bMe/SHmTnF31xN5fTSG4CGAg23UxzE2SNQFtOFSoOen8ynkfpjZT4exmOTRvwA4lDOB9Qk3RYEuvbbczH3HQ6HyOPXv6BlxLccyYh9R861wlDkiOzJEXHalavWtOVeImukFhR8Jx+HpWAM92ZOWe4Rf9RDE5nlVWwXxjv6/Vvhc/nZyc0nsN+IE5NPoTWnH04T4/NpXjYIU5MtbySKAHVknOOUPqdtW3ksKki0soQwqFLLCYcS3LLC601ZCvKh4mU94SlvLyHVUtPSuNNvEaZ+giU3jbQIQz+evlnwoHSEgzHWOT+kzTtzbcUvpU+NKStCIOlKLP4MfFyHQ4Jmoi2f47MU/DVkpGv6Gti/NBWjE3OwGS5twrvMN8rOEOsN6XMFF+HJ46i/5DwQ6GMXgqGUcWN+T2bkltDE/7zHnGI2q9W3by7wpNigQokU9F5HOlvrNakjaiLRvCZ5T0QOcWjUBZsSvxoLMEi/fl4KeaSZb+2fYNd7VJs+l+0r2YxxvahL2bCCQDt1FYcDhg2IOB4W7IQl2Vbo2L"
`endif