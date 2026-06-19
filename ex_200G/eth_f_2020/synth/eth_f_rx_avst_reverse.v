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


//------------------------------------------------------------------------------
// RX SEGEMNT to AVST interface bit re-ordering
//------------------------------------------------------------------------------

`timescale 1ps/1ps

module eth_f_rx_avst_reverse #(
       parameter AIB_LANES         = 1
)(
input  [AIB_LANES*64-1:0]  i_rx_data,
input  [AIB_LANES-1:0]     i_rx_inframe,
input  [AIB_LANES*3-1:0]   i_rx_empty,
input  [AIB_LANES*2-1:0]   i_rx_error,
input  [AIB_LANES-1:0]     i_rx_fcs_error,
input  [AIB_LANES*3-1:0]   i_rx_status,
output [AIB_LANES*64-1:0]  o_rx_data_avst,
output [AIB_LANES-1:0]     o_rx_inframe_avst,
output [AIB_LANES*3-1:0]   o_rx_empty_avst,
output [AIB_LANES-1:0]     o_rx_fcs_error_avst,
output [AIB_LANES*2-1:0]   o_rx_error_avst,
output [AIB_LANES*3-1:0]   o_rx_status_avst
);
       eth_f_reverse_bytes #(
            .NUM_BYTES      (AIB_LANES*8)
       ) reverse_data_rx (
            .din(i_rx_data),
            .dout(o_rx_data_avst)
       );
       eth_f_reverse_3bits #(
            .NUM_SYMBOL     (AIB_LANES)
       ) reverse_empty_rx (
            .din(i_rx_empty),
            .dout(o_rx_empty_avst)
       );
       eth_f_reverse_bits #(
            .WIDTH      (AIB_LANES)
       ) reverse_inframe_rx (
            .din(i_rx_inframe),
            .dout(o_rx_inframe_avst)
       );
       eth_f_reverse_2bits #(
            .NUM_SYMBOL     (AIB_LANES)
       ) reverse_error_rx (
            .din(i_rx_error),
            .dout(o_rx_error_avst)
       );
       eth_f_reverse_bits #(
            .WIDTH      (AIB_LANES)
       ) reverse_fcs_rx (
            .din(i_rx_fcs_error),
            .dout(o_rx_fcs_error_avst)
       );
       eth_f_reverse_3bits #(
            .NUM_SYMBOL     (AIB_LANES)
       ) reverse_status_rx (
            .din(i_rx_status),
            .dout(o_rx_status_avst)
       );

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "K8GKddhxiK6cM0w3TyMOel1wJnGbgFraLLVUus4+OR4vUEdp2Fhq5vNwvX+OmHL9oxdNP+7xqbxBNfVqvi9oIk65u0sJFF5xGWUegWZfixjDd+/eISNj8dSYnEHfpe3nPN/xZk7LT8VIgZeENYKak2sGMthVw8BUD7blolnfyoB/o+Ce9ZPpdXyMuWrKKcx844QiriZ6vjU5HW7B1RlN1bl5DgZjn4Ni5c5rF+VjGOKNo/LRjHCTR06X5tNT33Smy9o2FtJQj4M7xZQogtoxM1LgHo360Rt5b/dEebA2xQRA8VqXkIyE9yKi+qThmBtWAGcnudeUwp9cpxeQR/fw1ikgWH09gWzj7rxlrGv5K5KVglcnlkAI4OOrSo8s/5QSZ9v8MiJW2JFDjaMSssS/zBYpyYrs96ErWAZhG21LTECX0N7n7OidZwFMB6GT65DGnz3uiRt3tqz1ba4lTqhcjHGxkkPgPzP8JEuxxRGUVz9Yl5uz3ZVq1bYjsgnT9eVk/4hSM34AfUBnOXmXFnneznbxTISMNO7Q7+zqKHiDmOSqOo00TBWLGxSs6KPUfV99+1g0dRhwz0sbI2DeF0ddHC4R71d15j+/9f7OhYGcJTGef/9+b7NZcuyNXrYqoX1cVE3jPDtv3PJsHBy8pCqti1syPUrs22p12JW+/rn5GZYWQWlcG5teqyYxirjQlTID96LpGevS4/mdbbzyK7Sot1+aNE122GUfAkdSwGa28nojIshpi+XqhyaY/kQAS0YarJGguks7Fm+DNFqTXa0OoZMkDXMfrdk9ZBwZ1CjARlDS16usZ/kTNSzzFYxfrmK7PWHplPQ2VLUFqSDgRmmxh5ruCf5fvV6vcdjDcM1okolKEetyvGeUW9TpFe4/8RsvHxvEaxW1UPlE3lzf+WHSX+azmCMoEFUcxT5WLX3xWEqwpGQBQP7Lb/yx6WDwcFVTHC6cbWIr6QYZw8PmPaV4wj0mPyQWLSsZGCXPgDGKJQfK8oySfGB0uWawOPuzrmDP"
`endif