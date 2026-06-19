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


//=============================================================================
//Description
//Generates RX MAC interface data from 80 bit parallel data from MAIB
//=============================================================================
//Declaration

//synthesis translate_off
`timescale 1ns / 1ps
//synthesis translate_on

module eth_f_dp_mapping_rx
import eth_f_package::*;
#(
    parameter   LANES                   =   4,
    parameter   DATA_RATE               =   "100G"
)
(
    // MAC Interface
    output  logic                          o_tx_ready,
    output  logic   [LANES-1:0][63:0]      o_rx_data,
    output  logic   [LANES-1:0][2:0]       o_rx_empty,
    output  logic   [LANES-1:0]            o_rx_fcs_error,
    output  logic   [LANES-1:0][1:0]       o_rx_error,
    output  logic   [LANES-1:0][2:0]       o_rx_status,
    output  logic   [LANES-1:0]            o_rx_inframe,
    output  logic                          o_rx_valid,
    output  logic                          o_rx_pause,
    output  logic   [7:0]                  o_rx_pfc,

    //PCS Interface
    output logic    [LANES-1:0][63:0]      o_rx_mii_d,
    output logic    [LANES-1:0][7:0]       o_rx_mii_c,
    output logic                           o_rx_mii_valid,
    output logic                           o_rx_mii_am_valid,
    output logic                           o_tx_mii_ready,

    //PCS66 Interface
    output logic    [LANES-1:0][65:0]      o_rx_pcs66_d,
    output logic                           o_rx_pcs66_valid,
    output logic                           o_rx_pcs66_am_valid,
    output logic                           o_tx_pcs66_ready,

    //Word align good
    output logic                           o_rx_word_align_good,
    // Deskew Interface
    output  logic   [LANES-1:0][77:0]      o_rx_data_to_dsk,
    output  logic   [LANES-1:0]            o_rx_aib_dsk,
    input   logic   [LANES-1:0][77:0]      i_rx_data_dsk_done,

    //80bit data from aib
    input   logic   [LANES*80-1:0]         i_rx_parallel_data
);


    logic   [LANES-1:0]                    o_rx_word_align_good_vec;
//=========================================================================
//Remap the RX output pins

//AIB decode 
genvar i;
generate
for (i=0; i<LANES; i=i+1) begin:aib_decoding
    assign o_rx_data_to_dsk[i] = {i_rx_parallel_data[((i*80)+40) +:39],i_rx_parallel_data[i*80+:39]};
    assign o_rx_aib_dsk[i]     = o_rx_data_to_dsk[i][EPRT_DESKEW]; 
end:aib_decoding
endgenerate


//Map the RX data interfaces
generate
for (i=0; i<LANES; i=i+1) begin:rx_mappings

  always_comb begin:rx_mac_client        
    o_rx_data[i]             =   {i_rx_data_dsk_done[i][EPRT_RX_DATA_1+:32],i_rx_data_dsk_done[i][EPRT_RX_DATA_0+:32]};
    o_rx_empty[i]            =   i_rx_data_dsk_done[i][EPRT_RX_EOP_EMPTY+:3];
    o_rx_inframe[i]          =   i_rx_data_dsk_done[i][EPRT_RX_INFRAME];
    if ((i % 2) == 0) 
    begin:i_zero 
      o_rx_fcs_error[i]      =   i_rx_data_dsk_done[i][EPRT_RX_FCS_ERROR];
      o_rx_error[i]          =   i_rx_data_dsk_done[i][EPRT_RX_ERROR+:2];
      o_rx_status[i]         =   i_rx_data_dsk_done[i][EPRT_RX_STATUS+:3];
    end:i_zero 
    else 
    begin 
	o_rx_fcs_error[i]      =   i_rx_data_dsk_done[i-1][EPRT_RX_FCS_ERROR];
	o_rx_error[i]          =   i_rx_data_dsk_done[i-1][EPRT_RX_ERROR+:2];
      	o_rx_status[i]         =   i_rx_data_dsk_done[i-1][EPRT_RX_STATUS+:3];



    //  o_rx_fcs_error[i]      =   1'b0;
    //  o_rx_error[i]          =   1'b0;
    //  o_rx_status[i]         =   1'b0;
    end 
  end:rx_mac_client

  always_comb begin:rx_mii
    for (int mii_bytes=0; mii_bytes<8; mii_bytes++) begin
      if (mii_bytes<4) begin
        o_rx_mii_d[i][8*mii_bytes+:8]           =   i_rx_data_dsk_done[i][9*mii_bytes+:8];
        o_rx_mii_c[i][mii_bytes]                =   i_rx_data_dsk_done[i][9*mii_bytes+8];
      end else begin
        o_rx_mii_d[i][8*mii_bytes+:8]           =   i_rx_data_dsk_done[i][3+9*mii_bytes+:8];
        o_rx_mii_c[i][mii_bytes]                =   i_rx_data_dsk_done[i][3+9*mii_bytes+8];
      end
    end
  end

  always_comb begin:rx_pcs66
    o_rx_pcs66_d[i][0+:33]                       =   i_rx_data_dsk_done[i][EPRT_TX_PCS66_DATA_0+:33];
    o_rx_pcs66_d[i][33+:33]                      =   i_rx_data_dsk_done[i][EPRT_TX_PCS66_DATA_1+:33];
  end

  always_comb begin:word_align
    o_rx_word_align_good_vec[i]                  =   i_rx_data_dsk_done[i][EPRT_RX_WORD_ALIGN_GOOD]; // There are align good signals for each lane which will be asserted/deasserted at the same time
  end
end:rx_mappings
endgenerate


always_comb begin:skip_deskew_logic
  o_tx_ready             =   o_rx_data_to_dsk[0][EPRT_TX_READY];
end:skip_deskew_logic


always_comb begin:lane_independent_mapping
  //MAC PCS
  o_rx_valid             =   i_rx_data_dsk_done[0][EPRT_RX_VALID];
  //PCS
  o_rx_mii_valid         =   i_rx_data_dsk_done[0][EPRT_RX_VALID];
  o_rx_mii_am_valid      =   i_rx_data_dsk_done[0][EPRT_RX_AM_VALID];
  o_tx_mii_ready         =   i_rx_data_dsk_done[0][EPRT_TX_READY];
  //PCS66
  o_rx_pcs66_valid       =   i_rx_data_dsk_done[0][EPRT_RX_VALID];
  o_rx_pcs66_am_valid    =   i_rx_data_dsk_done[0][EPRT_RX_AM_VALID];
  o_tx_pcs66_ready       =   i_rx_data_dsk_done[0][EPRT_TX_READY];
  // word_align_good
  o_rx_word_align_good   =   &o_rx_word_align_good_vec;
end:lane_independent_mapping

generate
  if ( LANES != 1) begin:pause_pfc_mapping
      assign o_rx_pause   =   i_rx_data_dsk_done[1][EPRT_RX_PAUSE];
      assign o_rx_pfc[0]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC0];
      assign o_rx_pfc[1]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC1];
      assign o_rx_pfc[2]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC2];
      assign o_rx_pfc[3]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC3];
      assign o_rx_pfc[4]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC4];
      assign o_rx_pfc[5]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC5];
      assign o_rx_pfc[6]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC6];
      assign o_rx_pfc[7]  =   i_rx_data_dsk_done[1][EPRT_RX_PFC7];
  end //pause_pfc_mapping
  else
  ;
endgenerate

endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "K8GKddhxiK6cM0w3TyMOel1wJnGbgFraLLVUus4+OR4vUEdp2Fhq5vNwvX+OmHL9oxdNP+7xqbxBNfVqvi9oIk65u0sJFF5xGWUegWZfixjDd+/eISNj8dSYnEHfpe3nPN/xZk7LT8VIgZeENYKak2sGMthVw8BUD7blolnfyoB/o+Ce9ZPpdXyMuWrKKcx844QiriZ6vjU5HW7B1RlN1bl5DgZjn4Ni5c5rF+VjGOIWQVq72Hx1y32kY7WcgJMeqJ6bDGOxeMwYMBWk9hfnC/6pEaPXmYlGaiX8FV8CezS7E9IhtSWeaWt2/KEMm5iWkFa2L1Wxv91nOgpWc+vBisgpN1tNXqn523X+QzVr1q224QHfBu8ftM3CX+xM9a9gZJ6bpfKLV0FpKfIKI/spfAGxZpk02zWG5uX4zMfK+okij4FyZ/FsQDK8grvd+EJ8prBqHd/q4t91F8n6KIvq3nR2eVxJQReCGB1Mjo5LJ0eNOBt/+9EHrggbM/w6Uz3n6S0s5oYatVcXYsoZrSUwntkSuZeSESfEs+quB27oPx/SFGiYJ7FYYXlXgxPB49XfN1JI8AFe5FRce9KTpRFeEoVxQpxJXTTznsTa97jnq+lGBk/fo4kUoPX/oC1x2TRMmCAykFTXuAjt+JJ2/WNdze5IFRqukg3dmMLHuUVfWV0kz7R/K8NrZGzlxXb8PpP1fZFgqe6p6el1ARSogAPmcPkQsyfE2Oa+dLQaC6I8rT4GEu3syy2/L0U27GWLYwS2YXJHfkTesjZnNME32dPCwtvT5lsV+7eEjdXig3LVFw3xWJGlJBDb9OiU3lETGyF7OMestx7pJJ442VjnJvh1+Wbsm+iQYPYpkBk3kZSPkF/adCkqb6xqYmK9d081D4qIqlkn94b8EplpIPuQKw2SHbgtGR+dmfsFzRB8RH7014ZNPHAPljeVHN7/EYT7w3NxLlh5NK7gSfKTo3Jidup4CW7PvuUBAQ9R4qL7OLYFHME0U/S6xzBAj35SvYTNVQ5R"
`endif