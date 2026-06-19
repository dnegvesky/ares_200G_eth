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


module eth_f_hw_dual_clock_fifo #(
    parameter WIDTH = 8,
    parameter DEPTH = 16,
    parameter LO_THRSH = 10, 
    parameter HI_THRSH = DEPTH-10
) (
    input              areset,

    input              read_clk,
    output [WIDTH-1:0] read_data,
    input              read,

    input              write_clk,
    input  [WIDTH-1:0] write_data,
    input              write,

    output             lo_thrsh,
    output             hi_thrsh,

    output             empty,
    output             full
);

    localparam ADDR_BITS = $clog2(DEPTH);
    localparam PTR_BITS  = ADDR_BITS + 1;

    wire [PTR_BITS-1:0]  write_ptr, write_ptr_sync;
    wire [PTR_BITS-1:0] fifo_stat_wr, fifo_stat_rd;
    wire [PTR_BITS-1:0]  read_ptr, read_ptr_sync;
    wire [ADDR_BITS-1:0] write_addr = write_ptr[ADDR_BITS-1:0];
    wire [ADDR_BITS-1:0] read_addr  = read_ptr[ADDR_BITS-1:0];
    wire [PTR_BITS-1:0]  read_ptr_when_empty = write_ptr_sync;
	 wire [PTR_BITS:0]  write_ptr_when_full_tmp = read_ptr_sync + DEPTH;
    wire [PTR_BITS-1:0]  write_ptr_when_full = write_ptr_when_full_tmp[PTR_BITS-1:0];

    assign empty = (read_ptr  == read_ptr_when_empty);
    assign full  = (write_ptr == write_ptr_when_full);

    assign lo_thrsh = fifo_stat_rd[ADDR_BITS-1:0] < LO_THRSH;
    assign hi_thrsh = fifo_stat_wr[ADDR_BITS-1:0] > HI_THRSH;

    assign fifo_stat_rd = (write_ptr_sync[ADDR_BITS-1:0] - read_ptr[ADDR_BITS-1:0]);
    assign fifo_stat_wr = (write_ptr[ADDR_BITS-1:0] - read_ptr_sync[ADDR_BITS-1:0]);

    eth_f_hw_dual_port_sram #(
        .WIDTH      (WIDTH),
        .DEPTH      (DEPTH)
    ) ram (
        .read_clk    (read_clk),
        .read_addr   (read_addr),
        .read        (read),
        .read_data   (read_data),
        .write_clk   (write_clk),
        .write_addr  (write_addr),
        .write       (write),
        .write_data  (write_data)
    );


    wire write_rst_sync;
    eth_f_reset_synchronizer rst_sync_wr (
        .clk            (write_clk),
        .aclr           (areset),
        .aclr_sync      (write_rst_sync)
    );
    eth_f_hw_binary_counter #(
        .WIDTH  (PTR_BITS)
    ) write_addr_counter (
        .clk    (write_clk),
        .reset  (write_rst_sync),
        .incr   (write),
        .count  (write_ptr)
    );
    wire read_rst_sync;
    eth_f_reset_synchronizer rst_sync_rd (
        .clk            (read_clk),
        .aclr           (areset),
        .aclr_sync      (read_rst_sync)
    );
    eth_f_hw_binary_counter #(
        .WIDTH  (PTR_BITS)
    ) read_addr_counter (
        .clk    (read_clk),
        .reset  (read_rst_sync),
        .incr   (read),
        .count  (read_ptr)
    );
    eth_f_hw_pointer_synchronizer #(
        .WIDTH      (PTR_BITS)
    ) wr_ptr_sync (
        .input_clk  (write_clk),
        .input_ptr  (write_ptr),
        .output_clk (read_clk),
        .output_ptr (write_ptr_sync)
    );

    eth_f_hw_pointer_synchronizer #(
        .WIDTH      (PTR_BITS)
    ) rd_ptr_sync (
        .input_clk  (read_clk),
        .input_ptr  (read_ptr),
        .output_clk (write_clk),
        .output_ptr (read_ptr_sync)
    );
endmodule

module eth_f_hw_binary_counter #(
    parameter WIDTH = 8
) (
    input                   clk,
    input                   reset,
    input                   incr,
    output reg [WIDTH-1:0]  count
);
wire [WIDTH:0]  count_tmp= count + 'd1;

    always @(posedge clk) begin
        if (reset) begin
            count <= 'd0;
        end else begin
            if (incr) begin
                count <= count_tmp[WIDTH-1:0];
            end else begin
                count <= count;
            end
        end
    end
endmodule


`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMArOYCG8+ERNC2DN1sky6OrVkSF7R8qtRf1zHp2hoJnIxhWnJQL4iDXn5e+ZQA1921D/9lGg46QjhJDOPNwvs0ITFNrPP9aMkk8gf0dR5xxhUB7CEjPsay2XtxdxxfXa+e0Byng0fAvj4Irh84Ss9URhS4WXpiKtbgaSEvhZXmKeQcjoXnw0q4dd954yYrMFoD4qohbtkQywAXuJigGuzKz8tfX0d/smMDGSh+ivVKY+jMerK1N7Hp08ZsAWJb13M0UWINGfoNEfu2y2g7ZWQ+w9xYdfmCGUQiihrWLcw+dft7pNjOEGINcWstXoF6fMlNtI2fBh2K/LubXlMfb68JbRhUblL1nTQIFdEkCvhJTv0KLhyiHKCESNPIIOBckZXmidw2tH/CsCTiSSTPHHqT0SzPIYa/NpfcMvSoGmD3PF2mhEiHsnTo6bFTmsqciI2YYOkOZEW3oHrCIpsJq6v6qc1pT250YvZpumXVnvePTEAqVGHmAu8VKNKzBqFram+LAi6v5qCef0yRfAzs56QhZddB3KH1QXFHM5OymhJB8jFU5ROwXEodIfKL/5P/diB7hpxsXMaNGcmFYisRqqBlP+1UPNUJeoghElHIyu7ZmM4UTxaQcjzC4CFzv/MRygwTKUUyqkYaasIWEJK5O3JwUFwnTuB2sd73PvXP6byEei/jrxS+U6EpKCsW5DFp0vKByAj03qzDeVVuWZnT0syIxGQqNgrbrWcwfFpqAY1zv+sVvYwIM8v3nV1erKtpauoCUvGAhBQ7Blvov+J5P13Cxp"
`endif