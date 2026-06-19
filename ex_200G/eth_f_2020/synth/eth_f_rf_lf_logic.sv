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


`timescale 1ps/1ps
 
module eth_f_rf_lf_logic
#(
    parameter ADDR_WIDTH = 14
)
(
    // Clock and Reset
    input   wire                                i_reconfig_clk, 
    input   wire                                i_reconfig_reset,
	input   wire    [2:0]                       i_ehip_rate, //  10G-0,25G-1, 40G-2,50G-3,100G-4,200G-5,400G-6;
	input   wire                                i_local_fault, //  
	output reg                                  o_rf_in_progress,
 
	 
	
	// XCVR Reconfig Interface - from FTILE ADME MODULE
    input   wire                     			i_reconfig_write,
    input   wire    [3:0]            			i_reconfig_byteenable,
    input   wire                     			i_reconfig_read,
    input   wire    [ADDR_WIDTH-1:0]         i_reconfig_addr,
    input   wire    [31:0]           			i_reconfig_writedata,
    output  wire    [31:0]            			o_reconfig_readdata,
    output  wire                   				o_reconfig_readdata_valid,
    output  wire                   				o_reconfig_waitrequest,
 
    // XCVR Combined Reconfig Interface AVMM SLAVE from Transceiver 0 trhough 7
    output  wire                  		o_rcfg_write,
    output  wire    [3:0]         		o_rcfg_byteenable,
    output  wire        					o_rcfg_read,
    output  wire    [ADDR_WIDTH-1:0]   o_rcfg_addr,
    output  wire    [31:0]           	o_rcfg_writedata,
    input   wire    [31:0]           	i_rcfg_readdata,
    input   wire                  		i_rcfg_readdata_valid,
    input   wire                  		i_rcfg_waitrequest	
 
);
 

///internal avmm1 bus for reading the rsfec registers
logic                  	avmm_wr,n_avmm_wr;
logic [3:0]            	avmm_byteen;
logic                  	avmm_rd,n_avmm_rd;
logic [ADDR_WIDTH-1:0]  avmm_addr,n_avmm_addr;
logic [31:0]           	avmm_wrdata,n_avmm_wrdata;
logic                	avmm_waitrequest;
logic                	avmm_rdata_valid;
logic [31:0]            avmm_readdata;
logic 			i_local_fault_sync;
logic                   local_fault_sig1;
logic 			local_fault_sig2;
logic                   rf_in_progress;
 
logic rst_int;
logic [3:0] link_fault_reg;
logic [15:0]  link_fault_addr;
logic set_rf;
 
enum logic [3:0] {idle, read1_200,wait1_200, avmm_chk1_rd200,chk_lf_bit, write_200_1, avmm_chk_wr200_1, wait_lf_0, read2_200,wait2_200, avmm_chk2_rd200,write_200_0,avmm_chk_wr200_0} cur_st, nxt_st;
  
assign rst_int = i_reconfig_reset ;
 
 
assign link_fault_addr = (i_ehip_rate == 1 || i_ehip_rate == 0)  ? 'h1200 : (i_ehip_rate == 3) ? 'h2200 : ((i_ehip_rate == 4) || (i_ehip_rate == 2)) ? 'h3200 :(i_ehip_rate == 5) ? 'h4200 :(i_ehip_rate == 6) ? 'h5200 : 'h1200;
						
assign avmm_byteen = 4'b1111;


    eth_f_xcvr_resync_std #(
        .SYNC_CHAIN_LENGTH  (3),
        .WIDTH              (1),
        .INIT_VALUE         (0)
    ) local_fault_sync (
        .clk                (i_reconfig_clk),
        .reset              (1'b0),
        .d                  (i_local_fault),
        .q                  (i_local_fault_sync)
    ); 

/////////////////rising edge detector 
always_ff @(posedge i_reconfig_clk) begin//state register
	if (rst_int ) begin
		local_fault_sig1 <= 0;
		local_fault_sig2 <= 0;
	end
	else begin
		local_fault_sig1 <= i_local_fault_sync;
		local_fault_sig2 <= i_local_fault_sync & ~local_fault_sig1;
	end

end

 
//////////////////////Control Logic
 
always_ff @(posedge i_reconfig_clk) begin//state register
if (rst_int ) cur_st <= idle;
else cur_st <= nxt_st;
end
 

always_comb begin// next state decoder
nxt_st = idle;
case (cur_st)
idle 				:	 if (avmm_waitrequest== 1 & local_fault_sig2 == 1) begin nxt_st = read1_200;
					    end else begin nxt_st = idle; end
						 
read1_200 		: 	 if (avmm_waitrequest== 1) begin nxt_st = wait1_200;
					    end else begin nxt_st = read1_200; end
						 
wait1_200 		: 	 if (avmm_waitrequest== 0) begin nxt_st = avmm_chk1_rd200;
					    end else begin nxt_st = wait1_200; end
						 
avmm_chk1_rd200 	: 	 if (avmm_waitrequest== 1 ) begin nxt_st = chk_lf_bit;
					    end else begin nxt_st = avmm_chk1_rd200;	end

chk_lf_bit       	: 	 if (set_rf==1) begin nxt_st = write_200_1;
					    end else begin nxt_st = idle;	end
						 
write_200_1 		:   if (avmm_waitrequest== 0) begin nxt_st = avmm_chk_wr200_1;
					    end else begin nxt_st = write_200_1; end
						 
avmm_chk_wr200_1         :   if (avmm_waitrequest== 1 ) begin nxt_st = wait_lf_0;
                             end else begin nxt_st = avmm_chk_wr200_1; end
						 
wait_lf_0 		:   if (i_local_fault_sync== 0) begin nxt_st = read2_200;
                               end else begin nxt_st = wait_lf_0; end 
						 
read2_200               :   if (avmm_waitrequest == 1) begin nxt_st = wait2_200;
					    end else begin nxt_st = read2_200; end		
				
wait2_200 		: 	 if (avmm_waitrequest== 0) begin nxt_st = avmm_chk2_rd200;
					    end else begin nxt_st = wait2_200; end
						 
avmm_chk2_rd200 	: 	 if (avmm_waitrequest== 1) begin nxt_st = write_200_0;
					    end else begin nxt_st = avmm_chk2_rd200;	end
						 
write_200_0 		:   if (avmm_waitrequest== 0) begin nxt_st = avmm_chk_wr200_0;
					    end else begin nxt_st = write_200_0; end
						 
avmm_chk_wr200_0 :   if (avmm_waitrequest== 1 ) begin nxt_st = idle;
                    end else begin nxt_st = avmm_chk_wr200_0; end			
						 		
endcase
end
 

always_comb begin// output decoder
		 n_avmm_addr = '0;
                 n_avmm_rd = '0;
		 n_avmm_wr = '0;
		 n_avmm_wrdata = '0;
         rf_in_progress = 1'b0;
case (cur_st)
idle 		    :   begin rf_in_progress = 1'b0; end
 
read1_200       :   begin
			n_avmm_addr = link_fault_addr[15:2];
                        n_avmm_rd = 1'b1;
                        rf_in_progress = 1'b0;
			        end
						 
wait1_200 		: 	     begin  
                         n_avmm_addr = link_fault_addr[15:2];
                         n_avmm_rd = 1'b1;
                         rf_in_progress = 1'b0;
					end 
						 
avmm_chk1_rd200 	:  begin rf_in_progress = 1'b0; end

chk_lf_bit       	:  begin rf_in_progress = 1'b0; end
						 
write_200_1 		:    begin
					         n_avmm_addr = link_fault_addr[15:2];
                        n_avmm_wr = 1'b1;
					    n_avmm_wrdata = {1'b1,link_fault_reg[2:0]};
                        //if (i_ehip_rate != 3'h1 || i_ehip_rate != 3'h0) begin
                        if (i_ehip_rate == 3'h2 || i_ehip_rate == 3'h4) begin //assert only for 40G and 100g
					    rf_in_progress = 1'b1;
                        end else begin
                        rf_in_progress = 1'b0;
                        end 

					    end
						 
avmm_chk_wr200_1 :     begin	
                        n_avmm_wr = 1'b0;
                          if (i_ehip_rate == 3'h2 || i_ehip_rate == 3'h4) begin //assert only for 40G and 100g
					      rf_in_progress = 1'b1;
                          end else begin
                          rf_in_progress = 1'b0;
                          end 
					   end
						 
wait_lf_0 		    :  begin rf_in_progress = 1'b0; end
						 
read2_200 :            begin
								n_avmm_addr = link_fault_addr[15:2];
                        n_avmm_rd = 1'b1;
                        rf_in_progress = 1'b0;
					   end		 
						 
wait2_200 		: 	     begin  
                         n_avmm_addr = link_fault_addr[15:2];
                         n_avmm_rd = 1'b1;
                         rf_in_progress = 1'b0;
						 end
						 
avmm_chk2_rd200 	: begin rf_in_progress = 1'b0; end
						 
write_200_0 		:  begin
					      n_avmm_addr = link_fault_addr[15:2];
                          n_avmm_wr = 1'b1;
						  n_avmm_wrdata = {1'b0,link_fault_reg[2:0]};
                          if (i_ehip_rate == 3'h2 || i_ehip_rate == 3'h4) begin //assert for other than 40G and 100g
					      rf_in_progress = 1'b0;
                          end else begin
                          rf_in_progress = 1'b1;
                          end 
                          end
						 
avmm_chk_wr200_0 		:     begin	
                        	      n_avmm_wr = 1'b0;
                          if (i_ehip_rate == 3'h2 || i_ehip_rate == 3'h4) begin //assert for other than 40G and 100g
					      rf_in_progress = 1'b0;
                          end else begin
                          rf_in_progress = 1'b1;
                          end 

				      end
endcase
end

always @ (posedge i_reconfig_clk) begin
if (rst_int  ) begin
   o_rf_in_progress <= 1'b0;
end else begin
   o_rf_in_progress <= rf_in_progress;
	end
end

 
/////FSM output registers
always_ff @(posedge i_reconfig_clk) begin
if (rst_int ) begin
	avmm_addr <= 'h0;
   avmm_rd <= 'b0 ;
	avmm_wr <= 'b0; 
	avmm_wrdata <= 'h0;
	end else begin
	avmm_addr <= n_avmm_addr;
	avmm_wrdata <= n_avmm_wrdata;
	if (avmm_waitrequest == 0) begin
	 avmm_rd <= 'b0 ;
	avmm_wr <= 'b0; 
	end else begin
	avmm_rd <= n_avmm_rd ;
	avmm_wr <= n_avmm_wr; 
	end
	end
end
 
 
always @ (posedge i_reconfig_clk) begin
if (rst_int  ) begin
   link_fault_reg[3:0] <= 'h0;
end else if (o_rcfg_addr == link_fault_addr[15:2] & avmm_rdata_valid== 1) begin
	link_fault_reg[3:0] <= avmm_readdata[3:0];
	end
end


assign set_rf = ~link_fault_reg[2] & ~link_fault_reg[1] & link_fault_reg[0];
 
////////ARBITER logic between CWBIN avmm and user AVMM1
         eth_f_rcfg_arb #(
            .TOTAL_MASTERS  (2), // Reuse arbiter from alt_xcvr_avmm_arb.sv 
            .CHANNELS       (1),
            .ADDRESS_WIDTH  (14),
            .DATA_WIDTH     (32)
        ) arb_avmm1_cwbin (
 
            // Basic AVMM inputs
            .ini_clk            (i_reconfig_clk),
            .ini_reset          (i_reconfig_reset),
 
            // USER and JTAG EHIP Reconfig
            .ini_read           ({i_reconfig_read, avmm_rd}),
            .ini_write          ({i_reconfig_write, avmm_wr}),
            .ini_address        ({i_reconfig_addr, avmm_addr}),
            .ini_byteenable     ({i_reconfig_byteenable,avmm_byteen}),
            .ini_writedata      ({i_reconfig_writedata, avmm_wrdata}),
            .ini_read_write     ({(i_reconfig_read || i_reconfig_write), (avmm_rd || avmm_wr)}),
            .ini_waitrequest    ({o_reconfig_waitrequest, avmm_waitrequest}),
            .ini_readdatavalid  ({o_reconfig_readdata_valid, avmm_rdata_valid}),
 
            // Combined EHIP Reconfig
            .avmm_read          (o_rcfg_read),
            .avmm_write         (o_rcfg_write),
            .avmm_address       (o_rcfg_addr),
            .avmm_byteenable    (o_rcfg_byteenable),
            .avmm_writedata     (o_rcfg_writedata),
            .avmm_readdatavalid (i_rcfg_readdata_valid),
            .avmm_waitrequest   (i_rcfg_waitrequest)
        );
 
 
    assign  o_reconfig_readdata         =   i_rcfg_readdata;
    assign  avmm_readdata                 =   i_rcfg_readdata;
   	 
 
endmodule
 
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqzPynbjStb91Fuug6kSU2Ts0YUNBHGEkn6CmE7f9surXWy61JDe716Qn4vbDYC7C7dVIuB27ij9vHY4TMvqlROeIq1sCjam+g5c8fv09p7DN6XgaelJ9kfe6tS2iP0+vuec2I2LBn8OsOwh0prY5nUFaCQkShWRl9dXiueWRlTFhkCB1o8HJMMcKr42utb8SdrgdTNMRTHH6LhU6Q3hzK42V66sQM3g/PDK1OUvO96/uARyWUm09950ghn8eByhhlYjlE4sR0W1xtUra5YGwDvUNG+d8/cQtSlCV3h8bjb4y1GpW+IdGKzDbKtyz45k3RvNl5rzqj4jto0Rnvdtl0EDt764jl8lQt7Kxv4jETvyjzTspgFZIL6m+ZKYZ2sVr1hghsKH+tIedxttW6pivG/ec8nazoMq8JvGpKlcAAiflmTJgVQs6//IXcLtBC7YO5DTVb9+Gk4lLGRKQZbhqBc36oofFMb7nX7wtqCFxOmQqrbxkMn4QVLTCRWKipt/CN8WyI03c9bSfTXEKQuH6NK+LZsNPeKajZaofinYN9Gee853XrveyJ5HuJMN4qr09jgFATPZkaCmUNI2uFrukVNPUExLWEGsbUdaxYgypvpce/dF3m0tjsm1TyBLQxOS+e/EfwzgoBYcozfLlhtgj1uVh0SrTSZgddBOWr83XroXtrrgmLqNU9LoasxU+uQb9x5JgAeJKTMLgORVnPNNzEjkoc2Op2pAkQcQeslwsuDXlspM5/62vUtwilQBeyJZY3hi/T2s4kQkC07Bl8AzotLp"
`endif