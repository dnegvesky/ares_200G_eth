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




//clock and the valid used for the pause quanta counter
//error packets - CRC, Length, max size

module eth_f_rx_sfc_pfc # (

    parameter EHIP_RATE       = 6,
    parameter PTP_DATA_WIDTH  = 1, 
    parameter AIB_LANES       = 1,
    parameter AIB_WIDTH       = $clog2(AIB_LANES)
) (

input wire                         clk_i,
input wire                         srst_n_i,

input wire  [AIB_LANES-1:0]        rx_mac_inframe,
input wire                         rx_mac_valid,
input wire  [AIB_LANES-1:0][2:0]   rx_mac_status,
input wire  [AIB_LANES-1:0]        rx_mac_fcs_error,
input wire  [AIB_LANES-1:0][63:0]  rx_mac_data_in,   
input wire  [AIB_LANES-1:0][2:0]   rx_mac_empty,
input wire  [AIB_LANES-1:0][1:0]   rx_mac_error,
input wire  [PTP_DATA_WIDTH-1:0]   rx_mac_ptp_data,
input wire                         forward_user_rx_pause,
input wire  [47:0]                 mac_rxpause_daddr,                
input wire                         preamble_enable,    //preamble             
input wire                         enable_sfc, 
input wire  [7:0]                  enable_pfc, 
input wire                         i_rx_cadence, 

output wire  [AIB_LANES-1:0]       o_rx_mac_inframe,
output wire                        o_rx_mac_valid,
output wire  [AIB_LANES-1:0][2:0]  o_rx_mac_status,
output wire  [AIB_LANES-1:0]       o_rx_mac_fcs_error,
output wire  [AIB_LANES-1:0][63:0] o_rx_data_out,   
output wire  [AIB_LANES-1:0][2:0]  o_rx_mac_empty,
output wire  [AIB_LANES-1:0][1:0]  o_rx_mac_error,
output wire  [PTP_DATA_WIDTH-1:0]  o_rx_mac_ptp_data,

output logic [7:0]                 o_rx_pfc,
output logic                       o_rx_pause,
output logic [15:0]                o_sfc_quanta,
output logic                       o_sfc_valid
     
);
      
//=========================================================================================      
  logic [AIB_LANES-1:0]        rx_mac_sop, rx_mac_eop;

	logic												 rx_mac_valid_reg1;
  logic [AIB_LANES-1:0]        rx_mac_sop_reg1;
  logic [AIB_LANES-1:0]        rx_mac_eop_reg1;
  logic [AIB_LANES-1:0]        rx_mac_inframe_reg1;
	logic [AIB_LANES-1:0][63:0]  rx_mac_data_in_reg1;   
	logic [AIB_LANES-1:0][2:0]   rx_mac_status_reg1;
	logic [AIB_LANES-1:0]        rx_mac_fcs_error_reg1;
	logic [AIB_LANES-1:0][2:0]   rx_mac_empty_reg1;
	logic [AIB_LANES-1:0][1:0]   rx_mac_error_reg1;
  logic [PTP_DATA_WIDTH-1:0]   rx_mac_ptp_data_reg1;

	logic												 rx_mac_valid_reg2;
	logic												 rx_mac_valid_reg3;
	logic												 rx_mac_valid_reg4;
  logic [AIB_LANES-1:0]        rx_mac_sop_reg2;
  logic [AIB_LANES-1:0]        rx_mac_eop_reg2;
  logic [AIB_LANES-1:0]        rx_mac_inframe_reg2;
	logic [AIB_LANES-1:0][63:0]  rx_mac_data_in_reg2;   
	logic [AIB_LANES-1:0][2:0]   rx_mac_status_reg2;
	logic [AIB_LANES-1:0]        rx_mac_fcs_error_reg2;
	logic [AIB_LANES-1:0][2:0]   rx_mac_empty_reg2;
	logic [AIB_LANES-1:0][1:0]   rx_mac_error_reg2;
  logic [PTP_DATA_WIDTH-1:0]   rx_mac_ptp_data_reg2;

  logic [AIB_LANES-1:0]        da_match, da_match_pre;
  logic [AIB_LANES-1:0]        da_match_reg1, da_match_pre_reg1;
  logic [AIB_LANES-1:0]        code_match,code_match_pre;
  logic [AIB_LANES-1:0]        pause_pkt_type,pause_pkt_type_pre;
  logic [AIB_LANES-1:0]        pause_pkt_type_reg1,pause_pkt_type_pre_reg1;
  logic [AIB_LANES-1:0]        pause_frm_detect, pause_frm_detect_pre;
  logic [AIB_LANES-1:0]        pause_frm_detect_reg1, pause_frm_detect_pre_reg1;
  logic [AIB_LANES-1:0]   	   pause_frame_detected_reg1;
  logic [AIB_LANES-1:0]        sop_seg1_reg0, sop_seg2_reg0;
  logic [AIB_LANES-1:0]        pause_quanta_en_reg1, pause_quanta_en_reg2;
  logic [AIB_LANES-1:0]        pause_quanta_en;
  logic [AIB_LANES-1:0]        da_match_code_algiend, da_match_code_algiend_pre;
  logic [2*AIB_LANES-1:0]      pause_frm_detect_align;
  logic [2*AIB_LANES-1:0]      pause_frm_detect_align_pre;
  wire  [AIB_LANES-1:0]        pfc_vec_q2_en;
  wire  [AIB_LANES-1:0]        pfc_q3_q6_en;
  wire  [AIB_LANES-1:0]        pfc_q7_pad_en;
  wire  [AIB_LANES-1:0]        sfc_pkt_type;
  logic [AIB_LANES-1:0]        sfc_pkt_type_reg1;
  wire  [AIB_LANES-1:0]        pfc_pkt_type_n;
  logic [AIB_LANES-1:0]        pfc_pkt_type_reg1_n, pfc_pkt_type_reg2_n;
  wire  [AIB_LANES-1:0]        pfc_pkt_type_seg1_n, pfc_pkt_type_seg2_n;

  //
  logic [47:0]                 mac_rxpause_daddr_reg; 
	logic                        forward_user_rx_pause_reg;
  wire                         enable_sfc_sync;
  wire [7:0]                   enable_pfc_sync;
  logic                        preamble_enable_reg;   //preamble             

  reg  [15:0]                  sfc_quanta_value_r1;
  reg                          sfc_quanta_valid_r1;
  reg  [AIB_WIDTH-1:0]         sfc_quanta_seg_no_r1;
  reg                          sfc_valid_r2;
  reg                          sfc_in_prog_r2;
  reg  [15:0]                  sfc_quanta_r2;
  reg  [15:0]                  sfc_prev_quanta_value_r2;
  reg                          sfc_prev_quanta_valid_r2;
  reg                          sfc_valid_r3;
  reg                          sfc_valid_r4;
  reg   [18:0]                 sfc_quanta_r3;
  reg   [18:0]                 sfc_cntr;

	wire  [AIB_LANES-1:0][63:0]  rx_mac_data_in_seg1;   
	wire  [AIB_LANES-1:0][63:0]  rx_mac_data_in_seg2;   
  reg   [AIB_LANES-1:0]        pfc_vec_q2_en_r1;
  reg   [AIB_LANES-1:0]        pfc_q3_q6_en_r1;
  reg   [AIB_LANES-1:0]        pfc_q7_pad_en_r1;
  reg   [AIB_LANES-1:0]        pfc_pkt_type_r1_n;
  reg   [AIB_LANES-1:0]        pfc_pkt_type_seg1_r1_n;
  reg   [AIB_LANES-1:0]        pfc_pkt_type_seg2_r1_n;
	reg   [AIB_LANES-1:0][63:0]  rx_mac_data_in_seg1_r1;   
	reg   [AIB_LANES-1:0][63:0]  rx_mac_data_in_seg2_r1;   
  reg   [7:0][15:0]            pfc_quanta_value_r1;
  reg   [7:0]                  pfc_quanta_valid_r1;
  reg   [7:0][AIB_WIDTH-1:0]   pfc_quanta_seg_no_r1;
  reg   [AIB_WIDTH-1:0]        pfc_prev_eop_seg_no_r1;
  reg   [7:0]                  pfc_valid_r2;
  reg   [7:0]                  pfc_in_prog_r2;
  reg   [7:0][15:0]            pfc_quanta_r2;
  reg   [AIB_WIDTH-1:0]        pfc_eop_seg_no_r1;
  reg                          pfc_eop_seg_valid_r1;
  reg   [7:0][15:0]            pfc_prev_quanta_value_r2;
  reg   [7:0]                  pfc_prev_quanta_valid_r2;
  reg   [7:0][18:0]            pfc_quanta_r3;
  reg   [7:0]                  pfc_valid_r3;
  reg   [7:0][18:0]            pfc_cntr;
	//
	//After data alignment
  logic                        int_rx_valid;
  logic [AIB_LANES-1:0]        int_rx_sop;
  logic [AIB_LANES-1:0]        int_rx_eop;
  logic [AIB_LANES-1:0]        int_rx_inframe;
  logic [AIB_LANES-1:0][63:0]  int_rx_data;
  logic [AIB_LANES-1:0][2:0]   int_rx_empty;
  logic [AIB_LANES-1:0][1:0]   int_rx_error;
  logic [AIB_LANES-1:0]        int_rx_fcs_error;
  logic [AIB_LANES-1:0][2:0]   int_rx_status;
  logic [PTP_DATA_WIDTH-1:0]   int_rx_ptp_data;
  logic [AIB_LANES-1:0]        int_pause_frm_det;

      
  logic                        int_rx_valid_r1;
  logic [AIB_LANES-1:0]        int_rx_sop_r1;
  logic [AIB_LANES-1:0]        int_rx_eop_r1;
  logic [AIB_LANES-1:0]        int_rx_inframe_r1;
  logic [AIB_LANES-1:0][63:0]  int_rx_data_r1;
  logic [AIB_LANES-1:0][2:0]   int_rx_empty_r1;
  logic [AIB_LANES-1:0][1:0]   int_rx_error_r1;
  logic [AIB_LANES-1:0]        int_rx_fcs_error_r1;
  logic [AIB_LANES-1:0][2:0]   int_rx_status_r1;
  logic [PTP_DATA_WIDTH-1:0]   int_rx_ptp_data_r1;
  
  logic                        int_rx_valid_r2;
  logic [AIB_LANES-1:0]        int_rx_sop_r2;
  logic [AIB_LANES-1:0]        int_rx_eop_r2;
  logic [AIB_LANES-1:0]        int_rx_inframe_r2;
  logic [AIB_LANES-1:0][63:0]  int_rx_data_r2;
  logic [AIB_LANES-1:0][2:0]   int_rx_empty_r2;
  logic [AIB_LANES-1:0][1:0]   int_rx_error_r2;
  logic [AIB_LANES-1:0]        int_rx_fcs_error_r2;
  logic [AIB_LANES-1:0][2:0]   int_rx_status_r2;
  logic [PTP_DATA_WIDTH-1:0]   int_rx_ptp_data_r2;


  reg   [AIB_LANES-1:0][AIB_LANES-1:0] int_inframe_mask_reg1;
  reg   [AIB_LANES-1:0][AIB_WIDTH-1:0] int_eop_seg_no;
  reg   [AIB_WIDTH-1:0]                int_prev_eop_seg_no;
  reg   [AIB_LANES-1:0]                int_frame_in_progress_reg1;
  reg   [AIB_LANES-1:0]                int_inframe_mask_comb_reg2;
 


