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
// TX AVST to SEGMENT interface bit re-ordering
//------------------------------------------------------------------------------

`timescale 1ps/1ps

module eth_f_tx_avst_reverse #(
       parameter AIB_LANES         = 1
)(
input  [AIB_LANES*64-1:0]  i_tx_data_avst,
input  [AIB_LANES-1:0]     i_tx_inframe_avst,
input  [AIB_LANES*3-1:0]   i_tx_empty_avst,
input  [AIB_LANES-1:0]     i_tx_error_avst,
input  [AIB_LANES-1:0]     i_tx_skip_crc_avst,
output [AIB_LANES*64-1:0]  o_tx_data,
output [AIB_LANES-1:0]     o_tx_inframe,
output [AIB_LANES*3-1:0]   o_tx_empty,
output [AIB_LANES-1:0]     o_tx_skip_crc,
output [AIB_LANES-1:0]     o_tx_error
);

       eth_f_reverse_bytes #(
            .NUM_BYTES      (AIB_LANES*8)
       ) reverse_data_tx (
            .din(i_tx_data_avst),
            .dout(o_tx_data)
       );
       eth_f_reverse_3bits #(
            .NUM_SYMBOL     (AIB_LANES)
       ) reverse_empty_tx (
            .din(i_tx_empty_avst),
            .dout(o_tx_empty)
       );
       eth_f_reverse_bits #(
            .WIDTH      (AIB_LANES)
       ) reverse_inframe_tx (
            .din(i_tx_inframe_avst),
            .dout(o_tx_inframe)
       );
       eth_f_reverse_bits #(
            .WIDTH      (AIB_LANES)
       ) reverse_error_tx (
            .din(i_tx_error_avst),
            .dout(o_tx_error)
       );
       eth_f_reverse_bits #(
            .WIDTH      (AIB_LANES)
       ) reverse_skip_crc_tx (
            .din(i_tx_skip_crc_avst),
            .dout(o_tx_skip_crc)
       );

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "G5LSFfDtTOcWDhzVgKUQI/LZDGMtm1ADfTR0f6twomJCB/Va2OAD/PjvPNCPHOaETdJN7C/xLuvVF+RCUrKQ7+lRwOP/3Casl50GvCOl9KlEsFd+dxH3jZfKVFZN+JMsvLq9gYeCtbVQ+p82lFaAeHt9Jdj8iOol6g6PPB4+Are8AVHkwSKVEORdkY5ZOqTrs4BMnBjj7xhWAUGzZBkMljl3290UFFLNlsyHvroIPHByZq+prw50Ftb5E1EwpZGHUA1vvRL/+UaZE2EccFQg7Ab28lhe8PYSJvORP2V0055SskyPhtlo+mQxnX3qihjNDpc/oA4ZJSYzffYPNys5GrpvFGihrd1THVI1kSE3olfqSQadJT9h99CZlH5/Bd8yIlH3d0IMmYGt0GOLHOUKYXkIXkzjyf5MVr9fkI/8OZXkJcTp/rsHIBRAq/BOzrf8huRn7XmnYQ4f/aVjn5pfj6y+UWMB7NobjWoMBXTmbrMiNAhV29Eczn/ndBkmI2Dhd0S9bENMMvJRqSoVuCO0chZF4S3kgg8a/g1CgQY0lvCOdcV2p6rzZDA8aagc2DD5r6pp7MjvcsR4yHBeDmZ+zG8kJlxmN7ZmRWCWXkyCF9XX0Y2eCnTNFixGsisn9ky1zEFyR6PdgGshDLGPtX4Q33Hl2PzCgsBxTC+kk94Bf4Dw4/cZV2y91OL4Mq+mfuJVUXsULXvIKVIzuhVdih9girQOGOOpWrljYwdqU2LOZsOIpsQLE3pGHVKwDwWU/8frDAvhLx3e73r5CbfDQWoJvJVI2ExfN+otyNCjGCSqSUCy9nwaoRVPFKP6bVwu4b7bbfZ4S1X/33aRxrAESJHRGXGyeMfFa5BRXD0xQhM1wi+B2W0KsCK4/hduunaFZ87pnESmcFUKHCJJQRPRy+u7DbRxdPy0XqhTwTnmg3Vuslrd6WdK5yk2jPTZgl4AgTlvotGDV7kDXneJkuov8yAY1FKb1yEOmUVZP0sLiadeUF/Ahi2j8z3zJ5lxIq/pEzM3"
`endif