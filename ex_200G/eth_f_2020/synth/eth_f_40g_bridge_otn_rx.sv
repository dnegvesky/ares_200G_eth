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

module eth_f_40g_bridge_otn_rx #(
  parameter SIM_EMULATE    = 0,
  parameter WIDTH         = 66
)
(
   input   logic 			 	      	      i_clk,
   input   logic				   	          i_reset,
   input   logic                			i_rx_valid, 
   input   wire  [0:3] [WIDTH -1:0]   i_rx_data,
   input   logic        		          i_rx_am_valid,
   
   output  logic [0:1] [WIDTH -1:0]   o_rx_data,
   output  logic                      o_rx_am_valid,
   output  logic 				              o_rx_valid
 );
   
   logic [0:1]                          o_rx_am_valid_temp;
   localparam  BWIDTH = 1+WIDTH;  // am_valid + data
   logic 			                	 mem_sel;
   logic [1:0] 			       			 empty;						
   logic [0:3] [BWIDTH-1:0]              fifo_wr_data;
   logic [0:3] [BWIDTH-1:0]              fifo_rd_data;
   logic [0:1] [BWIDTH-1:0]              fifo_dout_reg;
  
   assign fifo_wr_data[0] = { i_rx_am_valid,  i_rx_data[0]};	
   assign fifo_wr_data[1] = { i_rx_am_valid,  i_rx_data[1]};
   assign fifo_wr_data[2] = { i_rx_am_valid,  i_rx_data[2]};
   assign fifo_wr_data[3] = { i_rx_am_valid,  i_rx_data[3]};  
		

 //empty[0] - 2nd set of 4-lanes data i.e. [0] & [1] are read out. 
 //Indicates true empty of both FIFOs - !empty[0] used as read enable
 eth_f_scfifo_mlab #(
		.SIM_EMULATE (SIM_EMULATE),
		.WIDTH       (2*(BWIDTH))
	) i_bridge_rx_scfifo_mlab_1 (
		.clk     (i_clk),
		.sclr    (i_reset),
		.wdata   ({fifo_wr_data[0],fifo_wr_data[1]}),
		.wreq    (i_rx_valid),
		.full    (),//unused
		.rdata   ({fifo_rd_data[0],fifo_rd_data[1]}),
		.rreq    (~empty[0] && mem_sel==1), 
		.empty   (empty[0])
	);
				
   eth_f_scfifo_mlab #(
		.SIM_EMULATE (SIM_EMULATE),
		.WIDTH       (2*(BWIDTH))
	) i_bridge_rx_scfifo_mlab_2 (
		.clk     (i_clk),
		.sclr    (i_reset),
		.wdata   ({fifo_wr_data[2],fifo_wr_data[3]}),
		.wreq    (i_rx_valid),
		.full    (),//unused
		.rdata   ({fifo_rd_data[2],fifo_rd_data[3]}),
		.rreq    (~empty[0] && mem_sel==0), //data from this FIFO should be sent out first
		.empty   (empty[1])
	);
	  		
//read toggle logic		
	always @(posedge i_clk)
	begin
	  if (i_reset) begin
	     mem_sel <= 'd0;
	  end else begin 
	     if(!empty[0]) begin
            mem_sel   <= !mem_sel;
		end
      end
	end
	
    always @(posedge i_clk) begin
		if (mem_sel == 0) begin
		   {fifo_dout_reg[0],fifo_dout_reg[1]} <= {fifo_rd_data[2],fifo_rd_data[3]}; //first
		end else begin 
		   {fifo_dout_reg[0],fifo_dout_reg[1]} <= {fifo_rd_data[0],fifo_rd_data[1]}; //second
		end
	end
	
	assign { o_rx_am_valid_temp[0], o_rx_data[0]} = fifo_dout_reg[0];
	assign { o_rx_am_valid_temp[1], o_rx_data[1]} = fifo_dout_reg[1];

	assign  o_rx_am_valid = o_rx_am_valid_temp[0];
	
	always @(posedge i_clk) 
	begin
	o_rx_valid    	<= !empty[0];
	end 
 
endmodule 




`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fkYQyj4twRjtZUWI8X+gageQVmUtFXnhO90xoVHN2zdL8dSBFvmCeKdEuHS0DigKLcVjZzZ7xfRRZABtnd6Zr7ITspGn65dc7fR7v1DKyPFuIapDbyidGGTjPZCu2QKRH7dPZBWJYJNrYe6bLBCMisYyQSQrJSggmTlHVKvg2kPePIzOZtSCInUmmG+vfKIBMm54MaVCgObwQK/xuvFIFd0TSrq+f3a1BtBUkYPc8KhqafTpBanZWwuaSYNHgOXyKD+yJzmnAXUv2dN2dmLcnz38KSlPOstPXgfrcwC3ZLofBUpKvGyorM0UF1zbuqlwtdRFBA0hpp4/B0y+hMO9+i2K1UQ591rmRt5P9nEG05nm/X+KJIsSWkgPCg41JC7fl3qOYKZxigXsJ7Db2+H0hyWFsmgfmYczn8Smz32Ex8Lvvd+v7zW4SMXshwjFF8c+yDa+dh9NlA+zvd2IMBgUk9OSzLf2RCUg59It6R7ZAQlcSM89XqsbkmNyk1q5ao7L8n8TbVry9n3OOC0+j2/OyizQbi+IC6IakrBuYJ1Uz79PpsXyczEiThGdpH0kEX/kA/U44Olr+IrpS6wmcZpkTEmKI1yYAWJRF/Xh51PK/1YUGcv++QANd+GnEKg/wUhQOKyOX7tF7aCqyTqj+NeSZF215assAiu8iAZjk3YKy/KAVZ7Pj2qo2G00eFkN52xteE4Q5Ywg64hjnxAVwvGisVQLj0M79eo7E0zaIbaeQL7CcdvfPNcwzQpgPZlJMjvABA0MWG0sn1GyMCgMIRuEt1/"
`endif