//*************************************************************************************************
//Sync
//*************************************************************************************************
eth_f_xcvr_resync_std #(
           .SYNC_CHAIN_LENGTH(3),    .WIDTH(1),  .INIT_VALUE(0) 
       ) sync_1 (
           .clk    (clk_i),
           .reset  (1'b0),
           .d  (forward_user_rx_pause),
           .q  (forward_user_rx_pause_reg)
       );

eth_f_xcvr_resync_std #(
           .SYNC_CHAIN_LENGTH(3),    .WIDTH(48),  .INIT_VALUE(0) 
       ) sync_2 (
           .clk    (clk_i),
           .reset  (1'b0),
           .d  (mac_rxpause_daddr),
           .q  (mac_rxpause_daddr_reg)
       );


eth_f_xcvr_resync_std #(
           .SYNC_CHAIN_LENGTH(3),    .WIDTH(1),  .INIT_VALUE(0) 
       ) sync_3 (
           .clk    (clk_i),
           .reset  (1'b0),
           .d  (preamble_enable),
           .q  (preamble_enable_reg)
       );


 eth_f_xcvr_resync_std #(
           .SYNC_CHAIN_LENGTH(3),    .WIDTH(1),  .INIT_VALUE(0) 
       ) sync_enable_sfc (
           .clk    (clk_i),
           .reset  (1'b0),
           .d  (enable_sfc),
           .q  (enable_sfc_sync)
       );

generate
genvar k;
for(k=0; k<8; k=k+1)
begin : SYNC_PFC
 eth_f_xcvr_resync_std #(
           .SYNC_CHAIN_LENGTH(3),    .WIDTH(1),  .INIT_VALUE(0) 
       ) sync_enable_pfc (
           .clk    (clk_i),
           .reset  (1'b0),
           .d  (enable_pfc[k]),
           .q  (enable_pfc_sync[k])
       );
end
endgenerate

//*************************************************************************************************
//*********************************   Pause frame detection ***************************************
//*************************************************************************************************
eth_f_sop_eop_detection # (
    .INFRAME (AIB_LANES)
) sop_eop_dut (

   .rx_mac_inframe  (rx_mac_inframe),
   .clk_i           (clk_i),
   .srst_n_i        (srst_n_i),
   .rx_mac_valid    (rx_mac_valid),
   .SOP_detected    (rx_mac_sop),
   .EOP_detected    (rx_mac_eop)
 );
always @(posedge clk_i)
begin
	if (~srst_n_i)begin
		rx_mac_valid_reg1					<= 'h0;
		rx_mac_valid_reg2					<= 'h0;
		rx_mac_valid_reg3					<= 'h0;
		rx_mac_valid_reg4					<= 'h0;
	end
	else begin
		rx_mac_valid_reg1					<= rx_mac_valid; 
		rx_mac_valid_reg2					<= rx_mac_valid_reg1;
		rx_mac_valid_reg3					<= rx_mac_valid_reg2;
		rx_mac_valid_reg4					<= rx_mac_valid_reg3;
	end
end

always @(posedge clk_i)
begin
	if (~srst_n_i)begin
		rx_mac_sop_reg1 			    <= 'h0;
		rx_mac_eop_reg1				    <= 'h0;
		rx_mac_inframe_reg1  			<= 'h0;
		rx_mac_data_in_reg1  			<= 'h0;
		rx_mac_empty_reg1   			<= 'h0;
		rx_mac_status_reg1  			<= 'h0;
		rx_mac_fcs_error_reg1			<= 'h0;
		rx_mac_error_reg1   			<= 'h0;
		rx_mac_ptp_data_reg1			<= 'h0;
	
    da_match_reg1 				    <= 'h0;
		da_match_pre_reg1 			  <= 'h0;
		pause_frm_detect_reg1 	  <= 'h0; 
		pause_frm_detect_pre_reg1 <= 'h0; 
    pause_quanta_en_reg1      <= 'h0; 
    pause_pkt_type_reg1       <= 'h0;
    pause_pkt_type_pre_reg1   <= 'h0;
    sfc_pkt_type_reg1         <= 'h0;
    pfc_pkt_type_reg1_n       <= 'h0;
  end
  else if(rx_mac_valid) begin
		rx_mac_sop_reg1 			    <= rx_mac_sop;
		rx_mac_eop_reg1				    <= rx_mac_eop;
		rx_mac_inframe_reg1  			<= rx_mac_inframe;
		rx_mac_data_in_reg1  			<= rx_mac_data_in;
		rx_mac_empty_reg1   			<= rx_mac_empty;
		rx_mac_status_reg1  			<= rx_mac_status;
		rx_mac_fcs_error_reg1			<= rx_mac_fcs_error;
		rx_mac_error_reg1   			<= rx_mac_error;
		rx_mac_ptp_data_reg1   		<= rx_mac_ptp_data;
		//
		da_match_reg1				      <= da_match;
		da_match_pre_reg1			    <= da_match_pre;
		pause_frm_detect_reg1     <= pause_frm_detect;
		pause_frm_detect_pre_reg1 <= pause_frm_detect_pre;
    pause_quanta_en_reg1      <= pause_quanta_en; 
    pause_pkt_type_reg1       <= pause_pkt_type;
    pause_pkt_type_pre_reg1   <= pause_pkt_type_pre;
    sfc_pkt_type_reg1         <= sfc_pkt_type;
    pfc_pkt_type_reg1_n       <= pfc_pkt_type_n;
  end
end

