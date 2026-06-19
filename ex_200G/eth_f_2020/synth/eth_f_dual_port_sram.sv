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
module eth_f_dual_port_sram #(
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
           fifo_altsyncram.outdata_reg_b   = "UNREGISTERED",
           fifo_altsyncram.ram_block_type  = "M20K",
           fifo_altsyncram.intended_device_family = "Agilex";

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqy6R3uP6X2x255fGHxyRpiK6nlLACOcTm3HcokxZBMKNqGILTnpoBRmCntq4uBIYwmfIxlDqhDQY7UXNJUf9GlE2pq4zrv/t34CIylDkS3iyos8vn7zg6wHjmD8opH6eHE5qsT5HxHl0lspgC0GfMxXW3qH6uHiRPFXS2ys6+S3F6L7fP/FHp93GH0Lz5usaygn96vmwZ1kmrfI2tvpE2lxsaHDdyuvnpLyhnsjSACv//I8vmAtLfHG9O/fz/OKlytiXuvncpKSVBE+VWMPtPpt+QJFsZVkBe7yEtY8h3RtoaBTwd23ECi2icOAIF4xpdJhT9AS2dfIfto/6CzOWnhVG9gb2YFePUMY94UK/BOM2OGZYN4cyVGhdsYrky07neegTBZ+z78gwr95va6lrFkfYyswS8tfhUIL2HbZPZcDoAfTrif6Ie8/MBWmCQ7QOxuwrBMT1UB+hq2vr3PDNQX4OKWTVjD1Wnpzuqasbt3mKI5bdghgorpec9Qvo6E70iZjtmh4blT6oz4YnsvdRV1fxqmSTFsAN/mQT9hog5vqsSc3YnhLEzcSfCzBKIxMjv2+bBzqA+qP+8RmF9mke0ZD72fmVwEh9AChhIoC1TbKpa88UyA1r2WHbD83xTYuKSWuJJ95T0aUfPmz8yiH/vaB2tTI/tvxFnuk9H56KKKz+KLLgveKYa0RtjFHw39pMDlMFGHala/jRRvD/vc3DM1ZxD/WCBeABMVFCFYMhJxK6pucqUbM6aInJYbh5W8r0D1gIAY53wUi/A/2H/g0HeGQ"
`endif