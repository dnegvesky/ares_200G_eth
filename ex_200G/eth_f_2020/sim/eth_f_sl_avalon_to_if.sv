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

module eth_f_sl_avalon_to_if #(
    parameter WORD_WIDTH  = 64,
    parameter EMPTY_BITS  = 3
) (
    input                     i_reset,
    input                     i_clk,

    input   [WORD_WIDTH-1:0]  i_data,
    input                     i_valid,
    input                     i_sop,
    input                     i_eop,
    input   [EMPTY_BITS-1:0]  i_empty,
    input                     i_error,
    input                     i_skip_crc,
    input                     i_ready,

    output  [WORD_WIDTH-1:0]  o_data,
    output                    o_valid,
    output                    o_inframe,
    output  [EMPTY_BITS-1:0]  o_empty,
    output                    o_error,
    //output                    o_numvalid,
    output                    o_skip_crc,
    output                    o_ready
);


    reg [EMPTY_BITS-1:0]   empty_reg;
    reg [WORD_WIDTH-1:0]   data_reg;
    reg                    valid_reg;
    reg                    error_reg;
    reg                    skip_crc_reg;
    reg                    o_skip_crc_reg;
    reg                    ready_reg;

    reg                    o_inframe_reg;
    //reg [clogb2(WORD_WIDTH/8)-1:0]  o_numvalid_reg;

    wire inframe = (i_valid & i_sop) ? 1'b1 : ((i_valid & i_eop) ? 1'b0 : o_inframe_reg);

    always @(posedge i_clk) begin
        if (i_reset) begin
          o_inframe_reg <= 0;
        end
        else begin
          o_inframe_reg <= inframe;
        end
    end

    always @(posedge i_clk) begin
        empty_reg       <= i_empty;
        data_reg        <= i_data;
        valid_reg       <= i_valid;
        error_reg       <= i_error;
        skip_crc_reg    <= i_skip_crc;
        o_skip_crc_reg  <= i_skip_crc;
        ready_reg       <= i_ready;
    end

    assign o_inframe    = o_inframe_reg;
    assign o_data       = data_reg;
    assign o_valid      = valid_reg;
    assign o_empty      = empty_reg;
    assign o_error      = error_reg;
    assign o_skip_crc   = o_skip_crc_reg;
    assign o_ready      = ready_reg;

   function integer clogb2;
      input integer input_num;
      begin
         for (clogb2=0; input_num>0; clogb2=clogb2+1)
           input_num = input_num >> 1;
         if(clogb2 == 0)
           clogb2 = 1;
      end
   endfunction

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "G5LSFfDtTOcWDhzVgKUQI/LZDGMtm1ADfTR0f6twomJCB/Va2OAD/PjvPNCPHOaETdJN7C/xLuvVF+RCUrKQ7+lRwOP/3Casl50GvCOl9KlEsFd+dxH3jZfKVFZN+JMsvLq9gYeCtbVQ+p82lFaAeHt9Jdj8iOol6g6PPB4+Are8AVHkwSKVEORdkY5ZOqTrs4BMnBjj7xhWAUGzZBkMljl3290UFFLNlsyHvroIPHAUPxh/ykpT0/nBxA2M8t17fsKPf3jZcvmYNiQ6N2gKhxECzVMycjwaGRADmFmvCiUYggBmt4uTXnJHkHQRUuCguCFZOSEQO2XR+gHEZ4g5gsVVMWxHqWsdtTdQUnAmi0ptUjuNoKojkB6PWLLiyUCtbFZPfc/AKJ1pjutv0KG+lZKZ0fURxJsg08crMZ+JgkQEO3ZurZSOj+y2sXs9wSYhZFjZa6mF/RCxzcXDw6bMg8031bhdzIRzZ08xTHYSRkX8/Bfoxy8VG+71o6xVm+pAkP4Pm4KRTs6I9RgV3wyKMvErtdpX9HxrlrtOAX77Eqz+iiYh8xGvzVXnpFiNBzKZ1+OFWkT8vUk/E6LUJSuuSKm10rtzqFzyMqAUCK/TONTYk0bKiBCvJMGmESxZORp6WOKphFlruuSLYyBnnCdq9p1L1/jULqDreVqq+ZDPOTApVw+nLDrgeqX1zhSeObZzLvLtdarM/8WbqSqpiGSIbig+sCv+tMrPNp5TDt2kRRuHxMdfbIsu5a8CCzO/g2PIC2FEqvrLulz5utoX3hAnKf8x0GJrGJHGVm45kGKrKHcfjndB5b1D+zHM3f4RthPohsAn8t1z8yagb1ZT3u5S/NHM8ff2SvQXM4zzp5G54c9bUG/cRcKiGPTrLhVujBQTaztYGstoOSItwvpRDJ6Wnd9fVjbzQbpKXpO+KTGvtpSSgqBJ+Lxg920Pe3EgVzwbyxMl81Cg+RO8WKVydbstY9xqnb9Hsf6NjYq8jCiwaEBPUCJCmk4TnNWWK6XLCK0U"
`endif