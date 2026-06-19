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


module eth_f_sop_eop_detection # (
parameter       INFRAME  = 0

)( 


input logic [INFRAME-1:0]      rx_mac_inframe,
input logic                    rx_mac_valid,
input logic                    clk_i,
input logic                    srst_n_i,

output logic[INFRAME-1:0]              SOP_detected,
output logic[INFRAME-1:0]              EOP_detected

);


integer i,j;
logic rx_mac_inframe_d;

always @(*) begin
  for (i=0; i<INFRAME; i=i+1)begin
    if ((rx_mac_valid == 1'b1 ))
         SOP_detected[i] = (i!=0) ? (rx_mac_inframe[i] & ~rx_mac_inframe[i-1]) : (rx_mac_inframe[0] & ~ rx_mac_inframe_d);
		else 
	      SOP_detected[i] = 'h0;	
    end
   end   

always @(posedge clk_i ) begin
  if (~srst_n_i)
   rx_mac_inframe_d <= 1'b0;
  else if(rx_mac_valid) 
   rx_mac_inframe_d <= rx_mac_inframe[INFRAME -1];
end

always @(* ) begin
for (j=0; j<INFRAME; j=j+1)begin
    if (rx_mac_valid == 1'b1 )
         EOP_detected[j] = (j!=0) ? (~rx_mac_inframe[j] & rx_mac_inframe[j-1]) : (~rx_mac_inframe[0] & rx_mac_inframe_d);
	 else
	    EOP_detected[j] = 'h0;
    end
   end   


endmodule






               
                                        
















`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "K8GKddhxiK6cM0w3TyMOel1wJnGbgFraLLVUus4+OR4vUEdp2Fhq5vNwvX+OmHL9oxdNP+7xqbxBNfVqvi9oIk65u0sJFF5xGWUegWZfixjDd+/eISNj8dSYnEHfpe3nPN/xZk7LT8VIgZeENYKak2sGMthVw8BUD7blolnfyoB/o+Ce9ZPpdXyMuWrKKcx844QiriZ6vjU5HW7B1RlN1bl5DgZjn4Ni5c5rF+VjGOLo3WB+LyV7Skry12tNfC3nVS4jFLfjzhSlSz6cenkgNywW//zjK79ghcpPefUJ9jeIP+7Q6uYmt1ofPe9PVL1SRdpWpgNWP5odarmmYsExhS2bp8+b3PDXGDwgHHQrq3pUf3JIEJn8bS+TdrN6yzsytS67X9OLdX08W5QJXOqkdehcAbB+TdbuExMc2ELzirfdg34wQAwfW3tiL/W0yqsWhpMtzCCbtOyOHs+S507NHGeR6imJEuwTPHNHU1kiyMDnKGD9Mp9alOiIDIMjZfpYg65F93Ml3r0hj5vPITqdzTLlZzk/os8pUakeBXEfKF/R8pL6DoBeuuD7obVBhpe/EZ4uFQFur7PQ/ClVAMlKerHgyCeOBpmvGq748Y0pKgohAe++WpWVwcvyP3GEZss+q9ppNOEwzxmIc/+T3LETHYOh0B0e1Ac1MCS2LHkdx1boanlB0iD8l8kzPr5LOkfFaP5LW2rzDknC55SdJCKslOKQS1w2anc1s+Dewx22ZM6UOrQ+MSKpk4sYhyExYnRUcZXaS+Kq0tnd0guQFG8h7z10rXvEINqSlKLh/ctJPSTnFzCJT3Dy+N35j9vpp1ZJdKyTkmcH7kl1L+dH86IEJZ9lWcr/ubMnwKGjSf3MKUQx2yr/Mvv01OPBK8GdSFXaV1tD0fqQdC25WJJhWyUFz4PK7rrZtLrnrfcDP+CEeotrkwyNfw/gTrVsfTsQt3aC2zBL2xrOT8HHlZKBv4ypk5K+PIwJI5F+BLITq9dHVlU/u/l5qPioFDK1QWfiMZBH"
`endif