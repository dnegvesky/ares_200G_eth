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




module exd_std_synchronizer #(parameter DW=8) 
    (

     input  clk,
     
     input  logic [DW-1:0] din,
     output logic [DW-1:0] dout


     );

    logic [DW-1:0] 	   din_c1, din_c2;

    always_ff @(posedge clk) begin
	din_c1 <= din;
	din_c2 <= din_c1;

	dout <= din_c2;

    end

endmodule 


`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMArtbXVy6+F4V6X/eTkvyxsQdeQOc/jhco5qvoRiraQ4LdxfGkaogTT2moZvVUATW6gLHayPhlRknqDlG6HWHZGPZKgemFtuiWaL37a8HXHNnvBtXfF9d3juwFmoc8mcAm+az8dxf76h9o9hNpyyGMH0CTc3iY5ymmCHD3EjkjDx+NHXGkVHpX/rWA0kzbRelT75I16UIkc8hL4IMhfQD6XteKURSi0CzRR1EQ9GZJT/ensNdSF4jyV4Nbg2934Tk0JbqBWHqJBruHIW9tIaQJF7e3YQhTlGFS+kn938XUPpUOeCs/Fgo/orVlpFESKvqeK6eDRYAjm4IQnxzv43MhVlxbdkWE8Z90csEycBVc63HUgHtVnqS4QZG65OsvKf9pQtJcZQKz1IIKZHY4GxE8Ls3d4pOVzgKIQ3ZDtXldEh53tEJi259udvBy7W+VoogkaYF0+wxVJgT5UKD/DUdhiyvquBGOZjk87Bx4n/MFP0fb/SWy+j0alAp+Uq9ZfLAFCsIhw+Li3LEt63A+voxqcMmSHk458ynCdMfdtJcdFhjQrgb8QDQjDsFeB/MR2EHtvJ7j8CdhvDzMNOudGyGue1oo5Tw4jQEJQUt6iS1cCx6jgeYkQA1UcqUmTMEbFtJn0tOApozZdgJOK4UZpKIfX5Hc2mvyCQYh6azgBhhOoNicE6hf77sBRrgk2FWXGyVW8YLc/ePA+uxqNxmzoDsYsu3nhMAwQQM0AWcn7h3XL/2CtvGor3Lv5gZXEBfP+TNyzpC3Ky7F4zCThsguhpNSGG"
`endif