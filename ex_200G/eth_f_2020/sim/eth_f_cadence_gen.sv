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


module eth_f_cadence_gen #(
parameter SIM_EMULATE = 1'b0
) (
		    input i_rst_n, 	//Reset input, active low
                    input i_clk_tx_div, //TX PMA Div66 Clock (390M/312M/156M)
                    input i_clk_pll,    //GDR System PLL Clock(403M/415M or Custom Clock)
                    output o_cadence    //Cadence output @ i_clk_pll
                    );

//custom cadence - efifo implementation
localparam AW=4;
localparam THRS=7;

logic [AW-1:0] wptr=1<<(AW-1), rptr=0;
logic [AW-1:0] wptr_sync;
logic [AW:0] ptrdiff;
logic [AW-1:0] ptrdiff2;
logic pempty;
logic i_rst_n_sync;

// synchronize i_rst_n with div66 clock
eth_f_altera_std_synchronizer_nocut rst_n_sync_inst (
    .clk        (i_clk_tx_div),
    .reset_n    (1'b1),
    .din        (i_rst_n), 
    .dout       (i_rst_n_sync)
  );




always @ (posedge i_clk_tx_div or negedge i_rst_n_sync)
begin
    if(~i_rst_n_sync)
        wptr <= 0;
    else
        wptr <= wptr + 1;
end

eth_f_pointer_synchronizer #(
	.WIDTH      (AW+1),
	.SIM_EMULATE (SIM_EMULATE)
) u_wptr_sync (
		.clk_in     (i_clk_tx_div),
		.ptr_in     (wptr),
		.clk_out    (i_clk_pll),
		.ptr_out    (wptr_sync)
);

assign ptrdiff = wptr_sync - rptr;
assign pempty = ptrdiff2 < THRS;

always @ (posedge i_clk_pll or negedge i_rst_n)
begin
    if(~i_rst_n)
        rptr <= (1<<(AW-1));
    else
    if(wptr_sync[AW-1:2] == rptr[AW-1:2])
        rptr <= rptr + (1<<(AW-1));
    else if(pempty)
        rptr <= rptr;
    else
        rptr <= rptr + 1;
end

assign ptrdiff2 = ptrdiff[AW-1:0];

assign o_cadence = ~pempty;

endmodule 
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "G5LSFfDtTOcWDhzVgKUQI/LZDGMtm1ADfTR0f6twomJCB/Va2OAD/PjvPNCPHOaETdJN7C/xLuvVF+RCUrKQ7+lRwOP/3Casl50GvCOl9KlEsFd+dxH3jZfKVFZN+JMsvLq9gYeCtbVQ+p82lFaAeHt9Jdj8iOol6g6PPB4+Are8AVHkwSKVEORdkY5ZOqTrs4BMnBjj7xhWAUGzZBkMljl3290UFFLNlsyHvroIPHAJeFyWWlmxHCU/YR5rtuuDSlJ1pJRx/Ryo0D63lAGzwQMd6G4to397VmIVdI4/l4IfL9ijs5DL1vTvJAqWyjkN1zWD0+7QOosA74FjD3udWkfTHOuhAH7OIHzvhfZl4jjbjvCgUZJeVTe8VvkKjeqxIB06yQlCH/EuaPUBzpzM2GgZhhznZEuMx4bpsllZp1t/JSi5vzkUxxUsLmXKE135t1VuqHjCkTvsDT9RewZAidh7YbhOJmo2S9Z/BI6yR4rQVLl6OpsXt0tBjPBshKPXJVyLZRiwF+OB5Tflt7Kb+P8yesEtb6W0K3HU4/jRNfvMl/xux1kWVWZSmscVArskqcUBvY7Xd6zqY2rXc1BBIGcUjKNiyBrgbYShFBe4dpMRnlN+AihFuOYQA4BuLhWRqTaZDhXcikMwojjI28/NVGP2IdarP6IyTo6A5xE/1NJ3n7seL/7I7gsZ8UQlfdiWqGoBOOw3xFD41jvmyHI5F5Bgo0xR7cplbr74Q2ZC3BiMblP79rXsj9cgE9ek3RKI8kpgLlzgJwf15QRijKU7KIe4xRt8OmGWvXBIA3QBOxUGKIOy8Zelbm5FAjepgu1FDDsJMmgPX75OG5EsiY374gbUyqEzRtS3hGkvTkXwxBC1Xlc3ybauSSGZ9jbOaiZkcljDE87DDs7qFfeHgBpGQhWJOtKf/ligzJoEOewKEUqsvH3L/XbkmRo/9Bc1o3Zc5d2JDHg59zhI/re9J3/5OgbYfqUnUAxZRkCpFTfpFk77EQdQm7RTPKTZWgSt3gT8"
`endif