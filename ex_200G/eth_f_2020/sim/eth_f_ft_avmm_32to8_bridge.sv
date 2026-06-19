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


// The modeule converts a 32-bit data bus AVMM I/F into a native 
// GDR 8-bit data bus AVMM I/F. The msb of output addr is the indication
// of DWord_Access

module eth_f_ft_avmm_32to8_bridge 
#( 
    parameter READ_PIPELINE_ENABLE = 1, 
    parameter ADDR_WIDTH = 20
) (
   // AVMM slave Port
   input  logic                  i_clk                 ,// 
   input  logic                  i_rst                 ,// 
   
   input  logic [ADDR_WIDTH-1:0] i_avmm_s32_addr           ,// 
   input  logic [31:0]           i_avmm_s32_wdata          ,//
   input  logic                  i_avmm_s32_write          ,//
   input  logic                  i_avmm_s32_read           ,//
   input  logic [3:0]            i_avmm_s32_byte_enable    ,//
   output logic [31:0]           o_avmm_s32_readdata       ,//
   output logic                  o_avmm_s32_waitrequest    ,//
   output logic                  o_avmm_s32_readdatavalid  ,// 

   // AVMMM master Port
   output  logic [ADDR_WIDTH:0]   o_avmm_m8_addr           ,//  ...
   output  logic [7:0]            o_avmm_m8_wdata          ,//
   output  logic                  o_avmm_m8_write          ,//
   output  logic                  o_avmm_m8_read           ,//
   input   logic [7:0]            i_avmm_m8_readdata       ,//
   input   logic                  i_avmm_m8_waitrequest     //
);

logic [1:0] byte_end, cur_byte, next_byte;  // to represent byteenables
logic       dw_acc;              // 32-bit DWord_access
logic [31:0] dw_data, next_dw_data ;

logic [2:0] cur_st, next_st;       // idle, read, write, read_done, or write_done, 

localparam ST_IDLE        = 3'b000;
localparam ST_READ        = 3'b001;
localparam ST_READ_PAUSE  = 3'b010;
localparam ST_READ_DONE   = 3'b011;
localparam ST_WRITE       = 3'b100;
localparam ST_WRITE_PAUSE = 3'b101;
localparam ST_WRITE_DONE  = 3'b110;


assign o_avmm_m8_addr  = {dw_acc, i_avmm_s32_addr[ADDR_WIDTH-1:2], cur_byte};
assign o_avmm_m8_wdata = (cur_st==ST_WRITE)? dw_data[cur_byte*8+:8] : 8'h0;
assign o_avmm_m8_write = (cur_st==ST_WRITE)? 1'b1 : 1'b0;
assign o_avmm_m8_read  = (cur_st==ST_READ)? 1'b1 : 1'b0;

assign o_avmm_s32_readdata    = (cur_st==ST_READ_DONE || (READ_PIPELINE_ENABLE && o_avmm_s32_readdatavalid))?
                                dw_data[31:0] : 32'h0;
assign o_avmm_s32_waitrequest = (cur_st==ST_READ_DONE || cur_st==ST_WRITE_DONE)? 1'b0 : 1'b1;


// convertion FSM 
//

always_ff @(posedge i_clk) begin
    if (i_rst) begin
        cur_st     <= ST_IDLE;
	dw_data    <= 32'h0;
       	cur_byte   <= 2'b00;   
        o_avmm_s32_readdatavalid <= 1'b0;
    
	dw_acc     <= 1'b0;
	byte_end   <= 2'b00;
    end else begin   // non-reset
	cur_st     <= next_st;
       	cur_byte   <= next_byte;
        dw_data    <= next_dw_data;
	o_avmm_s32_readdatavalid  <= ( READ_PIPELINE_ENABLE && (cur_st==ST_READ_DONE) )? 1'b1 : 1'b0;
	
	if (cur_st==ST_IDLE) begin
	    if (i_avmm_s32_write || i_avmm_s32_read)  begin
		dw_acc <= ( (i_avmm_s32_byte_enable==4'hf) || (i_avmm_s32_byte_enable==4'h0) )? 1'b1 : 1'b0;
		byte_end <= (i_avmm_s32_byte_enable[3])? 2'b11 : (i_avmm_s32_byte_enable[2])? 2'b10 : 
			(i_avmm_s32_byte_enable[1])? 2'b01 : (i_avmm_s32_byte_enable[0])? 2'b00 : 2'b11;
	     end  else begin	// no access
	             dw_acc       <= 1'b0;
		     byte_end     <= 2'b00;
             end 
	end       // ST_IDLE
    end           // non-reset
