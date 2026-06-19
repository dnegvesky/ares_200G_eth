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



// FF fifo 2 deep
//
`default_nettype none
 module fifo_ff_8dp #(parameter DW=8) 
    (
     input var logic                    clk,
     input var logic                    reset,
     input var logic                    push,
     input var logic                    pop,     
     input var logic [DW-1:0]           dIn,

     output var logic [DW-1:0]          dOut,
     output logic                       full,
     output logic                       empty,
     output logic [3:0]                 cnt
     );

    localparam DEPTH = 8;
    
    
    logic [15:0] rst_reg;   
    // Generate arrays of reset to be used in submodule
    always_ff @(posedge clk) begin
	rst_reg <= '{default:reset};
    end

    logic [DW-1:0] prefReg1, prefReg2, prefReg3, prefReg4, 
		   prefReg5, prefReg6, prefReg7, prefReg8,
		   wdata;
    logic [$clog2(DEPTH):0]    prefPtrNxt, prefPtr, prefCnt;

    always_comb begin
	empty   = prefPtr == 'd0;
	full    = prefPtr == 'd7;
	cnt     = prefPtr;

	dOut  = prefReg1;
    end
    
    always_comb begin
	prefPtrNxt = (push & !pop)  ? prefPtr + 1'b1 :
		     (!push & pop)  ? prefPtr - 1'b1 :
                                      prefPtr          ;	
    end

    always_ff @(posedge clk) begin	
	prefPtr <= prefPtrNxt;
	
	if (rst_reg[0])
	    prefPtr <= 2'd0;
    end // always_ff @ (posedge clk)
    
    always_ff @(posedge clk) begin
	
        prefReg1 <= RegUpdate ('d1, prefPtrNxt, dIn, prefReg2, prefReg1, push, pop);
	prefReg2 <= RegUpdate ('d2, prefPtrNxt, dIn, prefReg3, prefReg2, push, pop);
	prefReg3 <= RegUpdate ('d3, prefPtrNxt, dIn, prefReg4, prefReg3, push, pop);
	prefReg4 <= RegUpdate ('d4, prefPtrNxt, dIn, prefReg5, prefReg4, push, pop);
	prefReg5 <= RegUpdate ('d5, prefPtrNxt, dIn, prefReg6, prefReg5, push, pop);
	prefReg6 <= RegUpdate ('d6, prefPtrNxt, dIn, prefReg7, prefReg6, push, pop);
	prefReg7 <= RegUpdate ('d7, prefPtrNxt, dIn, prefReg8, prefReg7, push, pop);
	prefReg8 <= RegUpdate ('d8, prefPtrNxt, dIn, '0,       prefReg8, push, pop);
	  
	if (rst_reg[1])
	    prefReg1 <= '0;

        if (rst_reg[2])
	    prefReg2 <= '0;
	
        if (rst_reg[3])
	    prefReg3 <= '0;

        if (rst_reg[4])
	    prefReg4 <= '0;  

	if (rst_reg[5])
	    prefReg5 <= '0;

        if (rst_reg[6])
	    prefReg6 <= '0;
	
        if (rst_reg[7])
	    prefReg7 <= '0;

        if (rst_reg[8])
	    prefReg8 <= '0;  

    end

    function [DW-1:0] RegUpdate;
	input [$clog2(DEPTH):0]    myAddr;
	input [$clog2(DEPTH):0]    wrAddr;
	
	input [DW-1:0] wrData;
	input [DW-1:0] rdData;
	input [DW-1:0] nxtData;
	
	input          wrEn;
	input          rdEn;
	
	begin
	    if (wrEn & (myAddr == wrAddr))
		RegUpdate = wrData;
	    else if (rdEn)
		RegUpdate = rdData;
	    else
		RegUpdate = nxtData;
	end
    endfunction //

endmodule
     
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAruUXflTzblKk4zGLW/ksF9E++9He6w1NAjLEBAhDn7CJFXVWaIgXdXKGgSLaPQ79RZTf9UavKuK9mmYhv6/uVSxlOXTXgiuupfoQOpDSy0YP3Jzvpz13onuoX3qNmV09KS33BQEG6ANd6kaphLMdHtyz/M62c2/8SVFDTQ96BVvg1fjsuUj0eDfMrla80f7feGunEsLe07WbYBlr04d2wiVDhbDErA1MuEEw5lYTzlEQ1DJYOFFCT91PRLoCow5S3OqaImHu0z0UhzIUpYWntjXQV8eGksMOBRoxEPKZBhc4XCCq/gyzeSdEvWOgFZ32AxzDlehqnQ/mZ/mjhxYZa5Lp3cpaIuBzbapm3XfWA3eQRBaoqgMxWhETk4nXnL7tpcFivnCcKfeQiaRb/iks3gdm8fY4oLmTJL7/yEackvGpG4oN/CVlQpsVgO4lsSZDAKcfdW21KDe94QuKEBfOe5oPcJQUqe/KvSEgO/IiuB47tcadnUBu3fd+sJH5sYRjyJUSq8v6dCh/I5w8DP6G3sGzQ8epCtBdjmtmtuxz0c7NcE2YcCksc0qLMu45/y3CzeQEmQr0ueJUvffRatNCEGlg3eilbrp+TiWVeQREIlImHRi4QdIx7XFooRttXgh7wTe61MuHprlYWYnMrFrl7sPMohLEwsH6dUru7z3smVzTlgSN0lbMmrTYb8ymXLtmBG5Qr07YsKZuMV9rjZ8iW6kBhmZOPzS8Bvd4kqpFBj9laZWpV1MLevXYmpV7yHj4zMcjPS9InnXbPkmRsOftZY"
`endif