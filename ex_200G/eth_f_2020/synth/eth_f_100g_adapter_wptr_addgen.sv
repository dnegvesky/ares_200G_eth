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

module eth_f_100g_adapter_wptr_addgen (
    input   logic               i_reset,
    input   logic               i_clk,
    input   logic               i_valid,
    output  logic   [0:1][4:0]  lane_ptrs,
    output  logic   [0:3][7:0]  mem_ptrs
);

    logic   [0:1][5:0]  phase;

    assign lane_ptrs[0] = phase[0][5:1];
    assign lane_ptrs[1] = phase[1][5:1];

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            phase[0]        <= 6'd1;
            phase[1]        <= 6'd0;
            mem_ptrs[0]    <= 8'd0;
            mem_ptrs[1]    <= 8'd1;
            mem_ptrs[2]    <= 8'd2;
            mem_ptrs[3]    <= 8'd3;
        end else begin
            if (i_valid) begin
                phase[0]        <= phase[0] + 1'b1;
                phase[1]        <= phase[1] + 1'b1;
                mem_ptrs[0]    <= mem_ptrs[0] + 8'd4;
                mem_ptrs[1]    <= mem_ptrs[1] + 8'd4;
                mem_ptrs[2]    <= mem_ptrs[2] + 8'd4;
                mem_ptrs[3]    <= mem_ptrs[3] + 8'd4;
            end else begin
                phase[0]        <= phase[0];
                phase[1]        <= phase[1];
                mem_ptrs[0]    <= mem_ptrs[0];
                mem_ptrs[1]    <= mem_ptrs[1];
                mem_ptrs[2]    <= mem_ptrs[2];
                mem_ptrs[3]    <= mem_ptrs[3];
            end
        end
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fnFR5el9Pn5zR9prPMoL/4mppc2hlaZbLwrTgKsgBubEIvhS7448BJgXmNF7V+sIyUwIP1fCjJMQHAR0YZ4heiWmPGF158Rm/oDHjODUM0HkWi/MN6FkjbItamjBVuQp5NXDXx0+xmvb9TxWZuefa2vJWi2zlxioukdHTBf9nFBgi8Q7FBe8H0kQg9CXj9YLLdfTK9iYItvEP/KWD9i9qptuYT0ZaioKwEsOfIj09EVjaf8UUUKDEKiJqtlEynvkA8W+R4IEyNrCBCz4d6qCiWZg/fV/COGMSm743qxssSQcWqpnT5Ge+4SJJOPXZiVCXGItA+D0D3zJ19n/R6IAdsq5pwzruKpUBGpIKi85nASWp8gdfLn5YzQQcTahRj0UBna2CVFwLU73e1FY9p1voUf+FAoK+WGUbI2DAnvcGm4W/driCAEcll4HhS+Z7HDg7VFMLi2IEDu7V/we4Ftl7d1a2e9XA/J5GwGULldyHF10eD9g4t/H7brvPZ79jLaK9cP9f0B1fN9D565Y8V0MbH9j/NSi77G/QjFt8VePR3B7Ly4i5SGDU7V7TWowjRaHl1+g1WLRC4Au/+J5w3df5NPh7fR3s5XRvohR2gQBPfVsZuWM75lPHfnJQY8LN62rLa7axykHC/bLXHMIP7fFOp4eBs3nHeQmC9oaCP0Afx5ykmMmN1c6nNCqoGbgW2gaygF/Cm8RkxxzsBXNwYM+9zw+iDx5+gZXt1fopktO7LMa/gEf6cZ2GeUW7/TZkGVpmFl5yeviwVsXNSpZjET00aF"
`endif