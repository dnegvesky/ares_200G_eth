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
//
//

`default_nettype none
module fifo_pref#(parameter DW=8) (
  input  var logic clk,
  input  var logic reset,
  input  var logic push,
  input  var logic pop,
  input  var logic [DW-1:0] dIn,
				   
  output var logic [2:0] cnt,
  output var logic [DW-1:0] dOut,
  output var logic full,
  output var logic empty
);
   
   
   

   logic 		     prefWr, prefRd, prefFull;
   logic [2:0] 		     prefPtr, prefPtrNxt;
   logic [2:0] 		     prefCntNxt, prefCnt;
   logic [DW-1:0] 	     prefReg1, prefReg2, prefReg3, prefReg4,
			     prefReg5, prefReg6, prefReg7, prefReg8;

   
   
      
   assign prefWr = push;
   assign prefRd = pop;
   
   assign prefPtrNxt = (prefWr & !prefRd) ? prefPtr + 1'b1 :
		       (!prefWr & prefRd) ? prefPtr - 1'b1 :
		                            prefPtr          ;
   always_ff @(posedge clk)
     if (reset)
       prefPtr <= 3'd0;
     else
       prefPtr <= prefPtrNxt;
   
    always_ff @(posedge clk)  begin
	if (prefWr & (prefPtrNxt == 3'd1))
	    prefReg1 <= dIn;
	else if (prefRd)
	    prefReg1 <= prefReg2;
	
	if (prefWr & (prefPtrNxt == 3'd2))
	    prefReg2 <= dIn;
	else if (prefRd)
	    prefReg2 <= prefReg3;
	
	if (prefWr & (prefPtrNxt == 3'd3))
	    prefReg3 <= dIn;
	else if (prefRd)
	    prefReg3 <= prefReg4;
	
	if (prefWr & (prefPtrNxt == 3'd4))
	    prefReg4 <= dIn;
	else if (prefRd)
	    prefReg4 <= prefReg5;

	if (prefWr & (prefPtrNxt == 3'd5))
	    prefReg5 <= dIn;
	else if (prefRd)
	    prefReg5 <= prefReg6;

	if (prefWr & (prefPtrNxt == 3'd6))
	    prefReg6 <= dIn;
	else if (prefRd)
	    prefReg6 <= prefReg7;
	
	if (prefWr & (prefPtrNxt == 3'd7))
	    prefReg7 <= dIn;
	else if (prefRd)
	    prefReg7 <= 'd0;
    end

   assign full = prefPtr > 3'd2;
   assign empty = prefPtr == 3'd0;

   assign dOut = prefReg1;

   assign cnt = prefPtr;
   
endmodule
`default_nettype wire



`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMArJi/yJLjh/BJcrs3cD5LiBJeTWa+KOxKGmdXV8hvm8L/mtomWNoluAa5eOGgaCVFsgHXntbpq8ayTekRLJSJyOYFv+tTqDmsRje7DQD48qMIsVtMXvFWJJgIYZPSZ9JNSq/g6qNtj29RQJucfkreGuffEqcDoTcje4KNJIYXx2iV4xkP7pB8RByfQK+bIzPIDZ+yesf26Ne1vwx568HktakPppngoAqqI34MMcc6yVO4yQfg/HaWtRxxl5A0DS3iXf9eLb+wcnZHki62sB5QOezRb3Ac7lFRWJ7dmXy0cTAM5w84vsz6KDNxrghT2bbYtIm6rBpwmvRS4+8iS239R46ssXLxUP770vN7eZlEXXmTAVNdDmPQsdqfXhxMkOhtCA13rx8m2rJ49ACbYRBu1AKCU5MXckJVC+dqLxSWmRB3dVPDiVeY+XRZbi/k0WJPYBrPSdkziCp3RhZcu+okvIvJY7A9fBjkTcSFUTjJHUABKT9OVYy818Z0djqUHl3wZD4UuOYbshE7nwV58QgtQxdUqE02UDxOdLy3ANoyvN8/X0RV2iE2+B8c63/gNuV1ok6Dq00iGoN561ufZEF3hu+tr6RIJZA4NU8Caw8QyQZnmBxasgJlAo9803csgBr6q6kgBZa/FG8sss9jqwLVhvXizRhL3Wl0HPZ6D/iAqv+T3qjF5cqTtqK6JGGY9VTJzZJTdm0GmswFsckFf5U1FXceWoqK4p+EmM2dd2XUTGfJuSSRd7kV6VbroGYpK9J0I/UitJwKsCSpBpgbQ4MGxq"
`endif