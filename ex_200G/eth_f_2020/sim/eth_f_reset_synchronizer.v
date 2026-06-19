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


`timescale 1 ps / 1 ps

// DESCRIPTION
//
// This is a small register circuit for synchronizing aclr signals to produce asynchronous attack and
// synchronous release across clock domains.
//



// CONFIDENCE
// This component has significant hardware test coverage in reference designs and Altera IP cores.
//

module eth_f_reset_synchronizer (
    input   aclr, // no domain
    input   clk,
    output  aclr_sync
);

wire aclr_sync_n;

    eth_f_altera_std_synchronizer_nocut #(
                    .depth(3),
                    .rst_value(1'b0)
         )  synchronizer_nocut_inst  (
                    .clk(clk),
                    .reset_n(!aclr),
                    .din(1'b1),
                    .dout(aclr_sync_n)
    );

assign aclr_sync = ~aclr_sync_n;

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fl9eiJ4OATbjfA8CnnsYI0N+OXPBnLXC1t+STYaO3jX2678gI+uppblaDrLFFwzw5NWJl2XAWXmkUgm0hqSn98/+4l3dhLeOTjLcpcTIDU7f668xIM9tZ/NZ5hkZsrKUJnwo9oI1BZ13bf00ALlWD1SqFZVmDA951fWE9k8+1MmYJnA4C6G9eW6dzbHJ9QAB5snpeirktOX2ms56adMqgDDTIz+ckxcylY0wpyblKjclteDIaSmiIFnP1B4L5pT2U3tR4LGIIanXBqBLZ2Q0tHloBDXNV6bh0cKu7MpnOr7JKmq2tmZR3E9TBlsDNzZ0L+xzG9kh7Ku6ZB8h0CWU6DhV5etp4rorfr5u/4/yGlq8z7otQK2kcXHelX/m8IDmudOlUpCqY9RXPND6I0tYFzhTu1t72YJl+amHX6PfFVpu/IYFdsaCkTfUVz9SmBwMHTjAatXXz64Lb4rHf0PM26C9+URoPxSsP8/pziE1qwRWyhBTQNd7d54QH/SJLawBv7IQjD4m4V5/qoNYD6ol3LGwd4wlr7P4Atqv/yyNrv16MIFwMFOJs1Hc5P3hsMjpLT/4YxvlmKO9X7hFwWWjxzPFQcj00gwo+Vi24Zju4+8+PUgA2jVqClkJLMg0Cdz2lX9FDWaXNCVUmwZPaLJilXeRSAAK37z49cS4lOFQDOM9VIh6bUjXTdAEEjxqf1w7YxwLppVDd1E/xHipCTndo99Gd3chzwIUXWbFuZ9AR5Y+74x4tMOz0IifWZFL2UYCw+q3HKOu8wGpXsBvQ//oBAQ"
`endif