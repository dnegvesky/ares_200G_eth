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


/*************************************************************************************************************
eth_f_reset_controller.sv
 
Function :  
combines hard resets and soft resets
 
// All resets in this module are active high
**************************************************************************************************************/
// synthesis translate_off
`timescale 1ns / 1ps
// synthesis translate_on

module eth_f_reset_logic
#(	
	parameter NUM_CHANNELS = 1,
	parameter SIM_EMULATE = 1
)
(
    // User hard Reset signals
    input wire 			   i_rst, // User reset (~i_rst_n) Resets Transcivers, EHIP
    input wire 			   i_tx_rst, // User reset (~i_tx_rst_n) Resets EHIP TX
    input wire 			   i_rx_rst, // User reset (~i_rx_rst_n) Resets EHIP RX
    
    // Soft CSR reset signals
    input wire 			   i_soft_tx_rst, 
    input wire 			   i_soft_rx_rst,
    input wire 			   i_soft_sys_rst, 

    // Output
    output wire        o_tx_dp_rst, // Reset TX datapath 
    output wire        o_rx_dp_rst // Reset RX datapath    
     
);
   
assign o_tx_dp_rst    = i_rst | i_tx_rst | i_soft_sys_rst | i_soft_tx_rst;
assign o_rx_dp_rst    = i_rst | i_rx_rst | i_soft_sys_rst | i_soft_rx_rst;

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "K8GKddhxiK6cM0w3TyMOel1wJnGbgFraLLVUus4+OR4vUEdp2Fhq5vNwvX+OmHL9oxdNP+7xqbxBNfVqvi9oIk65u0sJFF5xGWUegWZfixjDd+/eISNj8dSYnEHfpe3nPN/xZk7LT8VIgZeENYKak2sGMthVw8BUD7blolnfyoB/o+Ce9ZPpdXyMuWrKKcx844QiriZ6vjU5HW7B1RlN1bl5DgZjn4Ni5c5rF+VjGOJ+bZAzbS8nQSNtN9OM5niPTsQ0QAw6Vyo8rLbfwFprzJk9qrkX0z0DFdZuQayas8oeoZ/MHrO6WccERlvSfMvybExDTBz+BcptbtZftq6Q5eWZrBw+VkYvzDyvV0OrC8T/xh7qVBxXDSYb2UlGS0m3GV0vzaAKDxOkaFggquat0cREV1xiNApjmqr1CyTpHn6y0g2EHDyXDvfarGQA2lgiNhafXBC7TAnUbOabUHV6vGh1JSPOO+7rzRGpqdZytGzPBSwatmPEBJtwycY9PQ1hBdrN1tBI6QjIaKAzbw14k7p2qojoPvkA5lIBggK6iEcOxe0JSRgH4L5PMUSrVvDmmVZEXKY291AlX2DVvZnhzQZtQGSmf9BuiwG17i6gvFXS6D/DmipEWdkYPhsYEJQw4xaYywxAnYgeT9AOjOtjqfjv16LT4V2KG53T19Fak3IpGVGbr1ZHwR0j4To0wGkYNYNVxBiSA8uHc9NzQNdEoaY9E5+45Je48EqSK1YwrDGaTcOdnO5Mh96Enh97mz5v6B1Ztcq6CdIzc4D9AqkGGujQSfXwxTWCTbRxGRq43qjSn0AzaU/5bLoO5meq/E25Ky5mkCx8LbwSNZCcP3WusTWxn623+j28HC8hTSPzRe2YpEvTqCUHMfaLNdB5pjxUOcPs4FGV/U/UHVzKtK0PCir/rjizYDcqVHffvYmwcR8OcJ/A1+iJ/ggNKnWlB+ufAi6G+WcPfOF8yZidDGGqHbilPlEQh6Ml0MTO1K70GImU+VAMwI9CRZbWn0EY1SZ4"
`endif