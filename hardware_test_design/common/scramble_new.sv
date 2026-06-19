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


module scramble_new #(
    parameter PARAM_RATE_OP = 0,
              PARAM_MODE_OP = 1,
              PARAM_EHIP_RATE = 1,
              INTF_DATA_WD = 1 << (PARAM_RATE_OP + 6),
              INTF_SYNC_WD = 1 << (PARAM_RATE_OP + 1)
) (
    // input
    input var logic tclk,
    input var logic rst_tclk,

    input var logic [INTF_DATA_WD-1:0] tx_mii_d,
    input var logic [INTF_SYNC_WD-1:0] tx_mii_sync_rev,
    input var logic tx_mii_vld_rev,
    input var logic tx_mii_am_rev,

    // output
    output var logic [INTF_DATA_WD-1:0] tx_mii_d_scr,
    output var logic [INTF_SYNC_WD-1:0] tx_mii_sync_scr,
    output var logic tx_mii_vld,
    output var logic tx_mii_am
 ); 

    logic [INTF_SYNC_WD-1:0] tx_mii_sync_scr1;
    logic tx_mii_vld_scr;
    logic tx_mii_am_scr;
    logic tx_mii_vld_reg;
    logic tx_mii_vld_reg2;

    //========tx
    generate
    if (PARAM_MODE_OP == 2 || PARAM_RATE_OP == 3 || PARAM_RATE_OP == 4 ) begin:FLEXE //FLEX or OTN_200G or OTN_400G
       always @ (posedge tclk) begin
         if (rst_tclk) begin
             tx_mii_d_scr     <= '0;
             tx_mii_sync_scr  <= '0;
             tx_mii_vld       <= '0;
             tx_mii_am        <= '0;
         end
         else begin
             tx_mii_d_scr     <= tx_mii_d;
             tx_mii_sync_scr  <= tx_mii_sync_rev;
             tx_mii_vld       <= tx_mii_vld_rev;
             tx_mii_am        <= tx_mii_am_rev;
         end
       end
    end
    else begin: OTN
      case (PARAM_RATE_OP)
      0 : begin: scrambler_64 //10G & 25G
          alt_e2550_scram64_hn  scram64( //SIM.EMULATE
              .clk (tclk),
              .din (rst_tclk ? '0 : tx_mii_d),
              .din_valid (rst_tclk ? '0 : tx_mii_am_rev ? '0 : tx_mii_vld_rev),

              // outputs
              .dout (tx_mii_d_scr),
              .dout_valid (tx_mii_vld_scr)
          );
      end
      1 : begin: scrambler_128 //50G
          alt_e2550_scram128_hn  scram128( //SIM.EMULATE
              .clk (tclk),
              .din (rst_tclk ? '0 : tx_mii_d),
              .din_valid (rst_tclk ? '0 : tx_mii_am_rev ? '0 : tx_mii_vld_rev),

              // outputs
              .dout (tx_mii_d_scr),
              .dout_valid (tx_mii_vld_scr)
          );
      end
      2 : begin: scrambler_256 //100G
          alt_e2550_scram256_hn  scram256( //SIM.EMULATE
              .clk (tclk),
              .reset(rst_tclk),
              .din (rst_tclk ? '0 : tx_mii_d),
              .din_valid (rst_tclk ? '0 : tx_mii_am_rev ? '0 : tx_mii_vld_rev),

              // outputs
              .dout (tx_mii_d_scr),
              .dout_valid (tx_mii_vld_scr)
          );
      end
      endcase

      always @ (posedge tclk)
      begin
	  tx_mii_vld_reg <= tx_mii_vld_rev;
	  tx_mii_vld_reg2 <= tx_mii_vld_reg;
          tx_mii_sync_scr1 <= tx_mii_sync_rev;
          tx_mii_sync_scr <= tx_mii_sync_scr1;
          tx_mii_am_scr <= tx_mii_am_rev;
          tx_mii_am     <= tx_mii_am_scr;
      end

    	if (PARAM_EHIP_RATE == "40G")	
	      assign tx_mii_vld = tx_mii_vld_reg2;
        else 
	      // assign tx_mii_vld = tx_mii_vld_scr | tx_mii_am;
              assign tx_mii_vld = tx_mii_vld_reg2;

    end

    endgenerate
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "1IvCnct2QrVsLQsJMJ+F+xsg2QK5HwbXZruZH1MbwNWiObP6104lMsXS5X6rp9neBjc4ByRo0xqVF/9lJ8xvKRimsJAj/4q043nh8BwGoiXWBqhVbG+f4jfWJvKcDOlwltBJBPVqd/t7AOQ1R1PmOAxsGPMpfUUFZowoo3XKzfOtP1EGUiSXk4W076ljb0Fx1ZHpFCidLwVBs3/ASWjAGZW4pQzHue8FgI5MVM8g4eYpmibF6h93TPi+P/X4UQv2zC8+Of2ihfpkoeax2S3F6wbQ6tWNFqJroxKmgWHASkkc6T7TAutgxnA6D8TXxq0ergv9VesE45uDBwVp+WcPG8RpGOL2CNrwzD8aDpLOa/ME7T2zU6+wraur21Ab7TPyQn5AOZ+MAlqqLygb41moEtb8fKkBLxUGQ35f6AqiH3XnrrhzxB29oFS3dDk1xj1gQDx+gQl8JvHr14yR/mUMVCYmfHPI7FCx7Naf9aeHjPpMWN/q4jvY9emG3V7C5SImylEI+AM3CQOkTFe55m5oA7uSozLSOrUpunT/X10ONpXYcyacfNeoFEY2UMhIkKusB2KSgBgBpjGO3nrIegOd0enD1lunVulstNYwx1rFJSchE05eCPh4Wbd/h8MJEHv8AagYvxaTFDOdHCRU6DL0wGtolHFgx/JcDo0SnzBgSaTvc1L2t4wVWZ12zKq716KpOd86hWD0n9X7qsFrzlyvw9/hEbwq92DiEoTBNfdIOpAB1ML0jfIX4joEFELLbdrjzyIWIY+dcNAmfop3egFfXjfWRmJ2olmHnFHkzUDquGMan5dNr35c5nVMZMeJ4EEqWuGv+Km7I2pK/K+fEsNC1DheNwK7+BJKXgO22jwdu91P3YEoH0pmPse4ayx/+zJFnFEB/2QmPSAqLi2wlDef2EXvXZBADMFxZ+pR6YxgWp5dGJEHDw6bArLXQVY29x5FhN2yvdF4dMqjqt3orJ28zF2wpfE3povwSYerNKQS0HzYyGmkl4AWbowMJS9su8AH"
`endif