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


module eth_f_50g_rx_rptr_gen_async (
    input   logic               i_clk,
    input   logic   [5:0]       i_ptr,
    output  logic   [0:1][4:0]  o_ptr
);

    always_ff @(posedge i_clk) begin
        case (i_ptr[0])
            1'd0 : o_ptr <= {i_ptr[5:1], i_ptr[5:1]};
            1'd1 : o_ptr <= {i_ptr[5:1] + 1'd1, i_ptr[5:1]};
        endcase
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fnmQOSaQKKljTzFnl7o9JWe+LK5etZ8gkeLybCqlwRAbnjgQ9vbl6K8TSsQFkDgTXL/FCHnCJsGhAMnf8KsCGwkHLPWMi3wiwRQgstMO+PNNWuB/I+ThTs9zCgVAgQgi2KgfjMRRLGAMplddqeSkqItRY6/jBs6oqn+C5egqm4nzzH7tmFlQVZ+QyIexnFlfSymJ+hjabVS47kPGCyEEy9s7ly5WnCPROGqJnmqpSkfPJ7g+BElOttuhpoVf7RwHoC9oOgMXBSpR2sWJo7vn2Fbfna5XgyefXGIopByNW1F8V4ONQ2VEVJyn+mAuq/zIqKoe4cWfO6cPKufzdXdmNipXxsTFvmLLvvWkxeV4SyPbFInF1MIKNEQc7qowcK5BvG19E4RSFsmxqKxS2KfWXickgynVWKa7t4EVHUczZG463i+1ne+Cq+8iq99r7KJUdmbinCv6FyNZOuvB9233vmh3ksUi952gLtBRofyJSAGpGjKiHwXzGQ5tnAgVURjlofrc8OI7ngHtpDPAxmmtsYQwKGQlyJiJF6uLamxKKPriOeon0F+gZ6O/QbEZORKLArzICF+PWCWfqTL5GjCoxIa3nV4xYwBQOKxMchigEwARxoAe1bjaSa4JLLyAc8DBRQW34Lfdv/JcFYzXJczxnKacY7AmciD/crlm5e/L60VMf88f2U2HeF/IaCBh6MR1I4QY/aQKeyrdZlPcEquTKt3vIeA+usK8ZImTkAnd2KfEuJ82zrLtnc8+NLeEUIJLHFRoX4+VpWMq5B+Qf624Bad"
`endif