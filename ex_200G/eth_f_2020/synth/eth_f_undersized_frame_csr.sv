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


module eth_f_undersized_frame_csr #(
    parameter PREAMBLE_PASSTHROUGH  = 0,
    parameter CRC_PASSTHROUGH       = 0,
    parameter MIN_FRAME_SIZE        = 16'd64
) (
    input   logic           clk,
    input   logic           reset,

    input   logic   [31:0]  avmm_addr,
    input   logic   [31:0]  avmm_data,
    input   logic           avmm_write,

    output  logic   [15:0]  min_mac_octets
);

    logic           crc_pass_en;
    logic           pream_pass_en;

    logic   [15:0]  crc_offset;
    logic   [15:0]  pream_offset;

    assign crc_offset   = crc_pass_en   ? 16'd0 : -16'd4;
    assign pream_offset = pream_pass_en ? 16'd8 :  16'd0;

    always_ff @(posedge clk) begin
        min_mac_octets   <= 16'(MIN_FRAME_SIZE[15:0] + crc_offset + pream_offset);
    end

    always_ff @(posedge clk) begin
        if (reset) begin
            crc_pass_en     <= CRC_PASSTHROUGH;
            pream_pass_en   <= PREAMBLE_PASSTHROUGH;
        end else begin
            crc_pass_en     <= crc_pass_en;
            pream_pass_en   <= pream_pass_en;
            if (avmm_write) begin
                case (avmm_addr) inside
                    32'h507 : crc_pass_en   <= avmm_data[0];
                    32'h50B : pream_pass_en <= avmm_data[0];
                endcase
            end
        end
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flfWGFWxrh8iP+6EGQxK67t4KuHGP8S1/QbDtD3q8ceR4otlcnxyCaBItVDIHbNj3hDcYWsfGCbL5K0CVP/m9aW5UUWKAwlt3x6FmyhFmfdfd9uERu/o12QoY/EZRHuKyTC7eKDGxrHY/5kY93Ty2XYGobCnYwWJ1W1Ph7HfzMSh33sWGtP7ynKU6FZkloKZ1sOP9a66UkHOBhaYXXY67rZHNloYqlqbS2Eg4DV042cWyrYfwJ0+DOzBoQwtLeqHSKC83TCOIOAY1WLLWFLJshzPRyRRfAgVW/WVRLm+8MIZ6gVQpUiovA4rJHnPznn0tWgL5aVb+ku5O/fLw30x/E3RJiHkhmPjJTZIu8YSQYAiHIx9yrUmCzkr9ilf5OSxs58JzMWS292MPKK2Vfw3CVhat2E0LibtHwyHhf3w74ZzLmGwzUDmJo3NbQUdOZvW/OIisacwyO2vDK5vADS1YXYsGPwQcC4Z8pNar+hdlv+14r3Z3etPEakE0OZlFKm1p/1RhTvEuDIrabezN+P2otOn35DIsrbnBGzixzlOy/NVokgUuQqoZiU0MPrlxSzHqZe/VoHmcnBB/ML5LoDszKE8qtFsvCqh1i08m3gSoBLpWFBXjHan5ZVLLTjsf8ZAwwr5HE1zr2ATGKTt+3v4JY/FFwO76ppkFprKGFCIJ/U53ukk4UJLp1kgtrBrcnhS8DchAyF25LWj81ftLD9YszSqv5b5Jb4X9tUxma5p8bMFgVvEL4TyzwQXb/+GyyD9MVO1wQJ5PiVbnZU3MiPahSR"
`endif