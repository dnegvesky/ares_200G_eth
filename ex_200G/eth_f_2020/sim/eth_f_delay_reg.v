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

module eth_f_delay_reg #(
    parameter CYCLES = 3,
    parameter WIDTH = 1
) (
    input              clk,
    input  [WIDTH-1:0] din,
    output [WIDTH-1:0] dout
);

    genvar i;
    generate
        for (i = 0; i < WIDTH; i=i+1) begin : bit_loop
            eth_f_delay_reg_1b #(
                .CYCLES (CYCLES)
            ) delay_1b (
                .clk    (clk),
                .din    (din[i]),
                .dout   (dout[i])
            );
        end
    endgenerate
endmodule

module eth_f_delay_reg_1b #(
    parameter CYCLES = 1
) (
    input   clk,
    input   din,
    output  dout
);

    generate
        if (CYCLES == 0) begin : g_0_cycle
            assign dout = din;
        end else if (CYCLES == 1) begin : g_1_cycle
            reg state;
            always @(posedge clk) state <= din;
            assign dout = state;
        end else begin : g_n_cycle
            reg [CYCLES-1:0] state;
            always @(posedge clk) state <= {din, state[CYCLES-1:1]};
            assign dout = state[0];
        end
    endgenerate
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+flnyCAmuxPao8H0jvkqADli0iTBFeanZ7Qya1GoQ+BI9XkEX+HNi3CtWB8NK5U12Ljob35qfdNAYvnTdI6nySGsQjO7z/ArAHja+m8LkGYcNlskALeEA/MP+8ZCTVcCIkvEQ2MzejLaojNtW4kq5KwlNQwRCzfXIf5QAuO2MHTjhglMjnio2q302CGFDDazrq4Yojkk5boUaTC0CQdDAVaiWAFtx26ujTdVLVIoyq6gGQEv2t4XjPCGDRChu2eGx9sl92z00J0v7njwdsXhyNOzcsNNz5dtjh4M/CElNmMX1k05aeG648SZTzMuZWQCF5snpwFfSrZ5PWPYYjF3HyGHoXOEcBbE4StEDl1Wf0vzJ2t8WObxHpDFhQHl8Am6/qsXCEQkLnSnifZPH6OwZZzVqeKpZZ9X1de7jDNuepdeVBdzrc8b9xtbFhhQlESweFy7dldVXjkxDXgm1T2mqAa+QdGdDv8sAZnbRaLAg75Sulfr1HDSOT5jiixpVvBWFt5M5R6xAIGlSL6bRDkKdk81XJsLgSl7lc9XujBdd/Ol6r/sWsaBczZ4dUtfyTZNiEV2kGuVSbP7ojU1g+UelYzGYVfDAePDzXU3gZV2jNLTHerbBYtJSxdCBYMU5ujb1cOwnYDBaQ4UnzyUXVs6cniUHs1GpCcZYH8OM3E01vJZOeSdmYqPZF5tn8JZ/A1umLBlexG2N0Y4EnnhvynhDjpha1r+4lpJhGefUJv1Aki5cQ8gt9vWnbLSlsvT/wnGHa+COy3Dd5pje9hjvWqEmBz6"
`endif