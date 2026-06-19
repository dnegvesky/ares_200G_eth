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

module eth_f_hw_avmm_decoder #(
        parameter SLAVE_NUM          = 3,
        parameter ADDR_WIDTH         = 32,
        parameter DATA_WIDTH         = 32,
        parameter BYTE_EN_WIDTH      = 4
    )(
        input   logic                       clk,
        input   logic                       rst,

        //---avmm master from Jtag---
        input   logic   [ADDR_WIDTH-1:0]              master_addr,
        input   logic                                 master_read,
        input   logic                                 master_write,
        input   logic   [DATA_WIDTH-1:0]              master_writedata,
        input   logic   [BYTE_EN_WIDTH-1:0]           master_byteenable,
        output  logic   [DATA_WIDTH-1:0]              master_readdata,
        output  logic                                 master_readdatavalid,
        output  logic                                 master_waitrequest,

        //---avmm slave IF---
        output logic   [ADDR_WIDTH-1:0]                slave_addr,
        output logic   [DATA_WIDTH-1:0]                slave_writedata,
        output logic   [BYTE_EN_WIDTH-1:0]             slave_byteenable,
        output logic   [SLAVE_NUM-1:0]                 slave_read,
        output logic   [SLAVE_NUM-1:0]                 slave_write,
        input  logic   [SLAVE_NUM*DATA_WIDTH-1:0]      slave_readdata,
        input  logic   [SLAVE_NUM-1:0]                 slave_readdatavalid,
        input  logic   [SLAVE_NUM-1:0]                 slave_waitrequest,

        //---Ctrl IF---
        input   logic   [SLAVE_NUM*ADDR_WIDTH-1:0]     slave_start_addr,
        input   logic   [SLAVE_NUM*ADDR_WIDTH-1:0]     slave_end_addr

);

//--------------------------------------------
integer i, j;
logic   [SLAVE_NUM:0]     sel, rd_vld, wr_vld, rw_done_all;
logic                     rd_req, wr_req, rd_done, wr_done, rw_done, rdata_vld_t, rdata_vld, rdata_vld_r;

logic   [ADDR_WIDTH-1:0]     master_addr_r;
logic                        master_read_r;
logic                        master_write_r;
logic   [DATA_WIDTH-1:0]     master_writedata_r;
logic   [BYTE_EN_WIDTH-1:0]  master_byteenable_r;

//--------------------------------------------
logic [2:0]     avmm_st, avmm_nst;
localparam      AVMM_IDLE        = 0,
                AVMM_RW          = 1,
                AVMM_RW_DONE     = 2,
                AVMM_RDATA       = 3;

//--------------------------------------------
always @* begin
    avmm_nst = avmm_st;
    case (avmm_st)
        AVMM_IDLE:      if (master_read | master_write)    avmm_nst = AVMM_RW;
        AVMM_RW:        if (rw_done)                       avmm_nst = AVMM_RW_DONE;
        AVMM_RW_DONE:   if (master_read_r & !rdata_vld)    avmm_nst = AVMM_RDATA;
                        else                               avmm_nst = AVMM_IDLE;
        AVMM_RDATA:     if (master_read_r & rdata_vld)     avmm_nst = AVMM_IDLE;
        default:                                           avmm_nst = AVMM_IDLE;
    endcase
end

always @ (posedge clk) begin
  if (rst)        avmm_st <= AVMM_IDLE;
  else            avmm_st <= avmm_nst;
end

always @ (posedge clk)		master_readdatavalid <= rdata_vld_t;

always @ (posedge clk) begin
  if (rst)        master_waitrequest <= 1'b1;
  else            master_waitrequest <= !((avmm_nst==AVMM_RW_DONE) | (avmm_st==AVMM_RW_DONE));
end


assign rd_req = master_read_r  & (avmm_st==AVMM_RW);
assign wr_req = master_write_r & (avmm_st==AVMM_RW);
assign slave_read  = {SLAVE_NUM{rd_req}} & sel[SLAVE_NUM-1:0];
assign slave_write = {SLAVE_NUM{wr_req}} & sel[SLAVE_NUM-1:0];

