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





module eth_f_latency_measure (

        input logic                   i_clk_pll,
        input logic                   i_rst,
    
        //---MAC AVST---
		  input logic                   stat_lat_en,
        input logic                   stat_tx_lat_sop,
        input logic                   stat_rx_lat_sop,
		  input logic                   stat_cnt_clr,

        //---csr interface---
        output logic                   stat_lat_cnt_done,
		  output logic [7:0]             stat_lat_cnt
);



//---------------------------------------------

logic  stat_tx_lat_sop_sync,stat_rx_lat_sop_sync,stat_cnt_clr_sync,i_rst_sync,stat_lat_en_sync;
logic rst;
logic lat_cnt_en;
logic [7:0] lat_cnt;
logic lat_cnt_done;
logic stat_tx_lat_sop_sync_lat;
logic stat_rx_lat_sop_sync_lat,stat_rx_lat_sop_sync_lat1;


   eth_f_xcvr_resync_std #(
        .SYNC_CHAIN_LENGTH  (3),
        .WIDTH              (5),
        .INIT_VALUE         (0)
    ) stat_lat_clkpll_sync (
        .clk                (i_clk_pll),
        .reset              (1'b0),
        .d                  ({stat_tx_lat_sop,stat_cnt_clr,stat_rx_lat_sop,i_rst,stat_lat_en}),
        .q                  ({stat_tx_lat_sop_sync,stat_cnt_clr_sync,stat_rx_lat_sop_sync,i_rst_sync,stat_lat_en_sync})
    );
	 
assign rst = i_rst_sync | stat_cnt_clr_sync;

always @ (posedge i_clk_pll) begin
    if (rst | !stat_lat_en_sync) begin 
	 stat_tx_lat_sop_sync_lat     <= 1'b0; 
    end else if (stat_tx_lat_sop_sync) begin
	 stat_tx_lat_sop_sync_lat     <= 1'b1;
	 end
end

always @ (posedge i_clk_pll) begin
    if (rst | !stat_lat_en_sync) begin
	 stat_rx_lat_sop_sync_lat     <= 1'b0;
    end else if (stat_rx_lat_sop_sync) begin
	 stat_rx_lat_sop_sync_lat     <= 1'b1;
	 end
end

always @ (posedge i_clk_pll) begin
    if (rst ) begin
	 stat_rx_lat_sop_sync_lat1     <= 1'b0;
    end else begin
	 stat_rx_lat_sop_sync_lat1     <= stat_rx_lat_sop_sync_lat;
	 end
end

always @ (posedge i_clk_pll) begin
    if (rst | stat_rx_lat_sop_sync_lat) begin
	 lat_cnt_en     <= 1'b0;
    end else if (stat_tx_lat_sop_sync_lat) begin
	 lat_cnt_en     <= 1'b1;
	 end
end

always @ (posedge i_clk_pll) begin
	if (rst) begin   
	lat_cnt_done     <= 1'b0;
	end 
	else if( stat_rx_lat_sop_sync_lat == 1'b1 & stat_rx_lat_sop_sync_lat1 == 1'b0) begin
	lat_cnt_done <= 1'b1;
	end
end

always @ (posedge i_clk_pll) begin
	if (rst) begin
	lat_cnt   <= 8'b0;
	end else if (lat_cnt_en) begin
	lat_cnt <= lat_cnt + 8'b1;
	end
end

assign stat_lat_cnt = lat_cnt;
assign stat_lat_cnt_done = lat_cnt_done;

//---------------------------------------------


endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAoSHIWRnawCvCmB6wn1yLSvOtLoGhbXyesY7e9DgLrssc4NigYjZVNa2NP8IPL89DiM/gjo8z18CQm4oOFie0dQX9H5PcO51CJDmRifFePNsVSMJOrt3hDumv9sa/BQHy/BWudPI/c7jxRSbDVRtIykmEthZc6gE+IC5kIvdjvQ/828yD5mgxG6khlJDNEDqX7z8VgH+e8JQXrsquCxwic0rIWH4tqlV/9OxC3lWRq9ysZJYzBhdQkt745nVG+ccZ9y6ve/oRxO89ZeXYZOMrB1xRkjLZ198ASM3uZS4vQ8odDHk7uN4a7fBrqOtuqxWMz9UIEDWpawXNBqHn7nLPI1o9xv5d9Y2OOiL7kJby0UA4fUQkl6A4hRvpQb/ln9W85nB4shLAr+f977iyvaXlzb9sOp6xSlOGvCFj7zTZS/JHHJi7IlhdsG0qP3cPb6+JyQ6A4Buk34qDrc/5trXHALZuu0TweTwSm/Uru+Yym3wTxS8v/NLtiJUtZ09vNOznPUyWlPDZKKScs2M3KkjLTyDPEvMfHU6VF0S9LPfAOMxxpN1d51xelbUvnuHdmdB32LWGBzhQeN+OtHP2fjebYrpRAJASPYllof3/0WV4mOJqW2Hppjhrkvef205nWmJDBKkUiuQMtGFpLVRVjJGdU+FBeMtPrejLrcRCdg/P0sIBvSEGF/773j6nB1P4kApT5PI6uej3U/1CHSEsxUYWlaakqCKjIsf9ElFnx+eyaXV/hLb5YiWpv3AM7VYVCHkJguwE2I5+3cwTMNLuq4FVQW"
`endif