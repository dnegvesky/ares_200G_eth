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
module eth_f_50g_rx_pp_rptr_gen_async (              
    input   logic               i_clk,
    input   logic   [6:0]       i_ptr,
    output  logic   [0:3][4:0]  o_ptr
);

    always_ff @(posedge i_clk) begin
        case (i_ptr[1:0])
            2'd0 : o_ptr <= {i_ptr[6:2],        i_ptr[6:2], i_ptr[6:2], i_ptr[6:2] - 1'd1};
            2'd1 : o_ptr <= {i_ptr[6:2],        i_ptr[6:2], i_ptr[6:2], i_ptr[6:2]};
            2'd2 : o_ptr <= {i_ptr[6:2],        i_ptr[6:2], i_ptr[6:2], i_ptr[6:2]};
            2'd3 : o_ptr <= {i_ptr[6:2] + 1'd1, i_ptr[6:2], i_ptr[6:2], i_ptr[6:2]};
        endcase
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flSU8O2fM5gLGPQOUOpmk92vr2pKtSQti1871+ymjz9lYLB5utRS+LEMJLzrnmMbOqm2v7GfzMA7VEbpndXP/Cw+vNd7LHseyN/k6MOJUrb5y3Sidmb7ClGvnt+rIbWGtjLnP2DUphm/brYztbF7CKlVbCmvFR4iZTs8sumMbgySuuBUV9dfWoQoNObPQScpJSYC2X+7twxpxh+TJv76fQZW/rlYK+kc9KWwm9345YMggj91FHkbDPtxYxIu0IOPLBwCfP0gO5W1nT3gAoiMB36/7gU5kCGsCQYPBrTTkhHicqQGZch8BLWIexOtz8p9TLFauCVOBk+xMVfsE+1jCy8dIxLBIw8TEMdJeoLErOivemoKMP5CoMXsDWHPu7ojmhV8/Rv7QQHoABMiMrI3ooIfAQErZJD24Fz7gORKU8RZfYoPhXWvUnXijbWxNHWaHCyVXl6HE0uV1QsceCCCFNr6/b8wvNcpwt3H9XDL+KJHCk60hPSl7s/cPq6cO/MMhcGcGrMkHG4tKmB+3xS+K4TxrhvI62051vJX2H20ExsE6i2U9gFC03ts3x1XbtwAfim0fzdJrLo5dxiKgM10BQOVVCS5QKvmjegfxymwI+pmUKK8vCMbq0jByd4swZGnh/1V55nYtDf7SjPNKpxNtLvBWcg2mAJc/wa7ru652FGl3BQF5NrEt2J23pvgtxUA8AellSNdXrZ3506XXZf327w7XVpD+G41rYRbo9l8xjJHpsrRCAgrsVpNUOZB0f9C3DbAUtFrYtGp8jA/ImDP+GV"
`endif