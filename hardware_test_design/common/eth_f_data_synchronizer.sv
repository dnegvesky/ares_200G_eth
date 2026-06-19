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


module eth_f_data_synchronizer #(
    parameter DATA_BCNT   = 0,
    parameter CTRL_BCNT   = 0,
    parameter FIFO_ADDR_WIDTH  = 6,
    parameter SIM_EMULATE = 0
) (
    input   logic                   i_arst,

    input   logic                   i_clk_w,
    input   logic [0:CTRL_BCNT*8-1] i_ctrl,
    input   logic [0:DATA_BCNT*8-1] i_data,
    input   logic                   i_valid,

    input   logic                   i_clk_r,
    input   logic                   i_read_req,
    output  logic [0:DATA_BCNT*8-1] o_data,
    output  logic [0:CTRL_BCNT*8-1] o_ctrl,
    output  logic [0:7]             o_valid
);

    logic           w_reset;
    logic           r_reset;
    logic   [0:8]   w_reset_reg;    /* synthesis dont_merge */

    eth_f_reset_synchronizer rsw (
        .clk        (i_clk_w),
        .aclr       (i_arst),
        .aclr_sync  (w_reset)
    );

    eth_f_reset_synchronizer rsr (
        .clk        (i_clk_r),
        .aclr       (i_arst),
        .aclr_sync  (r_reset)
    );

    logic   [0:DATA_BCNT*8-1] i_data_reg;
    logic   [0:CTRL_BCNT*8-1] i_ctrl_reg;
    logic   [0:8]             i_valid_reg;    /* synthesis dont_merge */
    logic   [0:7]             i_read_req_reg;    /* synthesis dont_merge */

    logic   [0:DATA_BCNT*8-1] read_data;
    logic   [0:CTRL_BCNT*8-1] read_ctrl;
    



    always_ff @(posedge i_clk_w) begin
        i_data_reg  <= i_data;
        i_ctrl_reg  <= i_ctrl;
    end


    logic   [FIFO_ADDR_WIDTH-1:0]   wptr            [0:8];  /* synthesis dont_merge */
    logic   [FIFO_ADDR_WIDTH-1:0]   wptr_sync_reg   [0:7];  /* synthesis dont_merge */
    logic   [FIFO_ADDR_WIDTH-1:0]   wptr_sync;
    logic   [FIFO_ADDR_WIDTH-1:0]   rptr            [0:7];  /* synthesis dont_merge */

    eth_f_pointer_synchronizer #(
        .WIDTH  (FIFO_ADDR_WIDTH)
    ) ps (
        .clk_in     (i_clk_w),
        .ptr_in     (wptr[8]),
        .clk_out    (i_clk_r),
        .ptr_out    (wptr_sync)
    );

    genvar i;
    generate
        for (i = 0; i < 8; i++) begin : rptr_loop

            always_ff @(posedge i_clk_r) begin
                wptr_sync_reg[i]    <= wptr_sync;
                i_read_req_reg[i]   <= i_read_req;

                if (r_reset) begin
                    rptr[i] <= {FIFO_ADDR_WIDTH{1'b0}};
                    o_valid[i]  <= 1'b0;
                end else begin
                    if ((rptr[i] === wptr_sync_reg[i]) || (i_read_req_reg[i] === 1'b0)) begin
                        rptr[i] <= rptr[i];
                        o_valid[i]  <= 1'b0;
                    end else begin
                        rptr[i] <= rptr[i] + 1'd1;
                        o_valid[i]  <= 1'b1;
                    end
                end
            end

            eth_f_mlab #(
                .WIDTH      (DATA_BCNT),
                .ADDR_WIDTH (FIFO_ADDR_WIDTH),
                .SIM_EMULATE(SIM_EMULATE)
            ) mem_data (
                .wclk       (i_clk_w),
                .wdata_reg  (i_data_reg[DATA_BCNT*i+:DATA_BCNT]),
                .wena       (1'b1),
                .waddr_reg  (wptr[i]),
                .raddr      (rptr[i]),
                .rdata      (read_data[DATA_BCNT*i+:DATA_BCNT])
            );

            eth_f_mlab #(
                .WIDTH      (CTRL_BCNT),
                .ADDR_WIDTH (FIFO_ADDR_WIDTH),
                .SIM_EMULATE(SIM_EMULATE)
            ) mem_ctrl (
                .wclk       (i_clk_w),
                .wdata_reg  (i_ctrl_reg[CTRL_BCNT*i+:CTRL_BCNT]),
                .wena       (1'b1),
                .waddr_reg  (wptr[i]),
                .raddr      (rptr[i]),
                .rdata      (read_ctrl[CTRL_BCNT*i+:CTRL_BCNT])
            );
        end

        always_ff @(posedge i_clk_r) begin
            o_data <= read_data;
            o_ctrl <= read_ctrl;
        end

        for (i = 0; i < 9; i++) begin : wptr_loop
            always_ff @(posedge i_clk_w) begin
                w_reset_reg[i]  <= w_reset;
                i_valid_reg[i]  <= i_valid;

                if (w_reset_reg[i]) begin
                    wptr[i] <= {FIFO_ADDR_WIDTH{1'b0}};
                end else begin
                    if (i_valid_reg[i]) begin
                        wptr[i] <= wptr[i] + 1'd1;
                    end else begin
                        wptr[i] <= wptr[i];
                    end
                end
            end
        end
    endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMArYe40HOY7NiaKk+++KDRwY0GL2GCUHv/wg+OcgDwxwg78vKIxAj/thWUwpbUwmVsM0Ato8ZxYLDp67CaGy6bMLkGS9sBlLX3nRD1sCmfNFXIHteELd7XED1I1bBqAYw4NO5o/RLMYDwWjnJM+0g18jeb/yDxXa9f8/IlI5k99s6q7Pa/y2S3cFTo3Iarw+g5nD/UJwd7F74MgFZJ0KNYka1kaKOl08By1kfzB83FgsJamtKI2+QCsvVFKHX6ez3JfBFCEBBgwRf6euBb090Fx4EjpDeLop07j/cplEBAVBGR5kEOR4sDRl0oF5Z+Kuu0zK6Zre9hHvui7TF/fzfCtMPJj3RMzHjysOvvj19U4gFqsyfWh48Jp45A6X9GSB2ZEIabF8ZoyUCBDaqEPhjj21V7NGLg++SPMui1ksU2OXMNBzE+Z+kB9DmAuN2Lr89aVZNpgd02PuGHBqV2oOgdxNvriGmGSgk9oQUXz0okgppolu2sDXv07ZREr+udEfnMbNSZfegoU5M1uwzEqXTKlMY+7A1fvT3M2jce6zlNxunU79CalplQ+l6fJSojv3D4uT6bLQd8wuvUCua1W3kNfBwS0yxsA6163PG5skLuNlmfxvS7iVHluV/YQ/MrwRTnvk7lpMX/eZs05nKr/b3fl3hFR9gMmNBKzfYgy5Q/RRKmfcu6+dPagrZ59i96wbDKWc7gvwhj8MT1ZXdPCIfpD5Nb1DAjV0oSz2JHruyjIRxyzI+eYlU9cXVH246shVOZQf04TfE6nrxQYkJHGCFNhB"
`endif