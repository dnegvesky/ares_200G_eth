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


module descramble_new #(
    parameter PARAM_RATE_OP = 0,
              PARAM_MODE_OP = 1,
              INTF_DATA_WD = 1 << (PARAM_RATE_OP + 6),
              INTF_SYNC_WD = 1 << (PARAM_RATE_OP + 1)
              ) (
    // input
    input var logic tclk,
    input var logic rst_tclk,

    input var logic [INTF_DATA_WD-1:0] rx_mii_d_scr1,
    input var logic [INTF_SYNC_WD-1:0] rx_mii_sync_scr,
    input var logic rx_mii_vld,
    input var logic rx_mii_am,
    //output
    output var logic [INTF_DATA_WD-1:0] rx_mii_d_scr,
    output var logic [INTF_SYNC_WD-1:0] rx_mii_sync_rev,
    output var logic rx_mii_vld_rev,
    output var logic rx_mii_am_rev
 );

    logic [INTF_DATA_WD-1:0] rx_mii_d_scr1_d1;
    logic [INTF_SYNC_WD-1:0] rx_mii_sync_scr_d1;
    logic rx_mii_vld_d1;
    logic rx_mii_am_d1; 

    //========rx
    generate
    if (PARAM_MODE_OP == 2 || PARAM_RATE_OP == 3 || PARAM_RATE_OP == 4 ) begin:FLEXE //FLEX or OTN_200G OTN_400G
	assign  rx_mii_d_scr = rx_mii_d_scr1;
        assign  rx_mii_sync_rev = rx_mii_sync_scr;
        assign  rx_mii_am_rev = rx_mii_am;
	assign  rx_mii_vld_rev = rx_mii_vld;

    end
    else begin: OTN
        case (PARAM_RATE_OP)
        0: begin: descrambler_64 //25G
            alt_e2550_descram64_hn  descram64( //SIM.EMULATE
                .clk (tclk),
                .din (rst_tclk ? '0 : rx_mii_d_scr1_d1),
                .din_valid (rst_tclk ? '0 : rx_mii_am_d1 ? '0 : rx_mii_vld_d1),
            
                // outputs
                .dout (rx_mii_d_scr),
                .dout_valid (rx_mii_vld_rev)
            );
        end
        1: begin: descrambler_128 //50G
            alt_e2550_descram128_hn  descram128( //SIM.EMULATE
                .clk (tclk),
                .din (rst_tclk ? '0 : rx_mii_d_scr1_d1),
                .din_valid (rst_tclk ? '0 : rx_mii_am_d1 ? '0 : rx_mii_vld_d1),
            
                // outputs
                .dout (rx_mii_d_scr),
                .dout_valid (rx_mii_vld_rev)
            );
        end
        2: begin: descrambler_256 //100G
            alt_e2550_descram256_hn  descram256( //SIM.EMULATE
                .clk (tclk),
                .reset(rst_tclk),
                .din (rst_tclk ? '0 : rx_mii_d_scr1_d1),
                .din_valid (rst_tclk ? '0 : rx_mii_am_d1 ? '0 : rx_mii_vld_d1),
            
                // outputs
                .dout (rx_mii_d_scr),
                .dout_valid (rx_mii_vld_rev)
            );
        end
        endcase

	 always @ (posedge tclk) 
	 begin
	    rx_mii_d_scr1_d1   <= rx_mii_d_scr1;
	    rx_mii_sync_scr_d1 <= rx_mii_sync_scr;
	    rx_mii_vld_d1      <= rx_mii_vld;
	    rx_mii_am_d1       <= rx_mii_am;
	 end

        always @ (posedge tclk)
        begin
            rx_mii_sync_rev <= rx_mii_sync_scr_d1;
            rx_mii_am_rev <= rx_mii_am_d1;
        end

    end
    endgenerate
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAoOU5y8EoWCCSOxQXawHZUKQyV+Ycl0ofOc2HGXj7nnQPM9M37NxUdsNWvjd5iICJETy8HmK7oR1M1BhoYVfytyyG00FmMpjoOVRMEloSr2GdYgjWOz3ylIYY3LLtybfXiGTS3zuc7VZzzB/tHRxOZ+jsaiVwUcw1xUmZh4wb3dqlYnxH1hse9EoUfSFMKa4DQzT6j5T3TtE/Vyec4iJTAwnUjxySoU3mAN/SV7Va6LXFy1Jy7q1XUKxK+uTXSKSKxosYkWn3Xu8cbeBgaX/JRv7nvNr+oDppmsftOSYOV3m+jznhSetIKY7U8bJ9n90L8A3zJcufoalMheuMlkNjJFgqqo/6+Mbbkctj72hdNgfDGtBCdQ8Rf0Toxpn7yUDGhI2YWvapC0hu1/fr80qIG9ZpujDccIzqMLwdbjqXSNIwl4u5Sqkv1E/Q+QVzTBlCz2ezhaLhDWrOiIOvmrLUKPnezQDOypzUT5zSrsyR1kLNrb1Vu72MD/xBVYKiKmq56Wt7pkfvhB53eci8Whk8q+LcyvGD/Lr18AyFKqS2EldQ6JzSVV5IyoxYIC/Q5ASoRzUIIwQV6zgmkpsF6puE5qM/ORMmZLp7O7ShzcndNzCQ9Fd4H+gZTekCansowOW1vGOx8j9k8mm3F7Tc1eSElsaZJwcurXf45FJokY5vgxgYueTGauIlXS0qDALuIVxc/9F5tziOiN/5K8jv5e/EAUd0TRzYwMCv4IPNu1gerQTN4IfLZ4udol+RXaDyr/2imEZlxwLu2WWN1wZy1aC/Gs"
`endif