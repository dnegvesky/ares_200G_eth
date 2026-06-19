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


`timescale 1 ps / 1 ps

module eth_f_hw_avmm_read_combine #(
	parameter DAT_WIDTH = 32,
	parameter TIMEOUT = 7, // 2^N ticks // bumped up from 4 to 7 due to slow serif response
	parameter NUM_CLIENTS = 2
)(
	input clk,
	input arst,

	input host_read,
	output reg [DAT_WIDTH-1:0] host_readdata,
	output reg host_readdata_valid,
	output host_waitrequest,
	
	input [NUM_CLIENTS-1:0] client_readdata_valid,
	input [NUM_CLIENTS*DAT_WIDTH-1:0] client_readdata		
);

/////////////////////////
// input registers
/////////////////////////

reg [NUM_CLIENTS-1:0] client_readdata_valid_r;
reg [NUM_CLIENTS*DAT_WIDTH-1:0] client_readdata_r;
always @(posedge clk) begin
	client_readdata_valid_r <= client_readdata_valid;
	client_readdata_r <= client_readdata;
end

/////////////////////////
// read mux
/////////////////////////

reg timeout_read = 1'b0;
initial host_readdata_valid = 1'b0;
always @(posedge clk) begin
	host_readdata_valid <= (|client_readdata_valid_r) | timeout_read;
end

// value to read if nobody answers
wire [DAT_WIDTH-1:0] tconst = 32'h12345678;

wire [DAT_WIDTH-1:0] rmux;
genvar i, j;
generate
	for (j=0; j<DAT_WIDTH; j=j+1) begin : rmx
		wire [NUM_CLIENTS-1:0] mbits;
		for (i=0; i<NUM_CLIENTS; i=i+1) begin : rs
			assign mbits[i] = client_readdata_valid_r[i] &
				client_readdata_r[i*DAT_WIDTH+j];
		end	
		assign rmux[j] = (|mbits) | (timeout_read & tconst[j]);
	end	
endgenerate

always @(posedge clk) begin
	host_readdata <= rmux;
end

/////////////////////////
// decide when to timeout
/////////////////////////

reg [TIMEOUT:0] timer = 0;
reg read_pending = 1'b0;
assign host_waitrequest = read_pending;

//always @(posedge clk) begin
always @(posedge clk or posedge arst) begin
   if (arst) begin
        timeout_read <= 1'b0;
        timer <= 0;
        read_pending <= 1'b0;
    end
    else begin
	timeout_read <= 1'b0;
	if (host_read & !read_pending) begin
		timer <= 0;
		read_pending <= 1'b1;				
	end
	else begin
		if (read_pending) begin
			if (timeout_read) begin
				timer <= 0;
				read_pending <= 1'b0;
			end
			else if (|client_readdata_valid_r) begin
				// one of the clients is answering
				timer <= 0;
				read_pending <= 1'b0;
			end
			else if (timer[TIMEOUT]) begin
				// call a timeout
				timeout_read <= 1'b1;
			end
			else begin
				// wait
				timer <= timer + 1'b1;
			end
		end
		else begin
			// nothing pending
			timeout_read <= 1'b0;
			timer <= 0;
		end
	end
   end
end

endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAomM45U9cnNfPkpy8ipE8F5uhki10IQz9g2GGcy2oKl1yz2CAq58SeVBFuN3Dzz3jdPzSRemI/b7jZF+aZ+0UKhcp0J0KD+lodZcPH9Gty7/Js7qJMk9hb8L/K8+aBhydOMJwbGC11F83E8+QvJAkfMf8ex4VVBwnE+iNkRb7Ypdy4nPSuQ2mi2e2OHZ1H16dxvZcvD7xjzmQ+aobFN7keGLpLZ0XXhRnfNfzYh/vdX/fQTiWhnLmJjWRI8XbqoQvE5nG7X20XYEA0et342PThOBD5r8YxC7W5IhlOGew3Q/J3QcEMIfuvaUCAsj4R22bYCi99Au+8T236/66Zb90BseKOp1u5I8ulfSJBtBZI4aGBf1c2WB6JTs9VS8mv3WtKBWeH4/W3zboBfJXhu114vGEW2TLYWXv77ycBLWhPB9RPzK9XkkRE+mOTz2J2EdRBPmXtx/91U2SYS/zmigvkrfLBz4yE2ACC2wC5yvfoqM7CUAW5xNi7IM1i25aA6SElREwdfrlYc6A+RrP/7KV4fDXgiH+M6vN7pCrtregOU9/mf4EXFIhOChOb2CUQhAG3IU9uQ5lYEGw5lOyr2tCKIa/72gRBrZ7dC1O806qocACRjxtqBAzolEYOKuWfd3+r9nomUVYx2uhmWRU8c+BHDzjbP/DRIXkfyAxRjYsliBikhsC/bNfOlWGZhdg/rFRygswVhWggtCrylySH3aCHIVI1X5SI8KXVF7R2bwB5VYM/YLZklsWPZwDw1HAt6Ifno75T5iGTET3dzXDNL/79I"
`endif