end     // always


always_comb  begin
    next_st      = cur_st;
    next_byte    = cur_byte;
    next_dw_data = dw_data;

    case (cur_st) 
	ST_IDLE: begin
		if (i_avmm_s32_write || i_avmm_s32_read) begin
			next_st = (i_avmm_s32_write)? ST_WRITE : ST_READ;
		        next_byte = (i_avmm_s32_byte_enable[0])? 2'b00 : (i_avmm_s32_byte_enable[1])? 2'b01 : 
			            (i_avmm_s32_byte_enable[2])? 2'b10 : (i_avmm_s32_byte_enable[3])? 2'b11 : 2'b00;
		        next_dw_data = (i_avmm_s32_write)? i_avmm_s32_wdata : 32'h0;
		    end   // read or write
	         end

	ST_READ: begin
		if ( ~i_avmm_m8_waitrequest ) begin
			next_st = (cur_byte==byte_end)? ST_READ_DONE : ST_READ_PAUSE;
			next_dw_data[cur_byte*8+:8] = i_avmm_m8_readdata;
		    end
	         end

	 ST_READ_PAUSE: begin
			next_st = ST_READ;
			next_byte = 2'(cur_byte + 1);
	         end

	 ST_READ_DONE: begin
			next_st = ST_IDLE;
	         end

	 ST_WRITE: begin
		if ( ~i_avmm_m8_waitrequest ) begin
			next_st = (cur_byte==byte_end)? ST_WRITE_DONE : ST_WRITE_PAUSE;
		    end
	         end

	 ST_WRITE_PAUSE: begin
			next_st = ST_WRITE;
			next_byte = 2'(cur_byte + 1);
	         end

	 ST_WRITE_DONE: begin
			next_st = ST_IDLE;
	         end

    endcase  

end    // always_comb



endmodule: eth_f_ft_avmm_32to8_bridge
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqw8bDqflLS7lsaB+kCxx/hPCdubxdy9OR4714OI7r8j9omI8h71o9+uOGgmcSDOqfHjadboumMbBXtqvVuAwHY0ASxGc/s6tziC8fOW3KaWS19dhx1PwKxEzV+ONPbWn+gmS5fwcznp3LZnWGDDvZAW2IDEhLISbrwhb7/A4fVzdzCrybFb3hYIzHTkb49KguY5T1YkE6J5T133GTOoZFr0bDxYB8viM+mrSMq7uo0A5+SZMkPGbioUQIpaJpf6zplG2rR0qMtDmBHjl6uCEXsBtM49gSivPc9bio0StiuZvyF5+TMwQ4AyP47vaXcJfct8GNJsK1N+4I4Ase7UDEAOfQGj2S7PzvxDkvht7NxL0lcDBcEYR0sEZqyU3wsWRPbeSc7vMSSUfjc09xUsdFLhi13Mtr63n1pXOt8ZgA18flaW3G/sE7pYAqFCyInX7o4VyuW+Pdv1YWt7OvQuAx2FiqWK50iReuJVMb0S2iwlHQtKGr6KenW2sy70PHRlsAQRAglgf+Zu8rb1Zej0571o9k1i+DzoXhhRR0glH+5nzbFRoZYZOpEBCzlWJyU0/6gkkZOm+UOZwDCFvGrLUe/VWMmvlYYg2h+uSNb43wsv1xoieRx5t5kdK6Cssrg8M1twliUh6MDhS9mDhECGWHLbIMz4i++q+wZ9kyuGDE697N+1kGCO3tnrHZaHzTP4gUqxGX4WraZ08SeToO9si1Nti3NMMmUyV4XadR5eZBzldQjloPEp4WV0Y0NHSkIGb5l+AYcqlJ5tr0cis/PMMJ7T"
`endif