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



`default_nettype none
module rmii

    import gdr_pkt_pkg::*;
    
   (
    input  var logic tclk,
    input  var logic rst,

    input  var PCS_D_16_WRD_s rx_mii_d,
    input  var PCS_SYNC_16_WRD_s rx_mii_sync,
    input  var PCS_C_16_WRD_s rx_mii_c,
    input  var logic rx_mii_vld,
    input  var logic rx_mii_am,

    output var PCS_D_16_WRD_s [1:0] rmii_dscr_d,
    output var PCS_C_16_WRD_s [1:0] rmii_dscr_c,
    output var PCS_SYNC_16_WRD_s [1:0] rmii_dscr_sync,
    output var logic rmii_dscr_vld
    );

    logic [15:0] rst_reg;
    logic 	 rst_c1_tclk, rst_c2_tclk;
    
    always_ff @(posedge tclk) begin
	rst_c1_tclk <= rst;
	rst_c2_tclk <= rst_c1_tclk ;	
    end
    
    // Generate arrays of reset to be used in submodule
    always_ff @(posedge tclk) begin
	rst_reg <= '{default:rst_c2_tclk};
    end
    //----------------------------------------------------------------------------------------

    (* preserve_syn_only *) PCS_D_16_WRD_s rx_mii_d_c1, rx_mii_d_c2;
    
    (* preserve_syn_only *) PCS_C_16_WRD_s rx_mii_c_c1, rx_mii_c_c2;

    (* preserve_syn_only *) PCS_SYNC_16_WRD_s rx_mii_sync_c1, rx_mii_sync_c2;

    logic rvld, rvld_c1, rvld_c2, rtoggle, rtoggle_c1, rtoggle_c2, dscr_vld_c1,
	  dscr_vld_c2, dscr_vld_c3;
    
    logic [15:0] rtoggle_array, rtoggle_array_c1, rtoggle_array_c2, rvld_array,
		 rx_mii_vld_array_c1, rx_mii_vld_array_c2, rx_mii_am_c1, rx_mii_vld_c2,
		 rmii_vld, rmii_am;

    PCS_D_16_WRD_s [1:0] rmii_dscr_d_ld;
   
    PCS_C_16_WRD_s [1:0] rmii_dscr_c_ld;
   
    PCS_SYNC_16_WRD_s [1:0] rmii_dscr_sync_ld;
   
    logic 	 rmii_dscr_vld_ld;
   
      
    always_comb begin
	rvld = rx_mii_vld & !rx_mii_am;
	rvld_array = {16{rvld}};	
    end

    

    always_comb begin
	dscr_vld_c1 = rtoggle_c1 & rvld_c1;
    end
    
    always_ff @(posedge tclk) begin
		
	rtoggle_c1 <= rtoggle;	
	rtoggle_array_c1 <= rtoggle_array;
	
	

	
	dscr_vld_c2 <= dscr_vld_c1;
	
	rtoggle_c2 <= rtoggle_c1;
	rtoggle_array_c2 <= rtoggle_array_c1;
	


	dscr_vld_c3 <= dscr_vld_c2;	
    end // always_ff @ (posedge tclk)

    // pipe1 rx data
    always_ff @(posedge tclk) begin
	rx_mii_vld_array_c1 <= rvld_array;
	rvld_c1             <= rvld;
	
	for (int i = 0; i < 16; i++) begin
	    if (rvld_array[i]) begin
		rx_mii_d_c1.data[i]      <= rx_mii_d.data[i];
		rx_mii_c_c1.ctl[i]       <= rx_mii_c.ctl[i];
		rx_mii_sync_c1.sync[i]   <= rx_mii_sync.sync[i];
	    end
	end // for (int i = 0; i < 16; i++)
    end

    // pipe1 rx data
    always_ff @(posedge tclk) begin
	rx_mii_vld_array_c2 <= rx_mii_vld_array_c1;
	rvld_c2             <= rvld_c1;
	
	for (int i = 0; i < 16; i++) begin
	    if (rx_mii_vld_array_c1[i]) begin
		rx_mii_d_c2.data[i]      <= rx_mii_d_c1.data[i];
		rx_mii_c_c2.ctl[i]       <= rx_mii_c_c1.ctl[i];
		rx_mii_sync_c2.sync[i]   <= rx_mii_sync_c1.sync[i];	
	    end
	end
    end
    
    always_ff @(posedge tclk) begin
	if (rvld_c1) begin
	    rtoggle       <= !rtoggle;
	    rtoggle_array <= ~rtoggle_array;
	end
	
	if (rst_reg[0]) begin
	    rtoggle       <= '0;
	    rtoggle_array <= '0;
	end
    end // always_ff @ (posedge tclk)

    logic ld_data, ld_data_c1, ld_data_c2, ld_data_extend;
    
    always_comb begin
	// ld data
	//ld_data = rtoggle & rvld_c1 & rvld_c2;
	ld_data = rtoggle & rvld_c1 ;
    end

    always_ff @(posedge tclk) begin
	ld_data_c1 <= ld_data;
	ld_data_c2 <= ld_data_c1;
    end

    always_comb begin
	ld_data_extend = ld_data_c1 | ld_data_c2;
	rmii_dscr_vld_ld  = ld_data_extend;
    end
    
    always_ff @(posedge tclk) begin	
	for (int i = 0; i < 16; i++) begin
	    /*
	    if (rtoggle_array[i]       & 
		rx_mii_vld_array_c1[i] & 
		rx_mii_vld_array_c2[i]   ) begin*/
	    if (rtoggle_array[i]       & 
		rx_mii_vld_array_c1[i]   ) begin
		rmii_dscr_d_ld[0].data[i] <= rx_mii_d_c2.data[i];
		rmii_dscr_d_ld[1].data[i] <= rx_mii_d_c1.data[i];

		rmii_dscr_c_ld[0].ctl[i] <= rx_mii_c_c2.ctl[i];
		rmii_dscr_c_ld[1].ctl[i] <= rx_mii_c_c1.ctl[i];
		
		rmii_dscr_sync_ld[0].sync[i] <= rx_mii_sync_c2.sync[i];
		rmii_dscr_sync_ld[1].sync[i] <= rx_mii_sync_c1.sync[i];
	    end
	end
    end

    always_ff @(posedge tclk) begin
       rmii_dscr_d <= rmii_dscr_d_ld;
       rmii_dscr_c <= rmii_dscr_c_ld;
       rmii_dscr_sync <= rmii_dscr_sync_ld;
       rmii_dscr_vld  <= rmii_dscr_vld_ld;
    end
   
endmodule // rmii
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "1IvCnct2QrVsLQsJMJ+F+xsg2QK5HwbXZruZH1MbwNWiObP6104lMsXS5X6rp9neBjc4ByRo0xqVF/9lJ8xvKRimsJAj/4q043nh8BwGoiXWBqhVbG+f4jfWJvKcDOlwltBJBPVqd/t7AOQ1R1PmOAxsGPMpfUUFZowoo3XKzfOtP1EGUiSXk4W076ljb0Fx1ZHpFCidLwVBs3/ASWjAGZW4pQzHue8FgI5MVM8g4eZxjvMTKNzvXMJT/qvyjloZqfnBtupeQJL3CfIXskoVwl3Ev3Tr/C5RIajyGqi3KQPLH3okPjoqlhND1CklicR/qZbnXRapL81zl6pkyuVWIJn1CtS/2u720KZYoYQBSNFQigxrOC8YnzyAoKDewEITRzOzCR5l34D3WB8HxzN9h4RCGwMDvOs/s/H3W+9oCeQ1lJ2r0AXAiZQwcNW7cml3YrIFSh3f352ZDbH5Nv6qLIQiSLD/+JRhN3EIGs19kL9Wwt5DNb8pJWDU7TuOrWT+5Xz2UVUWm8CFXYzwlbubgltVyCyJZ27MrKiPrbekC0gXyR7XL/TJ1N+yMVxmdFsh2C4RtDJm0ZCgLdL1RGh+z0jnzeJIGzr4b48K9Plma0HoUU7LhecPTyl2Y9Ev4tjPFwf6t7PyITWJasuXFLcVeT/y88OwQqcH4SygjulfaLYSsPwl/QHnazNzmS/e8SOk6mOa4lhzBHQDwzuWQ9OTZQmUADFWFtUWK2QafBMJSDA5IKps+SaBGZ4g+K36C0gbgvlp0dbqEbd0ROGchm9YDJNsWD5ryWJP4Ct9xfTf7i67/OEY/N4h+TaPKcCd7jI2r/PHz/+yHLSyY7rsTSCSIJkSrnPf3pJbRi3BcH1CvVvxnGc/7B4t09qmi5hvzTqEj5Y/m3kkEtQgXbQY/lCYhrFM9dYnkDV2DSpF88kY5889f0fqNfxpBi8XLAuunpo2r6ZJvTRvMFbfbPI/CsJy/VRbYffRvDIYP4L0HpoBj0GK4c51qWKsjsKt4UUkQaMw"
`endif