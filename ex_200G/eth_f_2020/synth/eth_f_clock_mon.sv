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


// Clock Monitors

module eth_f_clock_mon
  #(
    parameter SIM_HURRY   = 1'b0,
    parameter SIM_EMULATE = 1'b0
    )
   
   (
    input wire 	      csr_clk,
    input wire 	      clk_tx,
    input wire 	      clk_rx,
    input wire 	      clk_pll,
    input wire 	      clk_tx_div,
    input wire 	      clk_rec_div64,
    input wire 	      clk_rec_div,

    output reg [31:0] clk_tx_khz,
    output reg [31:0] clk_rx_khz,
    output reg [31:0] clk_pll_khz,
    output reg [31:0] clk_tx_div_khz,
    output reg [31:0] clk_rec_div64_khz,
    output reg [31:0] clk_rec_div_khz          
    
    );
   
//// output mapping is as follows - 000		, 101			,100		,011	,010	,001	   
wire [7:0] mon_clocks = {2'b00, clk_rec_div, clk_rec_div64, clk_tx_div, clk_pll, clk_rx, clk_tx};  
reg [2:0] mon_clock_sel = 3'b000;
wire mon_clock_rate_fresh;
wire [15:0] mon_clock_rate;
eth_f_fmon8 fm0 (
    .clk        (csr_clk),
    .din        (mon_clocks),
    .din_sel    (mon_clock_sel),
    .dout       (mon_clock_rate),
    .dout_fresh (mon_clock_rate_fresh)
);
defparam fm0 .SIM_HURRY   = SIM_HURRY;
defparam fm0 .SIM_EMULATE = SIM_EMULATE;

always @(posedge csr_clk) begin
    if (mon_clock_rate_fresh) begin
        if (mon_clock_sel == 3'b101)
            mon_clock_sel   <=  3'b000;
        else
            mon_clock_sel   <=  mon_clock_sel + 1'b1;
    end
end

reg [31:0]  clk_unused_khz;

//moving the 5th input to 0th mapping of the mux as the previous value is latched for the new mux value inside eth_f_fmon8
always @(posedge csr_clk) begin
    if (mon_clock_rate_fresh) begin
        case (mon_clock_sel)
            3'b000:  clk_rec_div_khz          <=  {16'b0, mon_clock_rate};
            3'b001:  clk_tx_khz          <=  {16'b0, mon_clock_rate};
            3'b010:  clk_rx_khz         <=  {16'b0, mon_clock_rate};
            3'b011:  clk_pll_khz      <=  {16'b0, mon_clock_rate};
            3'b100:  clk_tx_div_khz     <=  {16'b0, mon_clock_rate};
            3'b101:  clk_rec_div64_khz   <=  {16'b0, mon_clock_rate};
            default: clk_unused_khz      <=  {16'b0, mon_clock_rate};
        endcase
    end
end

endmodule // eth_f_clock_mon
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "G5LSFfDtTOcWDhzVgKUQI/LZDGMtm1ADfTR0f6twomJCB/Va2OAD/PjvPNCPHOaETdJN7C/xLuvVF+RCUrKQ7+lRwOP/3Casl50GvCOl9KlEsFd+dxH3jZfKVFZN+JMsvLq9gYeCtbVQ+p82lFaAeHt9Jdj8iOol6g6PPB4+Are8AVHkwSKVEORdkY5ZOqTrs4BMnBjj7xhWAUGzZBkMljl3290UFFLNlsyHvroIPHDaEsibiTP0erAkupEl5x+3dypUAG86EN/+z3Rw4ts9py4skSAuYcP7YJsO8xlanu10YWoENHePyjLK7CXEq5+GOHtJvpltnO0/kbCXWuZJKHALJBdzHxhJyAuU0+xZL1dRyHNBwCmPhynnoiBkOMknfsGqcgyWLkPaHV2Ne5iaT69dQteXbev1h+2hk19C0jtZlZBabnRtBZ8itvyKgmW5thTAoht2rl1KCpsU46dbZL/5yW7D1qOVKAIRTIKZnEhs8hG0TWwYt8RNY1YlUmgzesvVqhkMYBVSjMfiEsTixBug/+r/WgmmFA5MB9dv6Qw0+2ShIuEKGx6FaYmma/lzYWI6nxI9bZjDHF7wR0WKI9LnMHw3Kw7EXT43Mxq/td2vpOzQNeL9Wenh0Xcj1MfCrWcBVbDvkQKv4zok7rwiL3flwEeMqjobR4mYztGbxhgqx5x+iilBCJE+QOge/jU/i0RVffAaNRjH1xV5JI3Djb36bvezOdqIYwZtyn3ax0+T/XAGc92BmNpSIcmBZ5NtJcQ2SEck9AT2wQh+WIn63ffdHM/LJ/7Ibvbjea/Xi6jbA2rivYpFaNQAHF8gKW8Pd2sVNLau5T+yjv253MiEjAzIcN5M/Ec5vWvSqAQja8RbRyIYJOc3dQz2Fshy9qV+v8QVBDA1J8hTQeuKUHUyJTe5SY8jgloSYHSSLjp9cASX29BEQberwvgwN+krVQGXRU8rOUlfMx5uzDBEJKNE9Y/DS2hGA2ZKdivwobzXz1R3kTn6osobCjVVAFIuioHo"
`endif