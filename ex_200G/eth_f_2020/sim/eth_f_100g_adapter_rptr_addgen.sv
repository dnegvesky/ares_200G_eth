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

module eth_f_100g_adapter_rptr_addgen (
    input   logic               clk,
    input   logic   [7:0]       i_ptr,
    output  logic   [0:7][4:0]  o_ptr
);

    genvar i;
    generate
    for (i = 0; i < 8; i++) begin : lane_loop
            always_ff @(posedge clk) o_ptr[i]   <= (i_ptr[2:0] <= i[2:0]) ? i_ptr[7:3] : i_ptr[7:3] + 1'b1;
        end
    endgenerate
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fm8WddihW1sdiZvZevtftGLWSKd6ajA7omg4lionL4N9H3vQNY6pkxQ/qCL6QE25uEpe2ZEAcurY/GgCDeJW3gK2J4tWhuqhsDm5NcyS9/SFsbmWXmT95zKqyxBLA1wNqMFtmIyai6uvl1NRIVddXBaCPs/ZcUTraAIA+7gCl63frFw8eiBTFJ9N+yeu6s90UxhGlQTlzatxdxu1mDaL9kQY0qo7Qe/19+NW5nL7BGBsCvVYeHq5gAISQMYya85ziQmGi3S5Q//qRsRwm/XkwVweXXwrWKeXR/vp3kTf+Wess9wIAEhsmLerFtCWRs/B5yz9ODxLk+zhxZ/0iDgGCR4uVlN8kpBos1C/SL9WBW+OA9Y3K+JoPB9JDUVpr/RfefWX1xyGFKb39W1QptCHm6wj1G4Q0Jfnt+62I9/p2fqhplOLhz1wZ10rb1wrI3BpG+9CEV/HS6LSia+JCRpzdhXp2vj5vbkWeiH9KxkF3CK2MLSTU3ipWAiXfcT1jUoWhNhvLR8TW1M0zYpS+DDANi/12ITfBD+pC/fLJz37S2gRc50+9dvKEZ66dXEwYaNt/XllMJsfX66MTs9OsDQZF93+YiRAKNm6UdIk/kvkmY+0hrNli1keZNul/aVOjG/Sp0q3fe8v1y6DeLpHDMfkLRL9Jl0y9lF+6gDPRvYv7/f7p1Wd26EJ7sChkNDElA4h8vLvE96JV8cGL0K8n1OjJ215ToEVzGi+V9v2V9y75arDdnZUzKZ0u7ssUQDArSW48mByUCJIzVRwTuBF5Up60Wp"
`endif