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
 
module eth_f_400g_lfrf_logic
#(
    parameter ADDR_WIDTH = 14
)
(
    // Clock and Reset
     input   wire                                i_reconfig_clk, 
     input   wire                                i_reconfig_reset,
	  input    wire                             i_src_rx_operational,
	 input   wire                               i_cdr_locked, 
	 input   wire                                i_local_fault,   
	 input   wire                                i_remote_fault, 
	 input   wire                                i_src_graceful_term_req, 
	 input   wire    [8:0]                       i_tx_pause_en_copy_reg,  
     input   wire    [8:0]                       i_tx_pause_request_copy_reg,
	 input   wire    [3:0]                       i_link_fault_config_copy_reg, 
	 output  reg								 o_stop_ready_req, 
	 input   wire								 i_stop_ready_ack, 
	 output  reg                                o_start_reset_seq,
	 output  reg								 o_start_ready_req, 
	 input   wire								 i_start_ready_ack, 
	 input   wire                                i_rx_pcs_fully_aligned,
	 input   wire                                i_rx_pcs_ready,
	 input   wire  							i_disable_400g_lfs_wa,
	 input   wire  							i_avmm1_busy,
	 output  reg                        o_wa_in_progress,
	 output  reg                        o_en_lf_hip,
 
	// XCVR Reconfig Interface - from FTILE ADME MODULE
    input   wire                     			i_reconfig_write,
    input   wire    [3:0]            			i_reconfig_byteenable,
    input   wire                     			i_reconfig_read,
    input   wire    [ADDR_WIDTH-1:0]            i_reconfig_addr,
    input   wire    [31:0]           			i_reconfig_writedata,
    output  wire    [31:0]            			o_reconfig_readdata,
    output  wire                   				o_reconfig_readdata_valid,
    output  wire                   				o_reconfig_waitrequest,
 
    // XCVR Combined Reconfig Interface AVMM SLAVE from Transceiver 0 trhough 7
    output  wire                  		o_rcfg_write,
    output  wire    [3:0]         		o_rcfg_byteenable,
    output  wire        				o_rcfg_read,
    output  wire    [ADDR_WIDTH-1:0]    o_rcfg_addr,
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

logic 					local_fault_sync;
logic 					remote_fault_sync;
logic 					cdr_locked_sync;
logic                   stop_ready_req;
logic                   start_ready_req;
logic                   timer_100cyc_sync;
 
logic                   rst_int;
logic [3:0]             link_fault_reg;
logic [15:0]            link_fault_addr;
logic [3:0]             tx_pause_en_reg;
logic [15:0]            tx_pause_en_addr;
logic [15:0]            tx_pause_request_addr;
logic                   en_lf_csr; 
logic 						wa_in_progress;
logic                   start_reset_seq;
logic                   start_ready_ack;
(* preserve_syn_only *) logic en_lf_hip;

enum logic [4:0] {st_idle,st_wait_faults,st_dis_pause_en_wr22C,st_dis_pause_en_avmm_chk_wr22C,st_dis_pause_req_wr230,st_dis_pause_req_avmm_chk_wr230,st_tx_ready_stop_req,  
				   st_en_lf_write_200_1, st_en_lf_avmm_chk_wr200_1,st_start_reset, st_wait_status,st_rf_0,st_en_lf_write_200_0,st_en_lf_avmm_chk_wr200_0,st_pause_en_wr22C, st_pause_en_avmm_chk_wr22C,
                  st_pause_req_wr230, st_pause_req_avmm_chk_wr230,st_start_tx_ready} cur_st, nxt_st;
  
assign rst_int = i_reconfig_reset ;
 
 
assign link_fault_addr          = 'h5200 ;
assign tx_pause_en_addr         = 'h522C ;
assign tx_pause_request_addr    = 'h5230 ;

assign en_lf_csr = i_link_fault_config_copy_reg[0];						
assign avmm_byteen              = 4'b1111;


    eth_f_xcvr_resync_std #(
        .SYNC_CHAIN_LENGTH  (3),
        .WIDTH              (1),
        .INIT_VALUE         (0)
    ) local_fault_synchro (
        .clk                (i_reconfig_clk),
        .reset              (1'b0),
        .d                  (i_local_fault),
        .q                  (local_fault_sync)
    ); 
	 
    eth_f_xcvr_resync_std #(
        .SYNC_CHAIN_LENGTH  (3),
        .WIDTH              (1),
        .INIT_VALUE         (0)
    ) remote_fault_synchro (
        .clk                (i_reconfig_clk),
        .reset              (1'b0),
        .d                  (i_remote_fault),
        .q                  (remote_fault_sync)
    ); 	 

    eth_f_xcvr_resync_std #(
        .SYNC_CHAIN_LENGTH  (3),
        .WIDTH              (1),
        .INIT_VALUE         (0)
    ) cdr_locked_synchro (
        .clk                (i_reconfig_clk),
        .reset              (1'b0),
        .d                  (i_cdr_locked),
        .q                  (cdr_locked_sync)
    ); 	 
	 
    eth_f_xcvr_resync_std #(
        .SYNC_CHAIN_LENGTH  (3),
        .WIDTH              (1),
        .INIT_VALUE         (0)
    ) timer_100cyc_synchro (
        .clk                (i_reconfig_clk),
        .reset              (1'b0),
        .d                  (i_stop_ready_ack),
        .q                  (timer_100cyc_sync)
    ); 	 

    eth_f_xcvr_resync_std #(
        .SYNC_CHAIN_LENGTH  (3),
        .WIDTH              (1),
        .INIT_VALUE         (0)
    ) start_ready_ack_synchro (
        .clk                (i_reconfig_clk),
        .reset              (1'b0),
        .d                  (i_start_ready_ack),
        .q                  (start_ready_ack)
    );	 

//////////////////////Control Logic
 
always_ff @(posedge i_reconfig_clk) begin//state register
if (rst_int ) cur_st <= st_idle;
else cur_st <= nxt_st;
end
 
//st_idle,st_wait_faults,st_dis_pause_en_wr22C, st_dis_pause_en_avmm_chk_wr22C,st_dis_pause_req_wr230, st_dis_pause_req_avmm_chk_wr230,st_tx_ready_stop_req,  
//st_en_lf_write_200_1, st_en_lf_avmm_chk_wr200_1,st_start_reset, st_wait_status,st_en_lf_write_200_0,st_en_lf_avmm_chk_wr200_0,st_pause_en_wr22C, st_pause_en_avmm_chk_wr22C,
//st_pause_req_wr230, st_pause_req_avmm_chk_wr230, st_rf_0,st_start_tx_ready
										
always_comb begin// next state decoder
nxt_st = st_idle;
case (cur_st)


st_idle         				            :  nxt_st = st_wait_faults;

st_wait_faults 				            :	if (i_disable_400g_lfs_wa == 1'b1 || i_avmm1_busy == 1'b1) begin nxt_st = st_wait_faults; end
														else if ((i_src_graceful_term_req == 1'b1 || cdr_locked_sync== 1'b0 || local_fault_sync == 1'b1 || remote_fault_sync == 1'b1) && en_lf_csr == 1'b1) begin nxt_st = st_dis_pause_en_wr22C;
										    end else begin nxt_st = st_wait_faults; end 

st_dis_pause_en_wr22C                   :  if (avmm_waitrequest==1'b0) begin nxt_st = st_dis_pause_en_avmm_chk_wr22C;
										   end else begin nxt_st = st_dis_pause_en_wr22C; end

st_dis_pause_en_avmm_chk_wr22C          :  if (avmm_waitrequest== 1'b1) begin nxt_st = st_dis_pause_req_wr230;
										   end else begin nxt_st = st_dis_pause_en_avmm_chk_wr22C; end

st_dis_pause_req_wr230                  :  if (avmm_waitrequest== 1'b0) begin nxt_st = st_dis_pause_req_avmm_chk_wr230;
										   end else begin nxt_st = st_dis_pause_req_wr230; end

st_dis_pause_req_avmm_chk_wr230		    :  if (avmm_waitrequest== 1'b1) begin nxt_st = st_tx_ready_stop_req;
										   end else begin nxt_st = st_dis_pause_req_avmm_chk_wr230; end	

st_tx_ready_stop_req                    :	if (timer_100cyc_sync == 1'b1) begin nxt_st = st_en_lf_write_200_1; end
														else begin nxt_st = st_tx_ready_stop_req;
										            end														

st_en_lf_write_200_1                    : if (avmm_waitrequest== 1'b0) begin nxt_st = st_en_lf_avmm_chk_wr200_1;
										  end else begin nxt_st = st_en_lf_write_200_1; end

st_en_lf_avmm_chk_wr200_1               :  if (avmm_waitrequest== 1'b1) begin nxt_st = st_start_reset;
										   end else begin nxt_st = st_en_lf_avmm_chk_wr200_1; end

st_start_reset                    :  //if (i_src_rx_operational== 0) begin nxt_st = st_en_lf_write_200_1; end
                                     //else 
												 if(i_rx_pcs_fully_aligned == 1'b1 && i_rx_pcs_ready == 1'b1 && remote_fault_sync == 1'b1) begin nxt_st = st_rf_0; end
										       else begin nxt_st = st_wait_status; end												
											
											
st_wait_status							:  if (i_rx_pcs_fully_aligned == 1'b1 && i_rx_pcs_ready == 1'b1 && local_fault_sync == 1'b0) begin nxt_st = st_en_lf_write_200_0;
										   end else if (i_src_graceful_term_req == 1'b1) begin nxt_st = st_start_reset;
											end else begin nxt_st = st_wait_status; end
											
st_rf_0                           :  if (remote_fault_sync == 1'b0) begin nxt_st = st_en_lf_write_200_0;
										   end else begin nxt_st = st_rf_0; end

st_en_lf_write_200_0					:  if (avmm_waitrequest== 1'b0) begin nxt_st = st_en_lf_avmm_chk_wr200_0;
										   end else begin nxt_st = st_en_lf_write_200_0; end

st_en_lf_avmm_chk_wr200_0				:  if (avmm_waitrequest== 1'b1) begin nxt_st = st_pause_en_wr22C;
										   end else begin nxt_st = st_en_lf_avmm_chk_wr200_0; end
											
st_pause_en_wr22C						:  if (avmm_waitrequest== 1'b0) begin nxt_st = st_pause_en_avmm_chk_wr22C;
										   end else begin nxt_st = st_pause_en_wr22C; end

st_pause_en_avmm_chk_wr22C				:  if (avmm_waitrequest==1'b1) begin nxt_st = st_pause_req_wr230;
										   end else begin nxt_st = st_pause_en_avmm_chk_wr22C; end

st_pause_req_wr230						:  if (avmm_waitrequest== 1'b0) begin nxt_st = st_pause_req_avmm_chk_wr230;
										   end else begin nxt_st = st_pause_req_wr230; end

st_pause_req_avmm_chk_wr230			    :  if (avmm_waitrequest== 1'b1) begin nxt_st = st_start_tx_ready;
										   end else begin nxt_st = st_pause_req_avmm_chk_wr230; end
											
st_start_tx_ready						:  if (start_ready_ack== 1'b1) begin nxt_st = st_wait_faults;
										   end else begin nxt_st = st_start_tx_ready; end  							
																																															 		
endcase
end
 
//st_idle,st_wait_faults,st_dis_pause_en_wr22C, st_dis_pause_en_avmm_chk_wr22C,st_dis_pause_req_wr230, st_dis_pause_req_avmm_chk_wr230,st_tx_ready_stop_req,  
//st_en_lf_write_200_1, st_en_lf_avmm_chk_wr200_1,st_start_reset, st_wait_status,st_rf_0,st_en_lf_write_200_0,st_en_lf_avmm_chk_wr200_0,st_pause_en_wr22C, st_pause_en_avmm_chk_wr22C,
//st_pause_req_wr230, st_pause_req_avmm_chk_wr230,st_start_tx_ready

always_comb begin// output decoder
		    n_avmm_addr = '0;
            n_avmm_rd = '0;
		    n_avmm_wr = '0;
		    n_avmm_wrdata = '0;
            stop_ready_req = 1'b0;
            start_ready_req = 1'b0;
				wa_in_progress = 1'd0;
				
													 start_reset_seq = 1'd0;
													 en_lf_hip = 1'b0;

case (cur_st)

st_idle                              :   begin 
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 start_reset_seq = 1'd0;
                                        end
                                        
st_wait_faults                      :   begin 
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 start_reset_seq = 1'd0;
                                        end

st_dis_pause_en_wr22C               :   begin
			                            n_avmm_addr = tx_pause_en_addr[15:2];
                                        n_avmm_wr = 1'b1;
                                        n_avmm_wrdata = '0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                        end
                                        
st_dis_pause_en_avmm_chk_wr22C      :   begin	
                                        n_avmm_wr = 1'b0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
					                    end

st_dis_pause_req_wr230              :   begin
			                            n_avmm_addr = tx_pause_request_addr[15:2];
                                        n_avmm_wr = 1'b1;
                                        n_avmm_wrdata = '0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                        end    

st_dis_pause_req_avmm_chk_wr230     :   begin	
                                        n_avmm_wr = 1'b0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
					                    end
st_tx_ready_stop_req                :   begin 
                                        stop_ready_req = 1'b1;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                        end
													 

													 
st_en_lf_write_200_1                :   begin
			                            n_avmm_addr = link_fault_addr[15:2];
                                        n_avmm_wr = 1'b1;
                                        n_avmm_wrdata ={28'd0,i_link_fault_config_copy_reg[3:0]} ;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
													 en_lf_hip = 1'b0;
                                        end

st_en_lf_avmm_chk_wr200_1           :   begin	
                                        n_avmm_wr = 1'b0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
													 en_lf_hip = 1'b1;
					                         end		
											  
st_start_reset                       :   begin 
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd1;
                                        end											  
													 
st_wait_status                      :   begin 
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                                     en_lf_hip = 1'b1;
                                        end
													 
st_rf_0										:   begin 
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                                     en_lf_hip = 1'b1;
                                        end			 

st_en_lf_write_200_0                :   begin
			                            n_avmm_addr = link_fault_addr[15:2];
                                        n_avmm_wr = 1'b1;
                                        n_avmm_wrdata = {28'd0,i_link_fault_config_copy_reg[1:1],1'd0};
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                                     en_lf_hip = 1'b1;
                                        end

st_en_lf_avmm_chk_wr200_0           :   begin	
                                        n_avmm_wr = 1'b0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                                     en_lf_hip = 1'b0;
					                    end
                             
st_pause_en_wr22C                   :   begin
			                            n_avmm_addr = tx_pause_en_addr[15:2];
                                        n_avmm_wr = 1'b1;
                                        n_avmm_wrdata = {23'd0,i_tx_pause_en_copy_reg};
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                        end

st_pause_en_avmm_chk_wr22C          :   begin	
                                        n_avmm_wr = 1'b0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
					                    end

st_pause_req_wr230                  :   begin
			                            n_avmm_addr = tx_pause_en_addr[15:2];
                                        n_avmm_wr = 1'b1;
                                        n_avmm_wrdata = {23'd0,i_tx_pause_request_copy_reg};
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
                                        end

st_pause_req_avmm_chk_wr230         :   begin	
                                        n_avmm_wr = 1'b0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b0;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
					                    end
                                        
st_start_tx_ready                   :   begin	
                                        n_avmm_wr = 1'b0;
                                        stop_ready_req = 1'b0;
                                        start_ready_req = 1'b1;
													 wa_in_progress = 1'd1;
													 start_reset_seq = 1'd0;
					                    end

endcase
end

always @ (posedge i_reconfig_clk) begin
if (rst_int  ) begin
   o_stop_ready_req     <= 1'b0;
   o_start_ready_req    <= 1'b0;
	o_wa_in_progress <= 1'd0;
	o_start_reset_seq <= 1'd0;
	o_en_lf_hip <= 1'd0;
end else begin
   o_stop_ready_req     <= stop_ready_req;
   o_start_ready_req    <= start_ready_req;
	o_wa_in_progress <= wa_in_progress;
	o_start_reset_seq <= start_reset_seq;
	o_en_lf_hip <= en_lf_hip;
	end
end

/////FSM output registers
always_ff @(posedge i_reconfig_clk) begin
if (rst_int ) begin
	avmm_addr   <= 'h0;
    avmm_rd     <= 'b0 ;
	avmm_wr     <= 'b0; 
	avmm_wrdata <= 'h0;
	end else begin
	avmm_addr   <= n_avmm_addr;
	avmm_wrdata <= n_avmm_wrdata;
	if (avmm_waitrequest == 1'b0) begin
	 avmm_rd    <= 'b0 ;
	avmm_wr     <= 'b0; 
	end else begin
	avmm_rd     <= n_avmm_rd ;
	avmm_wr     <= n_avmm_wr; 
	end
	end
end
 
////////ARBITER logic between CWBIN avmm and user AVMM1
         eth_f_rcfg_arb #(
            .TOTAL_MASTERS  (2), // Reuse arbiter from alt_xcvr_avmm_arb.sv 
            .CHANNELS       (1),
            .ADDRESS_WIDTH  (14),
            .DATA_WIDTH     (32)
        ) arb_avmm1_cwbin (
 
            // Basic AVMM inputs
            .ini_clk            (i_reconfig_clk),
            .ini_reset          (1'b0),
 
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
    assign  avmm_readdata               =   i_rcfg_readdata;
   	 
 
endmodule
 
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "VkZYR0XFOa8aD0fwxj/ERa21vYlJAZ9BXVOgVMWJi8I8btBfk9I6artcMZCwumun7FZDMm63AFXV8hVwqNwMplIP4nIVOxvJcPemz3oP2qHNmfdY4/jh0dNMnfNxzdl3HGI4HZdOASLg3/rpDaVvdbK2WNg8/1YAotb/KSFMiSODKgPu0prDoERx9Z8ZPCGv9OiNv0zZtlU73wHvyi/PMHUJkwXQO5ST/CpYgRqXkkWGW1G4fkwtKipqQJg3J8UfJbN6LhZk2hD/gcnWm//1MjaK4jBBjGUXSX3mjJOdcUNhzjUmkdu4Jpif0vkqJASmkgtgI4Y8oNyHu2Qp9cDT+MyiVMsNWpEiD7WFvpaxAfNXUf/idTWvlM+g+VUOKbUDVhwL+Z3yBeaH66/2e3l5xYGxkByuGwJyUZugeIDDviI3nz2VMHP5kKGc+ubPGHZFVCLRa10rU4xQtujK/kYKM/dif0IMuJ7pYODfIT3JxjscQXuoYa+6lzdQOizb17iI9W0H6p5NjKaN3563S68pYfWFNUognPd+jKZ49J1FQGyxh1BvSg2dTtUbTZsD3EvU1/SdP/LoO8xJWku7/+WOxLWtt7pzHNXGcqvL7AJzsomXNe1rndP9+GYkMReB669WvVeqtJHAckBdJRoHw/34+Mq5a7FeF8i6oWWWS1khnUeKLGBHbMO24VQhB0YElCAqwnxGqmL1+81XlmhG2ugenSxLIkt4dqMIV1pwdPEvVYSvEBjaZGTNR7U8e2TFjM10V35ZnFmCHpDoCbbT/Nhu5WLVCsa7AFKzAHVLlfNMjuW5wZLNVFTCODy3Qzlq0pepo2yAeXm1WLl1e/rnwqctU6cYBGCZWS/mQnaf9kx0TMMl8MQXlLdzcSVGImZGLvLkUB10HK+gxAFpQyDmXRKW2O42bcHmePCTqqI5Lj74fcYegoewoRP3rN7fNfVEbqW3XqlQ0miPYGLdgzSTYaF+r0i51oBa1Zg2NyRwcG+/e1+aOVpBExmR7ZfLUgYEigKf"
`endif