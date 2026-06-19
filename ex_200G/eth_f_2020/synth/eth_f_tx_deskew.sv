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


//Simple TX Deskew moule
// This module generates a pulse every 32 cycles

module eth_f_tx_deskew
  #(parameter LANES = 1)
   (
    input wire 	     i_resetn,
    input wire 	     i_clk,
    output reg [LANES-1:0] o_dsk
    );
   
   
   reg [4:0] 		dsk_cnt;
   
   always @(posedge i_clk)
     begin
	if (~i_resetn)
	  begin
	     o_dsk <= ({LANES{1'b0}});
	     dsk_cnt <= 5'd0;
	  end
	else
	  begin
	     if (dsk_cnt == 5'd31)
	       begin
		  o_dsk <= ({LANES{1'b1}});
		  dsk_cnt <= 5'd0;
	       end
	     else
	       begin
		  o_dsk <= ({LANES{1'b0}});
		  dsk_cnt <= dsk_cnt+1'b1;
	       end
	  end // else: !if(~i_csr_rst_n)
     end // always @ (negedge i_resetn or posedge i_clk)

endmodule // eth_f_tx_deskew

   
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqy51JOB65s4V8U+uNYnONbUyqWKYN96T5ADnMAV+DedTuUOxYSMJBhoCkiFzMihTlB4zkLlYF3dhJa4NGtr7KgrXPIJaeMjOdXPNfZs73bGdRuag59eZBg5sievBO0n4/he/FvkLp0zP7HGXnF0ZzUWp/DFlAIlBe6IEstxn1E9TSBhFeBD93QcdG9yGVDHKC04u9h0lJpqpSoECfQyhBrMZ057f72qVmS937t/P5N2Tn9+q62Wb7peaJ/9+kMGTAsJLindDZiCKGd0e/pwZ7ZmMY9oQRilyHGO8GQaIwHNlE/fqP4hQL3tBsoQ3P2ogWcOEEVEtKevs6pkv1GpSDJCOjzdeDQrnS1obdBvAyrBU+8n1XHUSfixDV/pV2Cx0P8orEplXoxRPCg2z5o/DcdEj++aV/K9L8f0V7AcKo8sOCLUkeNJWD/yeG+bFQ+ufUxuThBqUExagL/JzDgF7Bi5/CncQt/sNyoRoKt0JYKXwVB5ZkKpFszg06FzMi7/D5tI6BFVq6kj4a0ZAdVHv9sY3KkbUyYi/lLdWJqYmKnSi7nEfdn9qH0EZk+IzHCqbOab9opBzTN1QyQXqpW+Rtu4datM4o9v1drXmeqm/E8NCO8aucKtWjuW6pDarego4uKzjmw5RyghaeYUKmGJNPDmWCCgQRRTWZ3+1xH5MkU4QllXenjM6DpsI6nQvD+q4AI08Ohkspi8kBulVsppl3gjwDCOuJnOhCmpLoT+yvfQqgJsv5f6vSGJ9euPy62L7njpS61omBxztAH+0AclEGqw"
`endif