always @(posedge clk_i)
begin
	if (~srst_n_i)begin
		rx_mac_sop_reg2 			    <= 'h0;
		rx_mac_eop_reg2				    <= 'h0;
		rx_mac_inframe_reg2  			<= 'h0;
		rx_mac_data_in_reg2  			<= 'h0;
		rx_mac_empty_reg2   			<= 'h0;
		rx_mac_status_reg2  			<= 'h0;
		rx_mac_fcs_error_reg2			<= 'h0;
		rx_mac_error_reg2   			<= 'h0;
		rx_mac_ptp_data_reg2   		<= 'h0;
    pause_quanta_en_reg2      <= 'h0; 
    pfc_pkt_type_reg2_n       <= 'h0;
  end
  else if(rx_mac_valid) begin  //this is latching the data not delay
		rx_mac_sop_reg2 			    <= rx_mac_sop_reg1;
		rx_mac_eop_reg2				    <= rx_mac_eop_reg1;
		rx_mac_inframe_reg2  			<= rx_mac_inframe_reg1;
		rx_mac_data_in_reg2  			<= rx_mac_data_in_reg1;
		rx_mac_empty_reg2   			<= rx_mac_empty_reg1;
		rx_mac_status_reg2  			<= rx_mac_status_reg1;
		rx_mac_fcs_error_reg2			<= rx_mac_fcs_error_reg1;
		rx_mac_error_reg2   			<= rx_mac_error_reg1;
		rx_mac_ptp_data_reg2   		<= rx_mac_ptp_data_reg1;
    pause_quanta_en_reg2      <= pause_quanta_en_reg1; 
    pfc_pkt_type_reg2_n       <= pfc_pkt_type_reg1_n;
  end
end

