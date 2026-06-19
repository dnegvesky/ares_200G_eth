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


//
// Prefetch 0 latency fifo
//
`default_nettype none
 module fifo_lat_0 #(parameter DEPTH=4,  parameter SKIP_RDEN   	  = 0,parameter INIT_FILE_DATA = "init_file_data.hex",DW=8) 
    (
     input var logic                    clk,
     input var logic                    reset,
     input var logic                    push,
     input var logic                    pop,
     
     input var logic [DW-1:0]           dIn,
     output logic [$clog2(DEPTH):0]     cnt,
     output logic [DW-1:0]              dOut,
     output logic                       dOutVld,
     output logic                       full,
     output logic                       empty
);

    logic [DW-1:0] rdata, rdata_pre;
    
    logic [$clog2(DEPTH)-1:0] wrPtr, rdPtr, nxtRdPtr;
    logic [$clog2(DEPTH):0]   bufCnt;
    
    logic fifoRdEn, fifoEmpty, prefFifoFull;
       
    logic prefPush , rdata_vld, wren, rden, rden_1P, rdata_vld_pre;
    
    logic [2:0]  prefPtrNxt, prefPtr, prefCnt;
    
    logic [DW-1:0] prefReg1, prefReg2, prefReg3, prefReg4, wdata;
    
    logic [$clog2(DEPTH)-1:0] waddr, raddr;

    logic [15:0] rst_reg;   
    // Generate arrays of reset to be used in submodule
    always_ff @(posedge clk) begin
	rst_reg <= '{default:reset};
    end
    
    always_comb begin
	full = (bufCnt == DEPTH);
	fifoEmpty = (bufCnt == '0);
    end
   
    always_ff @(posedge clk) begin	
	if (push)
	    wrPtr <= wrPtr + 1'b1;
	
	if (rst_reg[0])
	    wrPtr <= '0;
    end

    always_comb begin
	fifoRdEn = (!prefFifoFull & !fifoEmpty) |
                   (pop & !fifoEmpty)             ;
    end
    
    always_comb begin
	nxtRdPtr = fifoRdEn ? rdPtr + 1'b1 :
		              rdPtr          ;	
    end

    always_ff @(posedge clk) begin
	rdPtr <= nxtRdPtr;
	
	if (rst_reg[1])
	    rdPtr <= '0;	
    end
 
    always_ff @(posedge clk) begin
	if (push & !fifoRdEn)
	    bufCnt <= bufCnt + 1'b1;
	else if (!push & fifoRdEn)
	    bufCnt <= bufCnt - 1'b1;
	
	if (rst_reg[2])
	    bufCnt <= '0;
    end

    always_ff @(posedge clk) begin
	cnt <= bufCnt + prefCnt ;	
    end
     
    always_comb begin
	prefFifoFull = prefCnt >= 'd3;
	
	prefPush = rdata_vld;	
    end
    
    always_comb begin
	prefPtrNxt = (prefPush & !pop)  ? prefPtr + 1'b1 :
		     (!prefPush & pop)  ? prefPtr - 1'b1 :
                                          prefPtr          ;	
    end

    always_ff @(posedge clk) begin	
	prefPtr <= prefPtrNxt;
	
	if (rst_reg[3])
	    prefPtr <= 3'd0;
    end

    always_ff @(posedge clk) begin
	
        prefReg1 <= RegUpdate ('d1, prefPtrNxt, rdata, prefReg2, prefReg1, prefPush, pop);
	prefReg2 <= RegUpdate ('d2, prefPtrNxt, rdata, prefReg3, prefReg2, prefPush, pop);
	prefReg3 <= RegUpdate ('d3, prefPtrNxt, rdata, prefReg4, prefReg3, prefPush, pop);
	prefReg4 <= RegUpdate ('d4, prefPtrNxt, rdata, '0,       prefReg4, prefPush, pop);
	  
	if (rst_reg[4])
	    prefReg1 <= '0;

        if (rst_reg[5])
	    prefReg2 <= '0;

        if (rst_reg[6])
	    prefReg3 <= '0;

        if (rst_reg[7])
	    prefReg4 <= '0;	
    end

    always_ff @(posedge clk) begin
	if (rden & !pop)
	    prefCnt <= prefCnt + 1'b1;
	else if (!rden & pop)
	    prefCnt <= prefCnt - 1'b1;
	
	if (rst_reg[8])
	    prefCnt <= '0;	
    end
    
    always_comb begin
	wdata = dIn;
	waddr = wrPtr;
	wren  = push;

	raddr = rdPtr;
	rden  = fifoRdEn;
	
	dOut  = prefReg1;
	
	dOutVld = prefPtr != 3'd0;
	empty   = prefPtr == 3'd0;
	
    end

    always_ff @(posedge clk) begin
	//rdata     <= rdata_pre;
	
	rden_1P   <= rden;	
	rdata_vld <= rden_1P ;	
    end

    mem_wrapper #(.DW    (DW),
                  .DEPTH (DEPTH),
		  .SKIP_RDEN (SKIP_RDEN),
		  .INIT_FILE_DATA (INIT_FILE_DATA),
		  .OUTREG ("ON")) mem_wrapper
	(

	 // Clk
        .clk             (clk),
        
        //------------------------------------------------------------------------------------
        // Normal data path
        // Inputs
        .wren            (wren),
        .wdata           (wdata),
        .waddr           (waddr),  
        .rden            (rden),
        .raddr           (raddr),
	
	// Outputs
        .rdata           (rdata),
        .rdata_vld       ()        
	 );

    function [DW-1:0] RegUpdate;
	input [1:0]    myAddr;
	input [1:0]    wrAddr;
	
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
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMArLnvGWX1i4eOA7ReVGTQ0blOqtmVPGgWC5AqxMJIQ5AUPDRuEYJyyFMkp0dMuMaLt/vjIl6rnVGDwo75CfbjwTD24oy+DsCyPj8zsJBbPW0uu/PEejFqeuiyEmWJJYpFVuHFV9HpuuWH7/TlS5hHWC+vW3N6tSwDCuQ0DUux5OVsEJiDsqAn/Txe3asCASTc5KHl9s1ixzbVJoOcxdGf8+gRyifv7xDGqnkF3yDzaXQJEvAmVLwAbfFMg4GHtHe2yoRtH1g/OgJUP7kaMyq6T9LbdJZaMXmYpiDdOm0BNNhy7J72fFCxikAQdHyAxHLJRiTCyUKL1Hh+WsYDqEiqGKD9Fm6kepwWQjitU6PTzvrsoH6x+u9Hyss49CdmG+keJDRwfprn3l0Lcqm9CbnM42ce1RsAh2URdAZhL41XVq0kCo2PCTBkMt8+CEtehpXye96eYzWNJJyQChpfNxm02d/DWcuOK5MCOi5VECaXu69H94p3oZmFrurOjdl7MmIjmmc04PepvtXNB6OFK6hi3oUWBOKoA8S/F4gIORYcZfoyVyy8YzicTkwFm74twVL09KXlpqCgAjQXvezv2iMMbyQ2sLQ7I7CvqbkSzdUJIU1q3f3dp5ZjHpv32YureHsbIfm1jicK4BVT5LkYt3R3+xraTSPp9f2gIUtUuTC6A/IBoagA3eDAmd+7xheX2dGU8f+h3m823idjRRK6S/PhnYKGPDjJwdx7ZuO3r7pWZrDDyUvLYJWbC7jyvZGLYAhnGURv5cofJklPvLnhvaitKo"
`endif