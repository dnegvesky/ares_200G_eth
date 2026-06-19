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


module eth_f_word_delay_mlab #(
    parameter WIDTH         = 32,
    parameter SIM_EMULATE   = 0
) (
    input 	       i_clk,
    input              i_rst,
    input [2:0]        i_delay,
    input [WIDTH-1:0]  i_data,
    output [WIDTH-1:0] o_data
);

    wire    [WIDTH-1:0] o_data_int;
    reg     [WIDTH-1:0] o_data_reg;

    reg [2:0]   write_ptr;
    reg [2:0]   read_ptr ;

    always @(posedge i_clk) begin
       if (i_rst) begin
	  write_ptr <= 3'd0;
	  read_ptr  <= 3'd0;
       end
       else
	 begin
            write_ptr <= 3'(read_ptr + i_delay);
            read_ptr <= 3'(read_ptr + 1'b1);
	 end
    end

    eth_f_mlab #(
        .WIDTH       (WIDTH),
        .ADDR_WIDTH  (5),
        .SIM_EMULATE (SIM_EMULATE)
    ) sm0 (
        .wclk       (i_clk),
        .wena       (1'b1),
        .waddr_reg  ({2'b00, write_ptr}),
        .wdata_reg  (i_data),
        .raddr      ({2'b00, read_ptr}),
        .rdata      (o_data_int)
    );

    always @(posedge i_clk) begin
        if (i_rst)
            o_data_reg <= '0;
        else
            o_data_reg <= o_data_int;
    end

    assign o_data = o_data_reg;
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqxFJ4SWiMbfCr+xx1D9NOOxs/1fsSaN6L1ebgVPs1ZYdftT6NihoeyLmKDn9Xf6UMYJtYhVeRPeONzA2AYJthn4H+P/y9VP1z4j4dX1Z7YcJbZWHs1vEuFABx8AWSYs1Qzy2kw0mBSDc4AekrIOYH6lq1yQg1/FTOOtwx+m7KkmN3no9VSK5C9I+8BfbdE3Q5+4lbjZj3ScCgpHJgpQEYFv7IZx+FTWU30purF+Wd2+SUOnuWXeMuWc/1evbN85mOqRKD+m7gbmq5gjV8E1jvUrLRJbPmA/+5D6E7c9vLjEQUCyPy/RnsNz5sLhuHkt2TwnYZIs0Z5Cvoh1VGLDcv9LW0QuxZlLjViR9dH7d2a25ejZYWNP5NhwhtiFLOkEUK1skdcQ5kvbZ1dFgn1buo42uBfZubETg9AxGYSd/erLVAYvY4kNGzRFlluQ5hvYnBwHMQVJlqcPWNEXJxpegbfhkfVChkd5eAKjLBPlcpVKzZQUSCNLANwXOrwzvm9pc9FiKmRtbqvXkySIJ6lwMpiHtxXb0/A78xYHtGnBy/Fs4M2kD1nGHtaQBHgaD9J33HQdSZ2SkUPC7Y+BoCOi7or/yZttBLL9tJHY91fylK3mydwXagNYDwiWPw9zaYFIxM3KISqPXN7Z0VyNmVaJrKdi2CqzZfcm5GoEzaOLNS9ALKjVViswAS44UuaeD/Ll7xlO3e4PXlo72YDnMM9AWnRqWA8npHJWhGIjIxiN53PDc6lHXAezYl5pYP+t2CiRGcjFW0AzwDvJ6atVaDZIyoXY"
`endif