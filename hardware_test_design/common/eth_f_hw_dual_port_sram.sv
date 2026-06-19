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


// Dual port RAM module designed to
// infer a RAM block
module eth_f_hw_dual_port_sram #(
    parameter WIDTH     = 8,
    parameter DEPTH     = 16,
    parameter ADDR_BITS = $clog2(DEPTH)
) (
    input                   read_clk,
    input  [ADDR_BITS-1:0]  read_addr,
    input                   read,
    output reg [WIDTH-1:0]  read_data,

    input                   write_clk,
    input  [ADDR_BITS-1:0]  write_addr,
    input                   write,
    input  [WIDTH-1:0]      write_data
);

wire rdenA,wrenB,clocken2,clocken3;
wire [WIDTH-1:0] dataB;
assign rdenA = 1'b1;
assign wrenB = 1'b0;
assign clocken2 = 1'b1;
assign clocken3 = 1'b1;
assign dataB = {WIDTH{1'b1}};
altsyncram fifo_altsyncram
    (
// Read 
        .clock0          (write_clk),
        .clocken0        (1'b1),
        .aclr0           (1'b0),
        .address_a       (write_addr),
        .byteena_a       (1'b1),
        .wren_a          (write),
        .rden_a          (rdenA),
        .data_a          (write_data),
        .q_a             (),
        .addressstall_a  (1'b0),
// Write
        .clock1          (read_clk),
        .clocken1        (1'b1),
        .aclr1           (1'b0),
        .address_b       (read_addr),
        .byteena_b       (1'b1),
        .wren_b          (wrenB),
        .rden_b          (read),
        .data_b          (dataB),
        .q_b             (read_data),
        .addressstall_b  (1'b0),
        .eccstatus       (),
        .clocken2        (clocken2),
        .clocken3        (clocken3)
    );
 
  defparam fifo_altsyncram.width_a         = WIDTH,
           fifo_altsyncram.widthad_a       = ADDR_BITS,
           fifo_altsyncram.width_byteena_a = 1,
           fifo_altsyncram.numwords_a      = 1 << ADDR_BITS,
			  fifo_altsyncram.width_b         = WIDTH,
           fifo_altsyncram.widthad_b       = ADDR_BITS,
           fifo_altsyncram.width_byteena_b = 1,
           fifo_altsyncram.numwords_b      = 1 << ADDR_BITS,
           fifo_altsyncram.maximum_depth   = DEPTH,
           fifo_altsyncram.lpm_type        = "altsyncram",
           fifo_altsyncram.operation_mode  = "DUAL_PORT",
           fifo_altsyncram.outdata_reg_b   = "CLOCK1",
           fifo_altsyncram.ram_block_type  = "M20K",
           fifo_altsyncram.intended_device_family = "Agilex";

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAodOcW+m9XjqbuncUdRxl0HXTaVa7Bs8DUdPjP5hRpL9YcH5UMy5GNqZD3oQAjjgBAxSEkKsd2HDM9W/Q8SjYfDT9hELYUqwJe74vfVjQsnBuaCvLU5Uow/WPxBBGbZucQyZ4vtl68UdM+3R540ROKQbGUda5JWl3eyMIQ6Y2zlRFzWuiME5cX2tNj5Q3GQ9vlqXYZr3S+9RNhGp2KBhqH03Scr5DidL9Fon0507y7YjKZvBtCzaYzj9uFswLHN8CgJirWfetdML4E5Euy/CD1xfkT5339ioLEk+iWphY4ou1PxtCaV/eb6xeW3Sq1FPAI65oMzcCO5xIMvNa4wSBfPIz9rpSM5sQMEPMRhmkOePPBroZUxGpsIYNBpO68e41O7Q1Yrj6PUsTca/RqbQ7tPLA+/3hu9rHKlbY2N8wub7uRwmZwNTH0Gp1194/tS22V71ZFViKHZFYpXEGlwAO0dRnOA3C2Sx8TyBTcDd2SmNCu8foNfqdq3woeAARpcD2pvyM11VBFd24Bj5qrR3RGx+i6u9GVQINQhg8jVMBNi7jRKuZKjs2A2oyHurKMnq6s7GDBBKVdjbDzbmm41fvn/4uFgc+7QHtPdT/RWCHlD/tS3Iec30AP524uokKLuWhzg65pNv8dKB04HEwptNN4rHdmo31++LtSdOgp9Z2k5ERLJnASLe7HEcqsX37t2oyqGMFAELaIe0AMMCJV+q0m8x2PpR0AaLgOmD++IzA9KJ5vKqLBXvmw/bHdVe2LvDG3QpBFUm5ljRJHoYt/zwgM+"
`endif