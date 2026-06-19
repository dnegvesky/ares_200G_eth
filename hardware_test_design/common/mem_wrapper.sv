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


//
//
//
`default_nettype none
module mem_wrapper #(
    parameter DEVICE_FAMILY  = "Arria 10",
    parameter DW             = 8,
    parameter DEPTH          = 8, 
    parameter RAM_TYPE       = "AUTO",
    parameter OUTREG         = "ON",
     parameter SKIP_RDEN   	  = 0,
    parameter INIT_FILE_DATA = "init_file_data.hex"
)(
    input var  logic                     clk,
    input var  logic                     wren,
    input var  logic [DW-1:0]            wdata,
    input var  logic [$clog2(DEPTH)-1:0] waddr,

    input var  logic                     rden,
    input var  logic [$clog2(DEPTH)-1:0] raddr,
    output     logic [DW-1:0]            rdata,
    output     logic                     rdata_vld
);

nbq_scsdpram #(
    .DEVICE_FAMILY  (DEVICE_FAMILY),
    .SKIP_RDEN      (SKIP_RDEN),
    .LOG2_DEPTH     ($clog2(DEPTH)), 
    .WIDTH          (DW),
    .RAM_TYPE       (RAM_TYPE),
    .OUTREG         (OUTREG),
    .INIT_FILE      (INIT_FILE_DATA)
) mem (
  .clock        ( clk ),

  .data         ( wdata ),           // Write Data
  .wraddress    ( waddr ),
  .wren         ( wren ),

  .rdaddress    ( raddr ),
  .rden         ( rden ),
  .q            ( rdata )            // Read Data
);

always_ff @(posedge clk)   
     rdata_vld <= rden;
   
endmodule
`default_nettype wire
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMApnrugKFaHc8b/ILaNUoVO6rxDRzvDHZTwJiCC4Y6g8bMmfH8eKkJXj4Hwt/j68IbAvEqRnWlzRpeTKUgXK4qN+gePFlHRbRYN29+LJTsu1FqZrY6Fs4Mil8ZTG1s+dSMUgarmzvR4svDg+vKUuIqzqevX1QMwZvpr/VJ2YZtDJeCM8Lyq7KvWJyLa3j8u19KXjJFlBFA4/zebuN/csJCUwrLkJ5MEjUUwn1rBIEm1TDPcPrRFUQ+EuoOgYPeqzh64NzKIzgEOdWFB3j5bBiSF4MpeRpuJJKqQH1VIcJx0J0DUGEkDcjdPzIM6KOyBiIsdqqbQo+gziOoa9b43ukMH2Ico6yghlrgL0CZqlKK02l/bZNwp6Cbyj1yGTrm0t2w7V2cF7uwmygtj4GoZ8wY5Uu5Pr6gzduElxXGilcFdwvEW+v7cNxmW/SC/Qy+BSHfrARFfoxICkKd4H1ExuMgMLrp2sJLlQxJJET493gAFfyYzn06zn01OLtkbKY1khrqeJobKbgZ1+C8vLAic1SXLzIg8ZoUNhRf5/ymw7NMeW9GmmFSQD1A5CCF+/iru1fTsoxvTYVaevO/XhKkz6jaB/dryqh/b2J7dQn6SJn8VIK5pjhVqFxB4B2psF8gRcY+gKrd203Nnv/96Cwtx4oS/KEKIdjCId1ROfswRmTNJI8IXvuc/Nj4ImB7FAvwNpGZO/B7qMW6gLSSb+3iPYQjIkCJ/4LAVqSKxDq2lmAcxmkzX9+50Aw5paB1jXN33EaXdhC76/ehA5OP6+o+Fs17cY"
`endif