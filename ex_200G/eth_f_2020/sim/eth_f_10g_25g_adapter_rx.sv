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

module eth_f_10g_25g_adapter_rx #(
    parameter EHIP_RATE             = "25G",
    parameter ENABLE_ASYNC_ADAPTERS = 0 ,
    parameter WORD_WIDTH    = 64,
    parameter EMPTY_BITS    = 3,
    parameter PTP_WIDTH     = 1,
    parameter NUM_CHANNELS  = 1
) (
    input   [NUM_CHANNELS-1:0]                    i_clk,
    input   [NUM_CHANNELS-1:0]                    i_sl_async_clk_rx,
    input   [NUM_CHANNELS-1:0]                    i_reset,

    // Client interface
    output  [NUM_CHANNELS-1:0][WORD_WIDTH-1:0]    o_data,
    output  [NUM_CHANNELS-1:0]                    o_valid,
    output  [NUM_CHANNELS-1:0]                    o_sop,
    output  [NUM_CHANNELS-1:0]                    o_eop,
    output  [NUM_CHANNELS-1:0][EMPTY_BITS-1:0]    o_empty,
    output  [NUM_CHANNELS-1:0][5:0]               o_error,
    output  [NUM_CHANNELS-1:0][39:0]              o_status,

    input   [NUM_CHANNELS-1:0]                    i_valid,
    input   [NUM_CHANNELS-1:0][WORD_WIDTH-1:0]    i_data,
    input   [NUM_CHANNELS-1:0]                    i_inframe,
    input   [NUM_CHANNELS-1:0][EMPTY_BITS-1:0]    i_empty,
    input   [NUM_CHANNELS-1:0][1:0]               i_error,
    input   [NUM_CHANNELS-1:0]                    i_fcs_error,
    input   [NUM_CHANNELS-1:0][2:0]               i_status
);

    wire  [NUM_CHANNELS-1:0][WORD_WIDTH-1:0]    o_data_1 ;
    wire  [NUM_CHANNELS-1:0]                    o_valid_1 ;
    wire  [NUM_CHANNELS-1:0]                    o_sop_1 ;
    wire  [NUM_CHANNELS-1:0]                    o_eop_1 ;
    wire  [NUM_CHANNELS-1:0][EMPTY_BITS-1:0]    o_empty_1 ;
    wire  [NUM_CHANNELS-1:0][5:0]               o_error_1 ;
    wire  [NUM_CHANNELS-1:0][39:0]              o_status_1 ;
    
    wire  [NUM_CHANNELS-1:0]                    rdempty;
    wire [NUM_CHANNELS-1:0][7:0]                rdusedw;
    wire  [NUM_CHANNELS-1:0]                    wrfull;
    wire  [NUM_CHANNELS-1:0]                    wrempty;
    wire  [NUM_CHANNELS-1:0]                    rdfull;
    wire [NUM_CHANNELS-1:0][7:0]                wrusedw;

    wire [NUM_CHANNELS-1:0][WORD_WIDTH+1+1+EMPTY_BITS+40+6-1:0] ff_din;
    wire [NUM_CHANNELS-1:0][WORD_WIDTH+1+1+EMPTY_BITS+40+6-1:0] ff_dout;
    wire [NUM_CHANNELS-1:0][WORD_WIDTH+1+1+EMPTY_BITS+40+6-1:0] ff_dout_wire;
    
    reg  [NUM_CHANNELS-1:0]                    rdempty_reg;
	localparam ZERO_WIDTH = 256-{WORD_WIDTH+1+1+EMPTY_BITS+40+6} ;
	wire [NUM_CHANNELS-1:0][ZERO_WIDTH-1:0] ff_d_ZEROS; 

	
	genvar j;
    generate
      for (j=0; j<NUM_CHANNELS; j++) begin: gen_zeroes
	assign ff_d_ZEROS[j] = {ZERO_WIDTH {1'b0}};
      end: gen_zeroes
    endgenerate	
	
	
	wire [NUM_CHANNELS-1:0][ZERO_WIDTH-1:0]  temp1;  

    genvar i;
    generate
      for (i=0; i<NUM_CHANNELS; i++) begin: gen_fav
        // Convert to soft IP interface (EOP, SOP, valid)
        eth_f_sl_if_to_avalon #(
          .WORD_WIDTH (WORD_WIDTH),
          .EMPTY_BITS (EMPTY_BITS)
        ) i_ehip_if_to_avalon (
          .i_clk        (i_clk[i]),
          .i_reset      (i_reset[i]),
          .i_data       (i_data[i]),
          .i_empty      (i_empty[i]),
          .i_error      (i_error[i]),
          .i_fcs_error  (i_fcs_error[i]),
          .i_status     (i_status[i]),
          .i_valid      (i_valid[i]),
          .i_inframe    (i_inframe[i]),

          .o_data       (o_data_1[i]),
          .o_valid      (o_valid_1[i]),
          .o_sop        (o_sop_1[i]),
          .o_eop        (o_eop_1[i]),
          .o_empty      (o_empty_1[i]),
          .o_status     (o_status_1[i]),
          .o_error      (o_error_1[i])
        );

        assign ff_din[i]      = {o_data_1[i], o_sop_1[i], o_eop_1[i], o_empty_1[i], o_status_1[i], o_error_1[i] };

	if (ENABLE_ASYNC_ADAPTERS == 0)  begin
           assign  {o_data[i], o_sop[i], o_eop[i], o_empty[i], o_status[i], o_error[i]} = ff_din[i];
           assign o_valid[i] = o_valid_1[i];
        end 
        else  begin 
           dcfifo  dcfifo_rdfifo (
                    .aclr (i_reset[i]),
                    .data ({ff_din[i], ff_d_ZEROS[i]}),
                    .rdclk (i_sl_async_clk_rx[i]),
                    .rdreq ((~rdempty[i])),
                    .wrclk (i_clk[i]),
                    .wrreq ((~wrfull[i] & o_valid_1[i])),
                    .q ({ff_dout[i], temp1[i]}), 
                    .rdempty (rdempty[i]),
                    .wrfull (wrfull[i]),
                    .wrusedw (),
                    .eccstatus (),
                    .rdfull (),
                    .rdusedw (),
                    .wrempty ());
            defparam
                dcfifo_rdfifo.enable_ecc  = "FALSE",
                dcfifo_rdfifo.intended_device_family  = "Stratix 10",
                dcfifo_rdfifo.lpm_hint  = "MAXIMUM_DEPTH=32,DISABLE_DCFIFO_EMBEDDED_TIMING_CONSTRAINT=FALSE",
                dcfifo_rdfifo.lpm_numwords  = 32,
                dcfifo_rdfifo.lpm_showahead  = "OFF",
                dcfifo_rdfifo.lpm_type  = "dcfifo",
                dcfifo_rdfifo.lpm_width  = 256,
                dcfifo_rdfifo.lpm_widthu  = 5,
                dcfifo_rdfifo.overflow_checking  = "ON",
                dcfifo_rdfifo.rdsync_delaypipe  = 4,
                dcfifo_rdfifo.read_aclr_synch  = "ON",
                dcfifo_rdfifo.underflow_checking  = "ON",
                dcfifo_rdfifo.use_eab  = "ON",
                dcfifo_rdfifo.write_aclr_synch  = "ON",
                dcfifo_rdfifo.wrsync_delaypipe  = 4;

                assign {o_data[i], o_sop[i], o_eop[i], o_empty[i], o_status[i], o_error[i]} = ff_dout[i];
                assign o_valid[i] = rdempty_reg[i];
                
                always @ (posedge i_sl_async_clk_rx[i]) begin
                    rdempty_reg[i] <= ~rdempty[i];
                end
                // assign ff_dout_wire = (rdempty_reg == 1'b0) ? 212'h0 : ff_dout;
                // assign {o_data[i], o_valid[i], o_sop[i], o_eop[i], o_empty[i], o_status[i], o_error[i], o_ptp[i]} = ff_dout_wire[i];
	end 
      end: gen_fav
    endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flVpG0e7AnNQaOa+W3oORyzUm4oDGCqu8C4dZcEoYoU7d5sMz3VWwVQBpNCks+ZbXBT0EuCH+Jcb3FG9T/aMttxVyim5D5IjLfK6/2H8nH+bTpG0zejjpJDFbszOWWMwexdD9t7UxzwPXeAy+DHZF4Fy+bL4CK03yxK65snaeuzegZaeIeT7x/G5bxpySEa90slg/9sghv6Jkph0VyosaaagO+WYdfRLmCp9y7QFgYH56d6oTC8tJiYptB0REYXnI14wsgeTxU20+RyXBLz+UW9ujh8bGQcztBNq6b8RGAJCAhpVyJdChREoH896raDQ+KhrKb+GxdkvlIDFAjM0oG5Z3LiqKkxLd5B/pWmR+vIVwyl3FJiUoGQEuTTCYkira+HjI3O1L6lVQK72sxfFhOvkeHcqz/8FigigIsIzcxNOo0T7k2NEk3iGWqwdqQYyg5csplrcT/DhHBo1PUuMPI1ouP5GxtTqmdlyXIwhELyviGXMRFFSb+c/8X4gdc+p40Ug0+v743RTMqCDAFhzn1BhQcsByYKj7Xb8cUxgcUvz6ysH25Zkq4zakatCDYY4Ku39XBdjlouXFlLmJEhLDSmvNYhlwkAMGPYzoX8RtrwoSoT94Mj8t6BLsPLzw3qf3Ame1g0PBVGLsUl8b+wxbi4STvNihYJRa4U9qJqhI2eDNfUQApQV+o9gPBDxOSyOUO0UvIEnzbC7WkXWowCKFZM4e4Yabo7syi6KQTKIUwqntr6yqHpTJdky0gZKtXCMa16kzU1js6F8gfqNZrAD5RJ"
`endif