if (AIB_LANES == 'd1)
begin
	assign sop_seg1_reg0              = rx_mac_sop_reg1;  //one seg delayed of SOP
	assign sop_seg2_reg0 		          = rx_mac_sop_reg2;  //two seg delayed of SOP
	assign da_match_code_algiend 	    = da_match_reg1;    //one seg delay
	assign da_match_code_algiend_pre  = da_match_pre_reg1;//one seg delay

  assign pause_quanta_en            = preamble_enable_reg ? pause_frm_detect_pre_reg1 : pause_frm_detect_reg1;
  assign pfc_vec_q2_en              = pause_quanta_en; 
  assign pfc_q3_q6_en               = pause_quanta_en_reg1; 
  assign pfc_q7_pad_en              = pause_quanta_en_reg2; 
  assign sfc_pkt_type               = preamble_enable_reg ? pause_pkt_type_pre_reg1 : pause_pkt_type_reg1;
  assign pfc_pkt_type_n             = sfc_pkt_type; 
  assign pfc_pkt_type_seg1_n        = pfc_pkt_type_reg1_n; 
  assign pfc_pkt_type_seg2_n        = pfc_pkt_type_reg2_n; 

  //aligning pause frm detect to sop
	assign pause_frm_detect_align     = pause_frm_detect; 
	assign pause_frm_detect_align_pre = pause_frm_detect_pre; 
	assign pause_frame_detected_reg1  = preamble_enable_reg ?  pause_frm_detect_pre : pause_frm_detect; // aligned to Latch-1 in normal, Latch-2 in preamble single seg

  assign rx_mac_data_in_seg1        = rx_mac_data_in_reg1;
  assign rx_mac_data_in_seg2        = rx_mac_data_in_reg2;
end
else if(AIB_LANES == 'd2) begin
	assign sop_seg1_reg0 					    = {rx_mac_sop[AIB_LANES-2:0], rx_mac_sop_reg1[AIB_LANES-1]};
	assign sop_seg2_reg0 				      = rx_mac_sop_reg1[AIB_LANES-1:0];
	assign da_match_code_algiend 		  = {da_match[AIB_LANES-2:0], da_match_reg1[AIB_LANES-1]}; //one seg delay
	assign da_match_code_algiend_pre  = {da_match_pre[AIB_LANES-2:0], da_match_pre_reg1[AIB_LANES-1]}; //one seg delay

  assign pause_quanta_en            = preamble_enable_reg ? {pause_frm_detect_pre[AIB_LANES-2:0], pause_frm_detect_pre_reg1[AIB_LANES-1]} : {pause_frm_detect[AIB_LANES-2:0], pause_frm_detect_reg1[AIB_LANES-1]};
  assign pfc_vec_q2_en              = pause_quanta_en; 
  assign pfc_q3_q6_en               = {pause_quanta_en[AIB_LANES-2:0], pause_quanta_en_reg1[AIB_LANES-1]};
  assign pfc_q7_pad_en              = pause_quanta_en_reg1;
  assign sfc_pkt_type               = preamble_enable_reg ? {pause_pkt_type_pre[AIB_LANES-2:0], pause_pkt_type_pre_reg1[AIB_LANES-1]} : {pause_pkt_type[AIB_LANES-2:0], pause_pkt_type_reg1[AIB_LANES-1]};
  assign pfc_pkt_type_n             = sfc_pkt_type; 
  assign pfc_pkt_type_seg1_n        = {pfc_pkt_type_n[AIB_LANES-2:0], pfc_pkt_type_reg1_n[AIB_LANES-1]}; 
  assign pfc_pkt_type_seg2_n        = pfc_pkt_type_reg1_n; 

  //aligning pause frm detect to sop
	assign pause_frm_detect_align     = {pause_frm_detect[AIB_LANES-1:0], pause_frm_detect_reg1[AIB_LANES-1:0]} >> 1;   //this is the aligned frm detect to sop of one clock delayed data
	assign pause_frm_detect_align_pre = {pause_frm_detect_pre[AIB_LANES-1:0], pause_frm_detect_pre_reg1[AIB_LANES-1:0]} >> 2;
	assign pause_frame_detected_reg1  = preamble_enable_reg ? pause_frm_detect_align_pre[AIB_LANES-1:0] : pause_frm_detect_align[AIB_LANES-1:0]; // aligned to Latch1 data 

  assign rx_mac_data_in_seg1[0]             = rx_mac_data_in_reg1[AIB_LANES-1];
  assign rx_mac_data_in_seg1[AIB_LANES-1:1] = rx_mac_data_in[AIB_LANES-2:0];
  assign rx_mac_data_in_seg2[1:0]           = rx_mac_data_in_reg1[1:0];
end
else begin // 4, 8 and 16 segment case
	assign sop_seg1_reg0 				      = {rx_mac_sop[AIB_LANES-2:0], rx_mac_sop_reg1[AIB_LANES-1]};
	assign sop_seg2_reg0              = {rx_mac_sop[AIB_LANES-3:0], rx_mac_sop_reg1[AIB_LANES-1], rx_mac_sop_reg1[AIB_LANES-2]};
  assign da_match_code_algiend      = {da_match[AIB_LANES-2:0], da_match_reg1[AIB_LANES-1]}; //one seg delay
	assign da_match_code_algiend_pre  = {da_match_pre[AIB_LANES-2:0], da_match_pre_reg1[AIB_LANES-1]}; //one seg delay

  assign pause_quanta_en            = preamble_enable_reg ? {pause_frm_detect_pre[AIB_LANES-2:0], pause_frm_detect_pre_reg1[AIB_LANES-1]} : {pause_frm_detect[AIB_LANES-2:0], pause_frm_detect_reg1[AIB_LANES-1]};  //one seg delayed
  assign pfc_vec_q2_en              = pause_quanta_en; 
  assign pfc_q3_q6_en               = {pause_quanta_en[AIB_LANES-2:0], pause_quanta_en_reg1[AIB_LANES-1]};
  assign pfc_q7_pad_en              = {pause_quanta_en[AIB_LANES-3:0], pause_quanta_en_reg1[AIB_LANES-1], pause_quanta_en_reg1[AIB_LANES-2]};
  assign sfc_pkt_type               = preamble_enable_reg ? {pause_pkt_type_pre[AIB_LANES-2:0], pause_pkt_type_pre_reg1[AIB_LANES-1]} : {pause_pkt_type[AIB_LANES-2:0], pause_pkt_type_reg1[AIB_LANES-1]};
  assign pfc_pkt_type_n             = sfc_pkt_type; 
  assign pfc_pkt_type_seg1_n        = {pfc_pkt_type_n[AIB_LANES-2:0], pfc_pkt_type_reg1_n[AIB_LANES-1]}; 
  assign pfc_pkt_type_seg2_n        = {pfc_pkt_type_n[AIB_LANES-3:0], pfc_pkt_type_reg1_n[AIB_LANES-1], pfc_pkt_type_reg1_n[AIB_LANES-2]}; 

  //aligning pause frm detect to sop
  //assign pause_frm_detect_align    = {pause_frm_detect_reg1[AIB_LANES-1:0], pause_frm_detect[AIB_LANES-1:0]} >> (AIB_LANES+AIB_LANES-6); //Delaying by AIB_LANES-2 seg's to algin to data
  //assign pause_frm_detect_align_pre= {pause_frm_detect_pre_reg1[AIB_LANES-1:0], pause_frm_detect_pre[AIB_LANES-1:0]} >> (AIB_LANES+AIB_LANES-6);
	assign pause_frm_detect_align     = {pause_frm_detect[AIB_LANES-1:0], pause_frm_detect_reg1[AIB_LANES-1:0]} >> 1;   //this is the aligned frm detect to sop of one clock delayed data
	assign pause_frm_detect_align_pre = {pause_frm_detect_pre[AIB_LANES-1:0], pause_frm_detect_pre_reg1[AIB_LANES-1:0]} >> 2;
	assign pause_frame_detected_reg1  = preamble_enable_reg ? pause_frm_detect_align_pre[AIB_LANES-1:0] : pause_frm_detect_align[AIB_LANES-1:0]; // aligned to Latch1 data 

  assign rx_mac_data_in_seg1[0]             = rx_mac_data_in_reg1[AIB_LANES-1];
  assign rx_mac_data_in_seg1[AIB_LANES-1:1] = rx_mac_data_in[AIB_LANES-2:0];
  assign rx_mac_data_in_seg2[1:0]           = rx_mac_data_in_reg1[AIB_LANES-1:AIB_LANES-2];
  assign rx_mac_data_in_seg2[AIB_LANES-1:2] = rx_mac_data_in[AIB_LANES-3:0];
end

///////////////////////// DA detection //////////////////////

//TBD - check counter based and also add op-code check
genvar d;
generate
  for (d = 0; d < AIB_LANES; d = d + 1) begin : data_en_opcode_gen
    assign da_match[d]        = ((mac_rxpause_daddr_reg == {rx_mac_data_in[d][7:0],rx_mac_data_in[d][15:8],rx_mac_data_in[d][23:16],rx_mac_data_in[d][31:24],rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40]}) && rx_mac_sop[d] && (rx_mac_valid == 1'b1)) ? 1'b1: 1'b0;
    assign code_match[d]      = (((32'h8808_0001 == {rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40],rx_mac_data_in[d][55:48],rx_mac_data_in[d][63:56]}) && sop_seg1_reg0[d] && (rx_mac_valid == 1'b1)) 
                              || ((32'h8808_0101 == {rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40],rx_mac_data_in[d][55:48],rx_mac_data_in[d][63:56]}) && sop_seg1_reg0[d] && (rx_mac_valid == 1'b1)) ) ? 1'b1: 1'b0;
    assign pause_pkt_type[d]  = (32'h8808_0001 == {rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40],rx_mac_data_in[d][55:48],rx_mac_data_in[d][63:56]}) && sop_seg1_reg0[d] && (rx_mac_valid == 1'b1);

    assign da_match_pre[d]    = ((mac_rxpause_daddr_reg == {rx_mac_data_in[d][7:0],rx_mac_data_in[d][15:8],rx_mac_data_in[d][23:16],rx_mac_data_in[d][31:24],rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40]}) && sop_seg1_reg0[d] && (rx_mac_valid == 1'b1)) ? 1'b1: 1'b0;
    assign code_match_pre[d]  = (((32'h8808_0001 == {rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40],rx_mac_data_in[d][55:48],rx_mac_data_in[d][63:56]}) && sop_seg2_reg0[d] && (rx_mac_valid == 1'b1)) 
                              || ((32'h8808_0101 == {rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40],rx_mac_data_in[d][55:48],rx_mac_data_in[d][63:56]}) && sop_seg2_reg0[d] && (rx_mac_valid == 1'b1)) ) ? 1'b1: 1'b0;
    assign pause_pkt_type_pre[d] = (32'h8808_0001 == {rx_mac_data_in[d][39:32],rx_mac_data_in[d][47:40],rx_mac_data_in[d][55:48],rx_mac_data_in[d][63:56]}) && sop_seg2_reg0[d] && (rx_mac_valid == 1'b1); 
  end
endgenerate

assign pause_frm_detect     = da_match_code_algiend & code_match;
assign pause_frm_detect_pre = da_match_code_algiend_pre & code_match_pre;

//*************************************************************************************************
//*********************************   Pause Quanta  ***********************************************
//*************************************************************************************************

//==============================================================================================================
//Extracting the pause quanta for the newest packet which has EOP or not (but quanta enable is there)
//extending the quanta enable till the eop
//The extracted quanta will be ignored at eop if the packet is errored. Quanta is extracted for the errored packet also.
  always @ (posedge clk_i) 
  begin
  	if (~srst_n_i)
    begin
  	  sfc_quanta_value_r1  <= 16'd0;
      sfc_quanta_valid_r1  <= 'd0;
      sfc_quanta_seg_no_r1 <= 'd0;
    end
  	else if(rx_mac_valid) 
  	begin
      sfc_quanta_valid_r1  <= 'd0;
      sfc_quanta_seg_no_r1 <= 'd0;
  	  for (int i = 0;i < AIB_LANES; i= i+1) begin
  	    if (pause_quanta_en[i] && sfc_pkt_type[i])
        begin
  	      sfc_quanta_value_r1 <= {rx_mac_data_in[i][7:0], rx_mac_data_in[i][15:8]};
          sfc_quanta_valid_r1  <= 'd1;
          sfc_quanta_seg_no_r1 <= i;
        end
  	  end 
  	end 
  end 

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        sfc_valid_r2   <= 1'b0;
        sfc_in_prog_r2 <= 1'b0;
      end
      else if(sfc_quanta_valid_r1 && rx_mac_valid_reg1)
      begin
        sfc_valid_r2   <= 1'b0;
        sfc_in_prog_r2 <= 1'b1;
        for(int i =AIB_LANES-1; i>=0; i=i-1) begin
          if((i >= sfc_quanta_seg_no_r1) && rx_mac_eop_reg1[i])
          begin
            sfc_valid_r2   <= (rx_mac_status_reg1[i] == 3'b100) && (rx_mac_error_reg1[i] == 'd0);
            sfc_in_prog_r2 <= 1'b0;
          end
        end
      end
      else if(rx_mac_valid_reg1) 
      begin
        sfc_valid_r2   <= 1'b0;
        for(int i =0; i<AIB_LANES; i=i+1) begin
          if(rx_mac_eop_reg1[i] && sfc_in_prog_r2 && (i<= pfc_prev_eop_seg_no_r1))
          begin
            sfc_valid_r2 <= (rx_mac_status_reg1[i] == 3'b100) && (rx_mac_error_reg1[i] == 'd0);
            sfc_in_prog_r2 <= 1'b0;
          end
        end
      end
      else
      begin
        sfc_valid_r2 <= 1'b0;
      end
    end

//==============================================================================================================
//Extracting the pause quanta for the newest packet which has EOP and not errored packet
//Extracting the quanta for the packet which has EOP in the same cycle, so no packet in progress
//Quanta is extracted only for the good packets.
//This quanta is used for the case where in a clock if more than 1 pause packet is present and the latest one is errored packet, then prev pkt quanta is used
  always @ (posedge clk_i) 
  begin
  	if (~srst_n_i)
    begin
  	  sfc_prev_quanta_value_r2  <= 16'd0;
      sfc_prev_quanta_valid_r2  <= 'd0;
    end
  	else if(rx_mac_valid_reg1) 
  	begin
      sfc_prev_quanta_valid_r2  <= 'd0;
  	  for (int i = 0;i < AIB_LANES; i= i+1) begin
  	    if (pause_quanta_en_reg1[i] && sfc_pkt_type_reg1[i])
        begin
  	      sfc_prev_quanta_value_r2 <= {rx_mac_data_in_reg1[i][7:0], rx_mac_data_in_reg1[i][15:8]};
          sfc_prev_quanta_valid_r2  <= pfc_eop_seg_valid_r1; //getting the last quanta for a good packet with in the cycle
        end
  	  end 
  	end 
  end 

  //
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        o_sfc_quanta <= 16'd0;
      else if(sfc_prev_quanta_valid_r2 && rx_mac_valid_reg2)
        o_sfc_quanta <= sfc_prev_quanta_value_r2;  //sfc_valid should be converted from rx to tx clock
      else if(sfc_valid_r2 && rx_mac_valid_reg2)
        o_sfc_quanta <= sfc_quanta_r2;  //sfc_valid should be converted from rx to tx clock
    end

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        sfc_valid_r4  <= 1'd0;
        sfc_quanta_r2 <= 'd0;
      end
      else 
      begin
        sfc_valid_r4  <= sfc_valid_r3;
        sfc_quanta_r2 <= sfc_quanta_value_r1;
      end
    end

    assign o_sfc_valid = sfc_valid_r3 || sfc_valid_r4; //extending to sample on tx clock

    //
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        sfc_quanta_r3 <= 19'd0;
        sfc_valid_r3  <= 1'b0;
      end
      else if(sfc_prev_quanta_valid_r2 && rx_mac_valid_reg2)
      begin
        sfc_valid_r3  <= 1'b1;
      //10G->0, 25G->1, 40G->2, 50G->3, 100G->4, 200G->5, 400G->6  
        sfc_quanta_r3 <= (EHIP_RATE == 0) ? (sfc_prev_quanta_value_r2 << 3)  :
                         (EHIP_RATE == 1) ? (sfc_prev_quanta_value_r2 << 3)  :
                         (EHIP_RATE == 2) ? (sfc_prev_quanta_value_r2 << 1)  :
                         (EHIP_RATE == 3) ? (sfc_prev_quanta_value_r2 << 2)  :
                         (EHIP_RATE == 4) ? (sfc_prev_quanta_value_r2 << 1)  :
                         (EHIP_RATE == 5) ? {3'b0, sfc_prev_quanta_value_r2} :
                         {4'b0, sfc_prev_quanta_value_r2 >> 1};
      end                  
      else if(sfc_valid_r2 && rx_mac_valid_reg2)
      begin
        sfc_valid_r3  <= 1'b1;
      //10G->0, 25G->1, 40G->2, 50G->3, 100G->4, 200G->5, 400G->6  
        sfc_quanta_r3 <= (EHIP_RATE == 0) ? (sfc_quanta_r2 << 3)  :
                         (EHIP_RATE == 1) ? (sfc_quanta_r2 << 3)  :
                         (EHIP_RATE == 2) ? (sfc_quanta_r2 << 1)  :
                         (EHIP_RATE == 3) ? (sfc_quanta_r2 << 2)  :
                         (EHIP_RATE == 4) ? (sfc_quanta_r2 << 1)  :
                         (EHIP_RATE == 5) ? {3'b0, sfc_quanta_r2} :
                         {4'b0, sfc_quanta_r2 >> 1};
      end
      else
      begin
        sfc_valid_r3  <= 1'b0;
      end
    end
    //
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        sfc_cntr <= 19'd0;
      else if(enable_sfc_sync == 1'b0) 
        sfc_cntr <= 19'd0;
      else if(rx_mac_valid_reg3 && sfc_valid_r3) 
        sfc_cntr <= sfc_quanta_r3;
      else
      begin
        if(sfc_cntr > 'd0)
          sfc_cntr <= sfc_cntr - 1'd1;
        else
          sfc_cntr <= 19'd0; 
      end
    end

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        o_rx_pause <= 1'b0;
      //else if(enable_sfc_sync == 1'b0) 
      //  o_rx_pause <= 1'b0;
      else //if(rx_mac_valid_reg4) 
      begin
        if(sfc_cntr > 'd0) 
          o_rx_pause <= 1'b1; 
        else 
          o_rx_pause <= 1'b0; 
      end
    end



//==============================================================================================================
//PFC Extraction
//==============================================================================================================
//per clock cycle, one quanta per queue is extracted, in a cycle if more than one PFC pakcet is there then the last enabled quanta is extracted.

//==============================================================================================================
//Extracting the pause quanta for the newest packet which has EOP or not (but quanta enable is there)
//extending the quanta enable till the eop
//The extracted quanta will be ignored at eop if the packet is errored. Quanta is extracted for the errored packet also.
//generate is per queue not per Segment
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        pfc_prev_eop_seg_no_r1    <= 'd0;
      else if(rx_mac_valid)
      begin
	      for (int i=AIB_LANES-1; i>=0; i=i-1) begin
          if(rx_mac_eop[i])
            pfc_prev_eop_seg_no_r1 <= i; //Previous cycle packet EOP SEG no, 1st EOP with in the cycle
        end
      end
    end

generate
//genvar k;
  for(k=0; k<3; k=k+1)
  begin : PFC_QUANTA
    always @ (posedge clk_i) 
    begin
    	if (~srst_n_i)
      begin
    	pfc_quanta_value_r1[k]  <= 'd0;
        pfc_quanta_valid_r1[k]  <= 1'b0;
        pfc_quanta_seg_no_r1[k] <= 'd0;
      end
    	else if(rx_mac_valid)
	    begin
        pfc_quanta_valid_r1[k]  <= 1'b0;
        pfc_quanta_seg_no_r1[k] <= 'd0;
	      for (int i = 0;i < AIB_LANES; i= i+1) begin
    	    if ((pfc_vec_q2_en[i] == 1'b1) && rx_mac_data_in[i][k+8] && (pfc_pkt_type_n[i] == 1'b0))
          begin
    	    pfc_quanta_value_r1[k]  <= {rx_mac_data_in[i][(k*16)+23:(k*16)+16], rx_mac_data_in[i][(k*16)+31:(k*16)+24]};
            pfc_quanta_valid_r1[k]  <= 1'b1;  //getting the last quanta with in the cycle
            pfc_quanta_seg_no_r1[k] <= i;     //seg no of the last quanta
          end
        end
      end
    end 
  end //end of for
  //For Quaues 3 to 6
  for(k=3; k<7; k=k+1)
  begin : PFC_QUANTA3
    always @ (posedge clk_i) 
    begin
    	if (~srst_n_i)
      begin
    	pfc_quanta_value_r1[k]  <= 'd0;
        pfc_quanta_valid_r1[k]  <= 1'b0;
        pfc_quanta_seg_no_r1[k] <= 'd0;
      end
    	else if(rx_mac_valid)
	    begin
        pfc_quanta_valid_r1[k]  <= 1'b0;
        pfc_quanta_seg_no_r1[k] <= 'd0;
	      for (int i = 0;i < AIB_LANES; i= i+1) begin
    	    if ((pfc_q3_q6_en[i] == 1'b1) && rx_mac_data_in_seg1[i][k+8] && (pfc_pkt_type_seg1_n[i] == 1'b0))
          begin
    	    pfc_quanta_value_r1[k]  <= {rx_mac_data_in[i][(k*16)-41:(k*16)-48], rx_mac_data_in[i][(k*16)-33:(k*16)-40]};
            pfc_quanta_valid_r1[k]  <= 1'b1;
            pfc_quanta_seg_no_r1[k] <= i;
          end
        end
      end
    end 
  end //end of for
  //For Queue 7
    always @ (posedge clk_i) 
    begin
    	if (~srst_n_i)
      begin
    	pfc_quanta_value_r1[7]  <= 'd0;
        pfc_quanta_valid_r1[7]  <= 1'b0;
        pfc_quanta_seg_no_r1[7] <= 'd0;
      end
    	else if(rx_mac_valid)
	    begin
        pfc_quanta_valid_r1[7]  <= 1'b0;
        pfc_quanta_seg_no_r1[7] <= 'd0;
	      for (int i = 0;i < AIB_LANES; i= i+1) begin
    	    if ((pfc_q7_pad_en[i] == 1'b1) && rx_mac_data_in_seg2[i][7+8] && (pfc_pkt_type_seg2_n[i] == 1'b0))
          begin
    	    pfc_quanta_value_r1[7]  <= {rx_mac_data_in[i][7:0], rx_mac_data_in[i][15:8]};
            pfc_quanta_valid_r1[7]  <= 1'b1;
            pfc_quanta_seg_no_r1[7] <= i;
          end
        end
      end
    end 
  //extending the pfc_quanta valid till eop
  //ignoring quanta if its errored packet
  //quanta will be ignored if in a cycle the 1st packet is valid pfc and the next is errored pfc for the same queue
  //back to bakc PFC frames for a same queue: where at the eop of prev PFC packet if new PFC packet starts for the same queue, then prev quanta will be ignored
  for(k=0; k<8; k=k+1)
  begin : PFC_VALID
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        pfc_valid_r2[k]   <= 1'b0;
        pfc_in_prog_r2[k] <= 1'b0;
      end
      else if(pfc_quanta_valid_r1[k] && rx_mac_valid_reg1) //if prev PFC packet is inprogress and next one comes for the same que then next is considered and at next eop cntr starts
      begin
        pfc_valid_r2[k]   <= 1'b0;
        pfc_in_prog_r2[k] <= 1'b1;
        for(int i =AIB_LANES-1; i>=0; i=i-1) begin
          if((i >= pfc_quanta_seg_no_r1[k]) && rx_mac_eop_reg1[i])
          begin
            pfc_valid_r2[k] <= (rx_mac_status_reg1[i] == 3'b100) && (rx_mac_error_reg1[i] == 'd0);
            pfc_in_prog_r2[k] <= 1'b0;
          end
        end
      end
      else if(rx_mac_valid_reg1) 
      begin
        pfc_valid_r2[k]   <= 1'b0;
        for(int i =0; i<AIB_LANES; i=i+1) begin
          if(rx_mac_eop_reg1[i] && pfc_in_prog_r2[k] && (i<=pfc_prev_eop_seg_no_r1))
          begin
            pfc_valid_r2[k] <= (rx_mac_status_reg1[i] == 3'b100) && (rx_mac_error_reg1[i] == 'd0);
            pfc_in_prog_r2[k] <= 1'b0;
          end
        end
      end
      else
      begin
        pfc_valid_r2[k] <= 1'b0;
      end
    end
  end //end of for
  //
  for(k=0; k<8; k=k+1)
  begin : PFC_QUANTA_DLY
    //
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        pfc_quanta_r2[k] <= 16'd0;
      else if(rx_mac_valid_reg1)
        pfc_quanta_r2[k] <= pfc_quanta_value_r1[k];
    end
  end

endgenerate

//==============================================================================================================
//Extracting the pause quanta for the newest packet which has EOP and not errored packet
//Extracting the quanta for the packet which has EOP in the same cycle, so no packet in progress
//Quanta is extracted only for the good packets.
//This quanta is used for the case where in a clock if more than 1 pause packet is present and the latest one is errored packet, then prev pkt quanta is used
//generate is per queue not per Segment

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        pfc_vec_q2_en_r1        <= 'd0;
        pfc_q3_q6_en_r1         <= 'd0;
        pfc_q7_pad_en_r1        <= 'd0;
        rx_mac_data_in_seg1_r1  <= 'd0;
        rx_mac_data_in_seg2_r1  <= 'd0;
        pfc_pkt_type_r1_n       <= 'd0;
        pfc_pkt_type_seg1_r1_n  <= 'd0;
        pfc_pkt_type_seg2_r1_n  <= 'd0;
      end
      else if(rx_mac_valid)
      begin
        pfc_vec_q2_en_r1        <= pfc_vec_q2_en;
        pfc_q3_q6_en_r1         <= pfc_q3_q6_en;
        pfc_q7_pad_en_r1        <= pfc_q7_pad_en;
        rx_mac_data_in_seg1_r1  <= rx_mac_data_in_seg1;
        rx_mac_data_in_seg2_r1  <= rx_mac_data_in_seg2;
        pfc_pkt_type_r1_n       <= pfc_pkt_type_n;
        pfc_pkt_type_seg1_r1_n  <= pfc_pkt_type_seg1_n;
        pfc_pkt_type_seg2_r1_n  <= pfc_pkt_type_seg2_n;
      end
    end

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        pfc_eop_seg_no_r1    <= 'd0;
        pfc_eop_seg_valid_r1 <= 1'b0;
      end
      else if(rx_mac_valid)
      begin
        pfc_eop_seg_valid_r1 <= 'd0;
	      for (int i=0; i<AIB_LANES; i=i+1) begin
          if(rx_mac_eop[i] && (rx_mac_status[i] == 3'b100) && (rx_mac_error[i] == 'd0))
          begin
            pfc_eop_seg_no_r1    <= i; //Segment num of a good pause packet
            pfc_eop_seg_valid_r1 <= 1'b1;
        end
      end
    end
    end


generate
//genvar k;
  for(k=0; k<3; k=k+1)
  begin : PFC_QUANTA_PREV
    always @ (posedge clk_i) 
    begin
    	if (~srst_n_i)
      begin
    	pfc_prev_quanta_value_r2[k]  <= 'd0;
        pfc_prev_quanta_valid_r2[k]  <= 1'b0;
      end
    	else if(rx_mac_valid_reg1)
	    begin
        pfc_prev_quanta_valid_r2[k]  <= 1'b0;
	      for (int i = 0;i < AIB_LANES; i= i+1) begin
    	    if ((pfc_vec_q2_en_r1[i] == 1'b1) && rx_mac_data_in_reg1[i][k+8] && (i<=pfc_eop_seg_no_r1) && (pfc_pkt_type_r1_n[i] == 1'b0))
          begin
    	    pfc_prev_quanta_value_r2[k]  <= {rx_mac_data_in_reg1[i][(k*16)+23:(k*16)+16], rx_mac_data_in_reg1[i][(k*16)+31:(k*16)+24]};
            pfc_prev_quanta_valid_r2[k]  <= pfc_eop_seg_valid_r1; //getting the last quanta for a good packet with in the cycle
          end
        end
      end
    end 
  end //end of for
  //For Quaues 3 to 6
  for(k=3; k<7; k=k+1)
  begin : PFC_QUANTA3_PREV
    always @ (posedge clk_i) 
    begin
    	if (~srst_n_i)
      begin
    	pfc_prev_quanta_value_r2[k]  <= 'd0;
        pfc_prev_quanta_valid_r2[k]  <= 1'b0;
      end
    	else if(rx_mac_valid_reg1)
	    begin
        pfc_prev_quanta_valid_r2[k]  <= 1'b0;
	      for (int i = 0;i < AIB_LANES; i= i+1) begin
    	    if ((pfc_q3_q6_en_r1[i] == 1'b1) && rx_mac_data_in_seg1_r1[i][k+8] && (i<=pfc_eop_seg_no_r1) && (pfc_pkt_type_seg1_r1_n[i] == 1'b0))
          begin
    	    pfc_prev_quanta_value_r2[k]  <= {rx_mac_data_in_reg1[i][(k*16)-41:(k*16)-48], rx_mac_data_in_reg1[i][(k*16)-33:(k*16)-40]};
            pfc_prev_quanta_valid_r2[k]  <= pfc_eop_seg_valid_r1; //getting the last quanta for a good packet with in the cycle
          end
        end
      end
    end 
  end //end of for
  //For Queue 7
    always @ (posedge clk_i) 
    begin
    	if (~srst_n_i)
      begin
    	pfc_prev_quanta_value_r2[7]  <= 'd0;
        pfc_prev_quanta_valid_r2[7]  <= 1'b0;
      end
    	else if(rx_mac_valid_reg1)
	    begin
        pfc_prev_quanta_valid_r2[7]  <= 1'b0;
	      for (int i = 0;i < AIB_LANES; i= i+1) begin
    	    if ((pfc_q7_pad_en_r1[i] == 1'b1) && rx_mac_data_in_seg2_r1[i][7+8] && (i<=pfc_eop_seg_no_r1) && (pfc_pkt_type_seg2_r1_n[i] == 1'b0))
          begin
    	    pfc_prev_quanta_value_r2[7]  <= {rx_mac_data_in_reg1[i][7:0], rx_mac_data_in_reg1[i][15:8]};
            pfc_prev_quanta_valid_r2[7]  <= pfc_eop_seg_valid_r1; //getting the last quanta for a good packet with in the cycle
          end
        end
      end
    end 

endgenerate

//Good packet quanta Selection 
generate
//genvar k;
  for(k=0; k<8; k=k+1)
  begin : PFC_QUANTA_SEL

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        pfc_quanta_r3[k] <= 19'd0;
        pfc_valid_r3[k]  <= 1'b0;
      end
      else if(pfc_prev_quanta_valid_r2[k] && rx_mac_valid_reg2)
      begin
        pfc_valid_r3[k]  <= 1'b1;
      //10G->0, 25G->1, 40G->2, 50G->3, 100G->4, 200G->5, 400G->6  
        pfc_quanta_r3[k] <= (EHIP_RATE == 0) ? (pfc_prev_quanta_value_r2[k] << 3)  :
                            (EHIP_RATE == 1) ? (pfc_prev_quanta_value_r2[k] << 3)  :
                            (EHIP_RATE == 2) ? (pfc_prev_quanta_value_r2[k] << 1)  :
                            (EHIP_RATE == 3) ? (pfc_prev_quanta_value_r2[k] << 2)  :
                            (EHIP_RATE == 4) ? (pfc_prev_quanta_value_r2[k] << 1)  :
                            (EHIP_RATE == 5) ? {3'b0, pfc_prev_quanta_value_r2[k]} :
                            {4'b0, pfc_prev_quanta_value_r2[k] >> 1};
      end
      else if(pfc_valid_r2[k] && rx_mac_valid_reg2)
      begin
        pfc_valid_r3[k]  <= 1'b1;
      //10G->0, 25G->1, 40G->2, 50G->3, 100G->4, 200G->5, 400G->6  
        pfc_quanta_r3[k] <= (EHIP_RATE == 0) ? (pfc_quanta_r2[k] << 3)  :
                            (EHIP_RATE == 1) ? (pfc_quanta_r2[k] << 3)  :
                            (EHIP_RATE == 2) ? (pfc_quanta_r2[k] << 1)  :
                            (EHIP_RATE == 3) ? (pfc_quanta_r2[k] << 2)  :
                            (EHIP_RATE == 4) ? (pfc_quanta_r2[k] << 1)  :
                            (EHIP_RATE == 5) ? {3'b0, pfc_quanta_r2[k]} :
                            {4'b0, pfc_quanta_r2[k] >> 1};
      end
      else
      begin
        pfc_valid_r3[k]  <= 1'b0;
      end
    end
    
  end
endgenerate  

generate
//genvar k;
  for(k=0; k<8; k=k+1)
  begin : PFC_QUANTA_CNTR
    //
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        pfc_cntr[k] <= 19'd0;
      else if(enable_pfc_sync[k] == 1'b0) 
        pfc_cntr[k] <= 19'd0;
      else if(rx_mac_valid_reg3 && pfc_valid_r3[k]) 
        pfc_cntr[k] <= pfc_quanta_r3[k];
      else if(i_rx_cadence)
      begin
        if(pfc_cntr[k] > 'd0)
          pfc_cntr[k] <= pfc_cntr[k] - 1'd1;
         else
          pfc_cntr[k] <= 19'd0; 
      end
    end

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        o_rx_pfc[k] <= 1'b0;
      //else if(enable_pfc_sync[k] == 1'b0) 
      //  o_rx_pfc[k] <= 1'b0;
      else //if(rx_mac_valid_reg4) 
      begin
        if(pfc_cntr[k] > 'd0) 
          o_rx_pfc[k] <= 1'b1; 
        else 
          o_rx_pfc[k] <= 1'b0; 
      end
    end

  end //end of for

endgenerate


//=====================================================================================================
//================================= FWD Pause Packets =================================================
//=====================================================================================================
//Aligning the pause detect signal to SOP and forcing inframe 0 for pfc packets 
//
always@(posedge clk_i)
begin
  if (~srst_n_i) begin
    int_rx_valid          <= 'h0;
    int_rx_sop     				<= 'h0; 
    int_rx_eop     				<= 'h0; 
    int_rx_inframe 				<= 'h0; 
    int_rx_data    				<= 'h0; 
    int_rx_empty   				<= 'h0; 
    int_rx_fcs_error 			<= 'h0; 
    int_rx_status    		  <= 'h0; 
    int_rx_error    		  <= 'h0; 
    int_rx_ptp_data  		  <= 'h0; 
    int_pause_frm_det 	  <= 'h0; 
  end
  else if(preamble_enable_reg && (AIB_LANES == 1))
  begin
    int_rx_valid     			<= rx_mac_valid;
    if(rx_mac_valid)
    begin
      int_rx_sop     				<= rx_mac_sop_reg2; 
      int_rx_eop     				<= rx_mac_eop_reg2; 
      int_rx_inframe 				<= rx_mac_inframe_reg2;   
      int_rx_data    				<= rx_mac_data_in_reg2;
      int_rx_empty   				<= rx_mac_empty_reg2;
      int_rx_fcs_error 			<= rx_mac_fcs_error_reg2;  
      int_rx_status    		  <= rx_mac_status_reg2;
      int_rx_error    		  <= rx_mac_error_reg2;
      int_rx_ptp_data  		  <= rx_mac_ptp_data_reg2;
      int_pause_frm_det 	  <= pause_frame_detected_reg1;  //in single seg preabmle case reg1 aligned to reg2 data
    end
  end
  else 
  begin
    int_rx_valid     			<= rx_mac_valid;
    if(rx_mac_valid)
    begin
      int_rx_sop     				<= rx_mac_sop_reg1; 
      int_rx_eop     				<= rx_mac_eop_reg1; 
      int_rx_inframe 				<= rx_mac_inframe_reg1;
      int_rx_data    				<= rx_mac_data_in_reg1;
      int_rx_empty   				<= rx_mac_empty_reg1;
      int_rx_fcs_error 			<= rx_mac_fcs_error_reg1;  
      int_rx_status    			<= rx_mac_status_reg1;
      int_rx_error    			<= rx_mac_error_reg1;
      int_rx_ptp_data  		  <= rx_mac_ptp_data_reg1;
      int_pause_frm_det 	  <= pause_frame_detected_reg1;
    end
  end
end

    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        int_prev_eop_seg_no    <= 'd0;
      else if(AIB_LANES == 1)
        int_prev_eop_seg_no    <= 'd0;
      else if(rx_mac_valid)  // adv of int_rx_valid
      begin
	      for (int i=AIB_LANES-1; i>=0; i=i-1) begin
          if(rx_mac_eop_reg1[i])  //adv of int_rx_eop
            int_prev_eop_seg_no <= i; //Previous cycle packet EOP SEG no, 1st EOP with in the cycle
        end
      end
    end

  generate
  for(k=0; k<AIB_LANES; k=k+1)
  begin : INFRAME_MASK

  //finding the EOP seg no for the corresponding SOP SEG no
  //k is seg no, if sop is in 4th segment then eop for the that packet will be above 4. if packet is more than 1 cycle then 
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
        int_eop_seg_no[k]      <= 'd0;
      else if(AIB_LANES == 1)
        int_eop_seg_no[k]      <= 'd0;
      else if(rx_mac_valid)  //adv of int_rx_valid
      begin
        int_eop_seg_no[k] <= AIB_LANES-1; //if no top in the current cycles then max lanes
	      for (int i=AIB_LANES-1; i>k; i=i-1) begin
          if(rx_mac_eop_reg1[i]) //adv of int_rx_eop
            int_eop_seg_no[k] <= i;  //1st EOP after the SOP with in the same clock
        end
      end
    end

//generating the mask for the pause packets. mask will be high for the data packets and low for the pause packets
//mask is generated for each seg, if sop is at nth seg then nth mask signal will be make 0x0 (for pause packets)
    always @(posedge clk_i)
    begin
      if(~srst_n_i)
      begin
        int_inframe_mask_reg1[k]      <= {AIB_LANES{1'b0}};
        int_frame_in_progress_reg1[k] <= 1'b0;
      end
      else if(int_rx_sop[k] && int_pause_frm_det[k] && int_rx_valid)
      begin
        int_inframe_mask_reg1[k]      <= {AIB_LANES{1'b1}};
        int_frame_in_progress_reg1[k] <= 1'b1;
	      for (int i=0; i<AIB_LANES; i=i+1) begin
          //if((i<k) && (i<=int_prev_eop_seg_no) && int_frame_in_progress_reg1[k]) //this if for back-to-back pfc frames, using the prev packet status till the current segment
          //if new pause packet detected when prev in progress means eop in current cycle
          if((i<=int_prev_eop_seg_no) && int_frame_in_progress_reg1[k]) //this if for back-to-back pfc frames, using the prev packet status till the current segment
          begin
            int_inframe_mask_reg1[k][i]      <= 1'b0;
          end
          else if((i<=int_eop_seg_no[k]) && (i>=k)) //for the current segment pfc packet and above segments(till the eop)
          begin
            int_inframe_mask_reg1[k][i]      <= 1'b0;
            if(int_rx_eop[i])
            begin
              int_frame_in_progress_reg1[k]    <= 1'b0;
            end
          end
        end
      end
      else if(int_rx_valid && ~(|int_rx_eop)) //for the clocks with out sop/eop
      begin
        if(int_frame_in_progress_reg1[k])
          int_inframe_mask_reg1[k]      <= {AIB_LANES{1'b0}};
        else
          int_inframe_mask_reg1[k]      <= {AIB_LANES{1'b1}};
      end
      else if(int_rx_valid)     //for cycles with eop and no Pause packets, can be other data packets
      begin
        int_inframe_mask_reg1[k]      <= {AIB_LANES{1'b1}};
	      for (int i=0; i<AIB_LANES; i=i+1) begin
          if(int_frame_in_progress_reg1[k] && (i<=int_prev_eop_seg_no))
          begin
            int_inframe_mask_reg1[k][i]      <= 1'b0;
            if(int_rx_eop[i])
            begin
              int_frame_in_progress_reg1[k]    <= 1'b0;
            end
          end
        end
      end
    end
  end //end of for
  endgenerate

generate
if (AIB_LANES == 16)
begin : ETH_400G
  always_ff @(posedge clk_i) begin
    if (~srst_n_i)
      int_inframe_mask_comb_reg2 <= {AIB_LANES{1'b0}};
    else
      int_inframe_mask_comb_reg2 <= int_inframe_mask_reg1[0]  & int_inframe_mask_reg1[1]  & int_inframe_mask_reg1[2]  & int_inframe_mask_reg1[3]  &
                                    int_inframe_mask_reg1[4]  & int_inframe_mask_reg1[5]  & int_inframe_mask_reg1[6]  & int_inframe_mask_reg1[7]  &
                                    int_inframe_mask_reg1[8]  & int_inframe_mask_reg1[9]  & int_inframe_mask_reg1[10] & int_inframe_mask_reg1[11] &
                                    int_inframe_mask_reg1[12] & int_inframe_mask_reg1[13] & int_inframe_mask_reg1[14] & int_inframe_mask_reg1[15] ;
  end  
end  
else if (AIB_LANES == 8)
begin : ETH_200G
  always_ff @(posedge clk_i) begin
    if (~srst_n_i)
      int_inframe_mask_comb_reg2 <= {AIB_LANES{1'b0}};
    else
      int_inframe_mask_comb_reg2 <= int_inframe_mask_reg1[0]  & int_inframe_mask_reg1[1]  & int_inframe_mask_reg1[2]  & int_inframe_mask_reg1[3]  &
                                    int_inframe_mask_reg1[4]  & int_inframe_mask_reg1[5]  & int_inframe_mask_reg1[6]  & int_inframe_mask_reg1[7]  ;
  end  
end  
else if (AIB_LANES == 4)
begin : ETH_100G
  always_ff @(posedge clk_i) begin
    if (~srst_n_i)
      int_inframe_mask_comb_reg2 <= {AIB_LANES{1'b0}};
    else
      int_inframe_mask_comb_reg2 <= int_inframe_mask_reg1[0]  & int_inframe_mask_reg1[1]  & int_inframe_mask_reg1[2]  & int_inframe_mask_reg1[3]  ;
  end  
end  
else if (AIB_LANES == 2)
begin : ETH_50G
  always_ff @(posedge clk_i) begin
    if (~srst_n_i)
      int_inframe_mask_comb_reg2 <= {AIB_LANES{1'b0}};
    else
      int_inframe_mask_comb_reg2 <= int_inframe_mask_reg1[0]  & int_inframe_mask_reg1[1];
  end  
end  
else 
begin : ETH_25G
  always_ff @(posedge clk_i) begin
    if (~srst_n_i)
      int_inframe_mask_comb_reg2 <= {AIB_LANES{1'b0}};
    else
      int_inframe_mask_comb_reg2 <= int_inframe_mask_reg1[0];
  end  
end  
endgenerate  

always_ff @(posedge clk_i) begin
  if (~srst_n_i)
	begin
	  int_rx_valid_r1        <= 'h0 ;
	  int_rx_valid_r2        <= 'h0 ;
	end
  else
	begin
	  int_rx_valid_r1        <= int_rx_valid;
	  int_rx_valid_r2        <= int_rx_valid_r1;
	end
end

always_ff @(posedge clk_i) begin
  if (~srst_n_i)
      begin
          int_rx_inframe_r1      <= 'h0; 
          int_rx_data_r1         <= 'h0;
          int_rx_sop_r1          <= 'h0; 
          int_rx_eop_r1          <= 'h0; 
          int_rx_empty_r1        <= 'h0;
          int_rx_error_r1        <= 'h0;
          int_rx_fcs_error_r1    <= 'h0; 
	  		  int_rx_status_r1       <= 'h0;
          int_rx_ptp_data_r1     <= 'h0;
          //
          int_rx_inframe_r2      <= 'h0; 
          int_rx_data_r2         <= 'h0;
          int_rx_sop_r2          <= 'h0; 
          int_rx_eop_r2          <= 'h0; 
          int_rx_empty_r2        <= 'h0;
          int_rx_error_r2        <= 'h0;
          int_rx_fcs_error_r2    <= 'h0; 
	  		  int_rx_status_r2       <= 'h0;
          int_rx_ptp_data_r2     <= 'h0;
      end
     else begin
          int_rx_inframe_r1      <= int_rx_inframe; 
          int_rx_data_r1         <= int_rx_data;
          int_rx_sop_r1          <= int_rx_sop; 
          int_rx_eop_r1          <= int_rx_eop; 
          int_rx_empty_r1        <= int_rx_empty;
          int_rx_error_r1        <= int_rx_error;
          int_rx_fcs_error_r1    <= int_rx_fcs_error; 
	  			int_rx_status_r1       <= int_rx_status;
          int_rx_ptp_data_r1     <= int_rx_ptp_data;
          int_rx_inframe_r2      <= int_rx_inframe_r1; 
          int_rx_data_r2         <= int_rx_data_r1;
          int_rx_sop_r2          <= int_rx_sop_r1; 
          int_rx_eop_r2          <= int_rx_eop_r1; 
          int_rx_empty_r2        <= int_rx_empty_r1;
          int_rx_error_r2        <= int_rx_error_r1;
          int_rx_fcs_error_r2    <= int_rx_fcs_error_r1; 
	  			int_rx_status_r2       <= int_rx_status_r1;
          int_rx_ptp_data_r2     <= int_rx_ptp_data_r1;
    end
end //always

	assign  o_rx_mac_inframe    = forward_user_rx_pause_reg ? int_rx_inframe_r2 : (int_rx_inframe_r2 & int_inframe_mask_comb_reg2);
	assign  o_rx_mac_valid      = int_rx_valid_r2;
	assign  o_rx_mac_status     = int_rx_status_r2;
	assign  o_rx_mac_fcs_error  = int_rx_fcs_error_r2;
	assign  o_rx_data_out       = int_rx_data_r2;
	assign  o_rx_mac_empty      = int_rx_empty_r2;
	assign  o_rx_mac_error      = int_rx_error_r2;
	assign  o_rx_mac_ptp_data   = int_rx_ptp_data_r2;

endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "K8GKddhxiK6cM0w3TyMOel1wJnGbgFraLLVUus4+OR4vUEdp2Fhq5vNwvX+OmHL9oxdNP+7xqbxBNfVqvi9oIk65u0sJFF5xGWUegWZfixjDd+/eISNj8dSYnEHfpe3nPN/xZk7LT8VIgZeENYKak2sGMthVw8BUD7blolnfyoB/o+Ce9ZPpdXyMuWrKKcx844QiriZ6vjU5HW7B1RlN1bl5DgZjn4Ni5c5rF+VjGOLxrnbJ2qsjtAfTqMU58ffWy17etku7gnYlyL50msdEcyekavkEEAp5sJWvhZg52drhQmgY+K2k54j3CLSGushNak7Ns7nwG57mpi3oek/Ncl4xwr9+ALycQL8MkqWkNkZWqkLALBmW8Qrhr+gDzkDp/O5aFtJ6o1JNIzOU5Ig+uQ/j42DUOgTzS/vExQL81UxIZKZ13WcejiyAsvtHImtYKtPU/wTj6bDTQ5KaKVtB41fF0eLij059g9H+CSaD5lD+/qytVp4s8VQq419dGh7v+FS/wmxjnp6sNIyN5Ghsc492gbdihf1GmzvLIw4+WA5l4NWUBI0Ime0zTEMZVtVm9MrHzsYBVD1NUhXqOB08AZaDFzr0Ld6C0Bd4ESjEUomNjSbokcpgRB/KKdnDzFI8YHjPzZkBsd9ya7408VkwhfSBNMDwYaoaNHZM3l5L94iD9SjaIxWyygnXN1FZmrUFIeSOIWuXwgyZj5tRjMeEPiTwlbVltE4ibwdQhQY71cGwipigP3kvJvW41Z6WTov0VsctRD8bpRCqAoNh2/cQfp3k8qNLwIrkLEEE+UngCrtnLvlhoj3mQXzum7UA4GVosDYr/tLC6gm5SA2X/TcUPPc7bxbjCy7Ns9LB1RhygHiXZkHNK0vdpeCNrL5KiqjfNp6cqg9ecBDGgsVTMu93kRUulSrI5jElxXGzYFYdPQyqIdlpfBfEqzhII37OYKNgH0zwRMSyKbuAtHqYYNY4GolnRGsuz2uLA2nU2udAUvg79z9yhiqQG+dv/SkWC0P+"
`endif