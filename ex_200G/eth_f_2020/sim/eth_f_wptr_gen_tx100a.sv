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
module eth_f_wptr_gen_tx100a #(
	parameter INBLOCKS         = 8, 
	parameter OUTBLOCKS        = 4,
	parameter MEMBLOCKS        = 8,
    parameter MEMDEPTH         = 'd32,
	parameter EHIP_RATE        = "100G",
    parameter PHASE_VAR           = (EHIP_RATE == "100G") ? 8'd7 : 8'd3
	)
	(
    input   logic                                            i_reset,
    input   logic                                            i_clk,
    input   logic   [OUTBLOCKS-1:0]                          i_num_write,
    output  logic   [0:MEMBLOCKS-1][$clog2(MEMDEPTH)-1:0]    o_write_pointers,
    output  logic   [$clog2(MEMBLOCKS)-1:0]                  offset
);

    logic   [0:MEMBLOCKS-1][$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0]  phase;
    genvar i;
    generate
        for (i = 0; i < MEMBLOCKS; i++) begin: phase_loop
		if (EHIP_RATE == "100G") begin
            always_ff @(posedge i_clk) begin
                if (i_reset) begin
                    phase[i]    <= PHASE_VAR - i[$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0];
                end else begin
                    phase[i]    <= 8'(phase[i] + {4'd0,i_num_write});
                end
            end
            assign o_write_pointers[i] = phase[i][$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:$clog2(MEMBLOCKS)];
		end 
		else begin
		always_ff @(posedge i_clk) begin
                if (i_reset) begin
                    phase[i]    <= PHASE_VAR - i[$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:0];
                end else begin
                    phase[i]    <= 6'(phase[i] + {4'd0,i_num_write});
                end
            end
            assign o_write_pointers[i] = phase[i][$clog2(MEMDEPTH)+$clog2(MEMBLOCKS)-1:$clog2(MEMBLOCKS)];
		end
        end
    endgenerate

    assign offset           = phase[MEMBLOCKS-1][$clog2(MEMBLOCKS)-1:0];
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flZyWSkIELdCIeDsv+UREk3LJszraRrxTVxwO0MXFbp4JEs/NEnn31bLfGphhx5d4kKLgY6jzAUE3NCmSalwkKpRhgb4Ctndd6ULK5Epe4p9+982lA3Mgogcv3fO2QhOT0J0mn8MTZkItJmHYNfXboaiW/EvlBTBHlx8E4ZUI0rzuYHkn7W3YzyrsP+v+Q2xk7ckZ3KW1ufOU7vzcM0o7zak4rV8cI+wXbFT81Cktg+v4usmEW/gpP57rU54ldS1zkYMkbseAFYXqFAb/P9kqRMRwOaJ4N7BcEzlqVlrflXl6aUj3EWzedpT5d5ydOCFDcoXkcFf6Xq4R4sTeLjRSX0gUfzm+KDGpsqYygkF2h3CqlkbH5JelZav9pdIhpo+bWI87IvTBfep904LLBpTbn0fmeSm3bNtpxASEnlRgYnE3mGuhx0Po8HoG+3VIW1/XPgGZKoYT2kgN3wfNVESWAYNujWFU200hXTOZvNXYmzGyzJr6Bs+ChDgxJUq6KG1/DiqpqFRQQ/rxyvvTvK0VdBeT7y7fw2KOLmnTD6OHMyfTgtIGmrLisWU4ZTNSeTbeqxziNaVJAn3kmh+UFfqoHfyH31mknD/pw26tbZCEHLKuPGcJjiXEY8Y1YKGRuLHWN9L9b9MEWCvQTSgK/Woqvlcs4e7UdI8DdOSymQL3Oq8GgeJv9z9/eeEn9Zr7w9jwEa0922qnGHwVVgNwpi9S+wIRiSQzEm7PNgSrHy9dB0Z99kTM3xMeG1CcIdLfjEgRd2FBT3+ozNaaYLOn0JsP+J"
`endif