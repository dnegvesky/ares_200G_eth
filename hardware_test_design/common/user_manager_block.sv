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


// (C) 2001-2024 Intel Corporation. All rights reserved.
// Your use of Intel Corporation's design tools, logic functions and other 
// software and tools, and its AMPP partner logic functions, and any output 
// files from any of the foregoing (including device programming or simulation 
// files), and any associated documentation or information are expressly subject 
// to the terms and conditions of the Intel Program License Subscription 
// Agreement, Intel FPGA IP License Agreement, or other applicable 
// license agreement, including, without limitation, that your use is for the 
// sole purpose of programming logic devices manufactured by Intel and sold by 
// Intel or its authorized distributors.  Please refer to the applicable 
// agreement for further details.
`timescale 1ps/1ps
 
module user_manager_block 
(
   input   wire       i_reconfig_clk, 
   input   wire       i_reset, 
	
   //syspll in and out 
   input   wire       pll_lock, 
   input   wire       all_qhip_in_rst,	 
   input   wire       src_rst_done,	
   output  logic      rst_src_n,
   output  logic      ftile_reconfig_active,
   // resets 
   output  logic      cfg_rst_n,
   output  logic      rst_n,
   				      
   // MBX            
   output  logic      start_f_tile_reconfig,
   input   wire       f_tile_reconfig_done
);
enum logic [2:0] {idle, assert_ftile_rcfg_active, assert_rst_n, assert_cfg_rst_n, assert_src_rst_n, ftile_reconfig, pll_lock_done} cur_st=idle, nxt_st;
always_ff @(posedge i_reconfig_clk) begin 
	if (i_reset == 1'b1)
		cur_st <= idle;
	else
		cur_st <= nxt_st;
end
always_comb begin// next state decoder
nxt_st = idle; 
case (cur_st)
idle 		         : if (pll_lock == 1'b0) begin
		          	nxt_st = assert_ftile_rcfg_active;
		           end else begin
		              	nxt_st = idle; 
		           end
assert_ftile_rcfg_active : begin
				nxt_st = assert_rst_n;
			   end
assert_rst_n :             begin
				nxt_st = assert_cfg_rst_n;
			   end
				 						 
assert_cfg_rst_n         : if (all_qhip_in_rst == 1'b1) begin 
		 	   	nxt_st = assert_src_rst_n;
		      	   end else begin 
			  	nxt_st = assert_cfg_rst_n; 
		      	   end
							 
assert_src_rst_n         : if (src_rst_done == 1'b1) begin   
		          	nxt_st = ftile_reconfig;
		      	   end else begin 
		          	nxt_st = assert_src_rst_n; 
		      	   end
								 
ftile_reconfig    	 : if (f_tile_reconfig_done == 1'b1) begin 
                          	nxt_st = pll_lock_done;
		      	   end else begin 
			 	nxt_st = ftile_reconfig; 
		           end
					
pll_lock_done 	  	 : if (pll_lock == 1'b1) begin
                         	nxt_st = idle;
		      	   end else begin 
			  	nxt_st = pll_lock_done; 
		      	   end
default                  :   nxt_st = idle;	
endcase
end
always_comb begin// output decoder
case (cur_st)
idle 	                 : begin
		    	  	cfg_rst_n             = 1'b1;
			   	rst_n                 = 1'b1;
			   	rst_src_n             = 1'b1;
			  	start_f_tile_reconfig = 1'b0;
			   	ftile_reconfig_active = 1'b0;
		           end
assert_ftile_rcfg_active : begin
		       		cfg_rst_n             = 1'b1;
				rst_n                 = 1'b1;
				rst_src_n             = 1'b1;
				start_f_tile_reconfig = 1'b0;
				ftile_reconfig_active = 1'b1;
		    	   end
assert_rst_n             : begin
		 		cfg_rst_n             = 1'b1;
		 		rst_n                 = 1'b0;
		 		rst_src_n             = 1'b1;
		 		start_f_tile_reconfig = 1'b0;
				ftile_reconfig_active = 1'b1;
		           end
assert_cfg_rst_n         : begin
		 		cfg_rst_n             = 1'b0;
		 		rst_n                 = 1'b0;
		 		rst_src_n             = 1'b1;
		 		start_f_tile_reconfig = 1'b0;
				ftile_reconfig_active = 1'b1;
		   	   end
					  
assert_src_rst_n         : begin
		    		cfg_rst_n             = 1'b0;
		    		rst_n                 = 1'b0;
		    		rst_src_n             = 1'b0;
		    		start_f_tile_reconfig = 1'b0;
				ftile_reconfig_active = 1'b1;
		   	   end
                    
ftile_reconfig    	 : begin
				cfg_rst_n             = 1'b0;
				rst_n                 = 1'b0;
				rst_src_n             = 1'b0;
				start_f_tile_reconfig = 1'b1;
				ftile_reconfig_active = 1'b1;
		   	   end
						  
pll_lock_done            : begin
                   		cfg_rst_n             = 1'b0;
				rst_n                 = 1'b0;
				rst_src_n             = 1'b0;
				start_f_tile_reconfig = 1'b1;
				ftile_reconfig_active = 1'b1;
		    	   end
	
	
endcase
end	
	
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "VkZYR0XFOa8aD0fwxj/ERa21vYlJAZ9BXVOgVMWJi8I8btBfk9I6artcMZCwumun7FZDMm63AFXV8hVwqNwMplIP4nIVOxvJcPemz3oP2qHNmfdY4/jh0dNMnfNxzdl3HGI4HZdOASLg3/rpDaVvdbK2WNg8/1YAotb/KSFMiSODKgPu0prDoERx9Z8ZPCGv9OiNv0zZtlU73wHvyi/PMHUJkwXQO5ST/CpYgRqXkkULbtJg0FjQKZsx6bfpxwQ8RBOowxZur2dBwMfpKErSw1BHWhPqWW4ZDx14n/XADh7AoNDBqFwgLk9sWx7r1PlCj/H9OUfYb86v9JA/Ij68tsZgQxeFKfTafGEKrkb4hP7U7LWkTLG/Dynux+RWPe4eg9R71m9/ZSLUMbGzCjI8wLHsrLwMTuQzn3ZOq1KMFZaiS4HrWG6ZuOCedtB1a/mxxoNrpFTY3w7CKJdhE+sMFj8wr3V7LsM0dAJOJtJQ01Vs8tdpz7fPBl9dvNsBoTP+u/tpvKGn8FFK27FUZ/o/iCSA+kzQhK270IaNjRLbTu3mP1DEoPP7PbEfjBCYdctr0lXmVeqgMMNEE1/wIt/JrTABh65+whkwMBe6dvaqE3dUPc6suZuo10U7ZuiyO6jvqkYzq3YBCtXNpsEryNcYzGhR1hvlSmdChfDYYnehcydWkxzmXiYLaAeI5dBw6YPm8MIXVnBUIzDH81wu5KHLE5R0s9RfLOdLGBvOWKX3odpicHCtwj3oDVqSUasFLttBB0gLWkVozzL6wnPWikZ/UokRE2AZyigZlzHw4U+WcIKgTmz6cDQ62VOUmXHRfvHbqEPlkUyDAKSREqBGdChaqyxzWfAZPzSl/hXrovlYr3bjDE1O7PE4Q2uWwmC18QEWnAM4j2iz2D3udbyhHSS5Sj5bleyvsXiteuOKdG+CBvr4qDQx7EacXxKUBotODFcPS1HO5qvhJQQhBzlhlZxqp0ElCoy7b2D/nit5iXSnWP5CBKIhvpAy4tK02kOHUraO"
`endif