//--------------------------------------------
logic [(SLAVE_NUM+1)*DATA_WIDTH-1:0]  slave_readdata_all;
assign slave_readdata_all = {32'hdeadc0de, slave_readdata};

logic [DATA_WIDTH-1:0] rd_data[0:SLAVE_NUM];
always @* begin
    for (i=0; i<=SLAVE_NUM; i=i+1) begin
        for (j=0; j<DATA_WIDTH; j=j+1) begin
            rd_data[i][j] = slave_readdata_all[i*DATA_WIDTH+j];
        end
    end
end

always @ (posedge clk) begin
    for (i=0; i<=SLAVE_NUM; i=i+1) begin
        if (sel[i] & rdata_vld_t) begin
            master_readdata <= rd_data[i];
        end
    end
end

//--------------------------------------------
genvar k;
generate
    for (k=0; k<SLAVE_NUM; k=k+1) begin:SLAVE_SEL
        always @ (posedge clk) begin
            if (rst)
                sel[k] <= (k==0) ? 1'b1 : 1'b0; // Reset to select lane 1
            else if ((avmm_st==AVMM_IDLE) & (avmm_nst!=AVMM_IDLE))
                sel[k] <= (master_addr >= slave_start_addr[(k+1)*ADDR_WIDTH-1:k*ADDR_WIDTH])
                        & (master_addr <= slave_end_addr[(k+1)*ADDR_WIDTH-1:k*ADDR_WIDTH]);
        end
    end
endgenerate

assign sel[SLAVE_NUM] = ~|sel[SLAVE_NUM-1:0];
//assign wr_vld = {sel[SLAVE_NUM], ~slave_waitrequest};
assign rw_done_all = {sel[SLAVE_NUM], ~slave_waitrequest};
assign rw_done = |(rw_done_all & sel);

assign rd_vld = {sel[SLAVE_NUM], slave_readdatavalid};
assign rdata_vld_t = |(rd_vld & sel);
assign rdata_vld = rdata_vld_t | rdata_vld_r;
always @(posedge clk) begin
	if (avmm_nst==AVMM_IDLE)	rdata_vld_r <= 1'b0;
	else if (rdata_vld_t)		rdata_vld_r <= 1'b1;
end
//assign rd_done = |(rd_vld & sel);
//assign wr_done = |(wr_vld & sel);

//---------------------------------------------------------------
always @(posedge clk) begin
    if ((avmm_st==AVMM_IDLE) & (avmm_nst!=AVMM_IDLE)) begin
            master_addr_r         <= master_addr;
            master_read_r         <= master_read;
            master_write_r        <= master_write;
            master_writedata_r    <= master_writedata;
            master_byteenable_r   <= master_byteenable;
    end
end

assign slave_addr       = master_addr_r;
assign slave_writedata  = master_writedata_r;
assign slave_byteenable = master_byteenable_r;

//---------------------------------------------------------------
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAopnPg00Su4OuheezzZFcdfh5RbEH99Hz/hA9tAp8HHkjMPg0DaFqHionXZ8JfpmV5AcZz0gP0Qq4jcLf0uMezXhWM6+t8FwyYkt74jMdaaN7GLHZhfTMipvDJyW3le0P1X3k6EZ3x2JjhSVxIOLjXbMYH5N2xeCPnvecWtNUFhhf8M9Y0YGIoYd2Z4Xdzj7qJYohLY036g3fF+9TKLNgRh3O9G9t8KBKKjfkbBuHGor2madR16Qx6TRakwOm9EnRd3L5lAKtbDqxvAYcJb4SpIWb6GZx6dYIroMSjgod9l0Pds61vgAhyc3bpyvvPDQDZPHfaQmxTTqMGiFKVbzpJZ0CWnqKu8DCnrP6jMZBRiGHhX1gqJ1cjzCp5IkNjI1NMckkxZlEuNBg9bwGE9FSG4VbiQ+R+zuWxO6In5/4t/hsh5Wgox8L01fygB8pfYv7O7mBzRXTtdWRvQ5L13WlrB4abVNBiNhmWcwOOjen0Uc7PMsWdqri6q7HO/gOyEbXAgzh/vKeLa/IvBmpZDUh4GwXMkmdAbF1aqSYkow8rKQEeYvwBYD69aixikdi9E02zq2Klw6YchMoz+gIkAgGEcDQX0xGIv6Yr/9R9bT1cIZAnrxgdXTPEgU7DEHzwVV7HIEYVCdHITXidIU1uhPl97IWDRc+JV4XRc0Qy8o2hPx39nnlKfdk67tHntkDPlRZXX/+8e2evOUXk7KrWgego5/w4KGToCkGqIfW5S0E2Nn2aPqcwxU5h6Cppn3PgDuKRQIJT208ZIXfdkH4oFTGVl"
`endif