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

module eth_f_sl_adapter_rx #(
    parameter WORD_WIDTH    = 64,
    parameter EMPTY_BITS    = 3,
    parameter PTP_WIDTH     = 1,
    parameter NUM_CHANNELS  = 1
) (
    input   [NUM_CHANNELS-1:0]                    i_clk,
    input   [NUM_CHANNELS-1:0]                    i_reset,

    // Client interface
    output  [NUM_CHANNELS-1:0][WORD_WIDTH-1:0]    o_data,
    output  [NUM_CHANNELS-1:0]                    o_valid,
    output  [NUM_CHANNELS-1:0]                    o_sop,
    output  [NUM_CHANNELS-1:0]                    o_eop,
    output  [NUM_CHANNELS-1:0][EMPTY_BITS-1:0]    o_empty,
    output  [NUM_CHANNELS-1:0][5:0]               o_error,
    output  [NUM_CHANNELS-1:0][39:0]              o_status,
    output  [NUM_CHANNELS-1:0][PTP_WIDTH-1:0]     o_ptp,

    input   [NUM_CHANNELS-1:0]                    i_valid,
    input   [NUM_CHANNELS-1:0][WORD_WIDTH-1:0]    i_data,
    input   [NUM_CHANNELS-1:0]                    i_inframe,
    input   [NUM_CHANNELS-1:0][EMPTY_BITS-1:0]    i_empty,
    input   [NUM_CHANNELS-1:0][1:0]               i_error,
    input   [NUM_CHANNELS-1:0]                    i_fcs_error,
    input   [NUM_CHANNELS-1:0][2:0]               i_status,
    input   [NUM_CHANNELS-1:0][PTP_WIDTH-1:0]     i_ptp
);

    genvar i;
    generate
      for (i=0; i<NUM_CHANNELS; i++) begin: gen_fav
        // Convert to soft IP interface (EOP, SOP, valid)
        eth_f_sl_if_to_avalon #(
          .WORD_WIDTH (WORD_WIDTH),
          .EMPTY_BITS (EMPTY_BITS),
          .PTP_WIDTH  (PTP_WIDTH)
        ) i_ehip_if_to_avalon (
          .i_clk        (i_clk),
          .i_reset      (i_reset),
          .i_data       (i_data[i]),
          .i_empty      (i_empty[i]),
          .i_error      (i_error[i]),
          .i_fcs_error  (i_fcs_error[i]),
          .i_status     (i_status[i]),
          .i_valid      (i_valid[i]),
          .i_inframe    (i_inframe[i]),
          .i_ptp        (i_ptp[i]),

          .o_data       (o_data[i]),
          .o_valid      (o_valid[i]),
          .o_sop        (o_sop[i]),
          .o_eop        (o_eop[i]),
          .o_empty      (o_empty[i]),
          .o_status     (o_status[i]),
          .o_error      (o_error[i]),
          .o_ptp        (o_ptp[i])
        );
      end: gen_fav
    endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flsMFxGxl4kHGy/SQ5zutXFxxcDmfkBA9T/5leKrIKacqOupY1koyvXpy1QCOuxiRu4K3lT/kjyY4SEswKWVtPsltU3o9kLLXtty5aibMW0YbmdGQapcoqYpsH4MReCK3h25Jpq0wySKeh7mn7+fL1KPq0jLwIF6bEknJtzeaXvQUsg7D3dKwgbvJ2tvyIiUYC+bTW9xq8WQzN2o6g3Hc6EKOkiNOfqjKD2xFUDtpH6eZZ7L6D47g7r8gktElFiPY1EJ61+TMPrOD27gnvtCy1XchXh821wthIeSGEb5s9+uLrNBWuUGTFmq9zVaJkT5Dhv4w7LIcd8htjIhYcAYFnTJA4Tm0l2C0fjn1kb/7dKZm8XUylUTBB9e2S8WbRAZWS1Ew16nfnXmSGRxwtjZxIsUDNRj5yRIRuXiECzE7XxXseTrXKsKGpZngPNvcw/2p2VQJXh26+JWzXa5ZSHxLQDbFuHr5KJ1KbpHtSiF5Bcyv8V+rryccyPt8TRtZSyHaKjQjYo5+A12xV138ClpC28QSrdnpX3nNm/Rhx8yp6Q6GeHkzsACkS6BIakFce4VYLTzHWqDuItO1BgKZjI0+DRCSB2Z5GvHQ3pV+8khAjsjnuRhhZrtsxcpQG1pNhW4zF3pveUSAvv78t2fBxh7mCWSfjF2FV3vfy3xnW6h0PL4nWOPRpjLgiJRFlPRZ5UYvyEsA6DZ4c6fTxGs77G1uQPNFMiJkcc0VfXNLFBGVnDvY3CfCZOFpz41jqRkN7yIOk0sgmCMhcJpvuOieK+IMZ2"
`endif