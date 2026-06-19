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
// baeckler - 07-12-2014
// DESCRIPTION
// Wrapper for MLAB hardware cells in typical arrangement

module eth_f_mlab #(
	parameter WIDTH = 20,
	parameter ADDR_WIDTH = 5,
	parameter SIM_EMULATE = 1'b0   // this may not be exactly the same at the fine grain timing level 
)
(
	input wclk,
	input wena,
	input [ADDR_WIDTH-1:0] waddr_reg,
	input [WIDTH-1:0] wdata_reg,
	input [ADDR_WIDTH-1:0] raddr,
	output [WIDTH-1:0] rdata		
);

genvar i;
generate
	if (!SIM_EMULATE) begin
        /////////////////////////////////////////////
        // hardware cells

        // the fourteen nm only (the Stratix 10) needs another data register
        reg [WIDTH-1:0] wdata_reg_2 /* synthesis preserve */;
        always @(posedge wclk) wdata_reg_2 <= wdata_reg;


		for (i=0; i<WIDTH; i=i+1)  begin : ml
			wire wclk_w = wclk;  // workaround strange modelsim warning due to cell model tristate
            // Note: the stratix 5 cell is the same other than timing
			//stratixv_mlab_cell lrm (
                        tennm_mlab_cell lrm (
				.clk0(wclk_w),
				.ena0(wena),
				
				// synthesis translate_off
				.clk1(1'b0),
				.ena1(1'b1),
				//.ena2(1'b1),
				.clr(1'b0),
				.devclrn(1'b1),
				.devpor(1'b1),
				// synthesis translate_on			

				.portabyteenamasks(1'b1),
				.portadatain(wdata_reg[i]),
				.portaaddr(waddr_reg),
				.portbaddr(raddr),
				.portbdataout(rdata[i])			
				
			);

			defparam lrm .mixed_port_feed_through_mode = "dont_care";
			defparam lrm .logical_ram_name = "lrm";
			defparam lrm .logical_ram_depth = 1 << ADDR_WIDTH;
			defparam lrm .logical_ram_width = WIDTH;
			defparam lrm .first_address = 0;
			defparam lrm .last_address = (1 << ADDR_WIDTH)-1;
			defparam lrm .first_bit_number = i;
			defparam lrm .data_width = 1;
			defparam lrm .address_width = ADDR_WIDTH;
		end
	end
	else begin
		/////////////////////////////////////////////
		// sim equivalent

		localparam NUM_WORDS = (1 << ADDR_WIDTH);
		reg [WIDTH-1:0] storage [0:NUM_WORDS-1];
		integer k = 0;
		initial begin
			for (k=0; k<NUM_WORDS; k=k+1) begin
				storage[k] = 0;
			end
		end

		always @(posedge wclk) begin
			if (wena) storage [waddr_reg] <= wdata_reg;	
		end

		reg [WIDTH-1:0] rdata_b = 0;
		always @(*) begin
			rdata_b = storage[raddr];
		end
		
		assign rdata = rdata_b;
	end
	
endgenerate

endmodule	

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fl88iECzz6I8I/1D+ZXMKbAu8PN2Qm6oe+Mlvbe3FdOc4knc6JxeDpuOScVb8s/WjCWjtLiuU1vnH4Sdhh46RLo/HtAWq7JjjhnwC6xaeEVedvcgTTGHFpCnKzmVp4O0LRW/5mN962QPFDpGfw9vxXJ+3oKtKNIHu22zRD5k3GUoBddjPthBr3wOQYmjeTeEfaN3ZwS9T0vYTlDb2NqxdENRKKM8xF/UCZefE/k7HS3/LvhVRuDclLf1YV1A308TC1qvZfFe8IVqiUtOsK7Pp05hIuREnMEx6/mw8FABzFtjQOsU9rybSYiRpk0HfJOSc9uc1qSG5exjsTHMlVKYaidnb/p46WrLTFpEHxIGhqzyQI+hw4A8TutxSoTnrht/yz3q07UyyBeXaJ3DTdn6B6Q+IS4muzwWFOek+VmwKKUYggNWg6eNYnKq58oDCx+p2SihWpG9N56iIDh8+8ajrY4AZreMwEFQ4/Nbsjb9SotypEgB19cS44K2oMXS/lkc2MApCtuix+IuX4qUAobleuzTDoStA1W+PH/wUmmPPlzQta+5Bl8usC9iozMMDEBi8ftjtjqfSTuWCPwctRZSVNNqupWG98xNCTnoKAeBN+dKBkw658iRrYX2c+WmElbLszQ7MobmLeTAOG5heg37FRUa8dsckZ7G5SXnZSOzASRivA5WG5ArbO24d/YOt4+DMDYhVdzEoLdKj6fJ7By+iEmJpCBjPtjjp/TAx/9e//5n7bXlRSYEAsyWl49WB0gyd4hR61xQWqWrH7psQj2zUd+"
`endif