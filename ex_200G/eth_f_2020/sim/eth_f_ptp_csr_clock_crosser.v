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


//------------------------------------------------------------------------------
//
// Filename         : eth_f_ptp_csr_clock_crosser.v
//
//==============================================================================
//
// Description         :
// DATA_BUFFER_MODE = 0, 
//        no data buffer. sdc constraint for o_out_data to next_flop required.
// DATA_BUFFER_MODE = 1, 
//        i_in_data is flopped to out_data_buffer.
//        out_data updates value when out_valid=1;
//
//------------------------------------------------------------------------------
`timescale 1 ps / 1 ps

module eth_f_ptp_csr_clock_crosser #(
    parameter SYNC_DEPTH = 3,
    parameter DATA_WIDTH = 8,
    parameter DATA_BUFFER_MODE = 0
) (
    input                       i_in_clk,
    input                       i_in_rst_n,
    input                       i_in_valid,
    input   [DATA_WIDTH-1:0]    i_in_data,
    input                       i_out_clk,
    input                       i_out_rst_n,
    output                      o_out_valid,
    output  [DATA_WIDTH-1:0]    o_out_data
    
);

// valid
reg     in_transfer_valid;
wire    out_transfer_valid;
reg     out_valid;
// Data buffers
wire [DATA_WIDTH-1:0] in_data;
// reg  [DATA_WIDTH-1:0] in_data_buffer;
// (* altera_attribute = {"-name SYNCHRONIZER_IDENTIFICATION OFF"} *) reg [DATA_WIDTH-1:0] out_data_buffer;
reg  [DATA_WIDTH-1:0] out_data_buffer;
reg  [DATA_WIDTH-1:0] out_data;


// -------------------------------------------
// i_in_clk
// -------------------------------------------
// flop - ensure no combi involved in clock crossing
always @(posedge i_in_clk) begin
    if (~i_in_rst_n) begin
        in_transfer_valid   <= 1'b0;
        // in_data_buffer <= {DATA_WIDTH{1'b0}};
    end
    else begin
        in_transfer_valid   <= i_in_valid;
        // in_data_buffer      <= i_in_data;
    end
end
assign in_data = i_in_data;

// -------------------------------------------
// clock crossing
// -------------------------------------------
// Clock cross the data valid (clean, no combi)
eth_f_altera_std_synchronizer_nocut #(
    .depth(SYNC_DEPTH)
) valid_sync (
    .clk        (i_out_clk),
    .reset_n    (1'b1),
    .din        (in_transfer_valid),
    .dout       (out_transfer_valid)
);

// Clock cross the multi-bit data (clean, no combi)
generate if (DATA_BUFFER_MODE == 1) begin
    always @(posedge i_out_clk) begin
        out_data_buffer <= in_data;
    end
end
else begin
    always @(*) begin
        out_data_buffer = in_data;
    end
end
endgenerate

// -------------------------------------------
// i_out_clk
// -------------------------------------------
generate if (DATA_BUFFER_MODE == 1) begin
    always @(posedge i_out_clk) begin
        if (~i_out_rst_n) begin
            out_valid   <= {1'b0};
            out_data    <= {DATA_WIDTH{1'b0}};
        end
        else begin
            out_valid   <= out_transfer_valid;
            if (out_transfer_valid) begin
                out_data    <= out_data_buffer;
            end
        end
    end
end
else begin
    always @(*) begin
        out_valid   = out_transfer_valid;
        out_data    = out_data_buffer;
    end
end
endgenerate

// Output data
assign o_out_valid  = out_valid;
assign o_out_data   = out_data ;

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqzXbTKEErVRWt1GvuiezaL+WAk1aE9+LHEXkymFOMSQGoN+Ui3PISJSrhwvefjHgSjnhXltwdCzqhRRBIULCaAi/t279BYaoul+OY7wCU98dsxurRKsmQ2V0ugHLwipbDzwVbiLvcvT9o+5hI5oYV0akPhgMvats5PzLp3rTOtHbcCkm37xh6bSLPoVTnd89K4VTtZ2p7GdQmCDNkA2x/PBBMHZDBQX+jkJ/N2zXdV3AxDWSzo+eTHUvOw2I92ZcxaTU82MASzVz/afZx/DV453b7wIZS/JdBWKkVydvR6eJNEowuhNAD1xBWWZzrph49sEqMz6NuyKe1hdeQ++AitVFKnqhM/pdU7OU5y+AnmB/To/g+xyBJuapiGFUzP8di4lBXC526mT+GeWx+2RlGu5pF9+0v+F5uHvhdCp5PSIErB63i7fIZkiSCNkeoPEHwXgWWT/H3e3SGZXnxRv4f3p7GZREN21mRhOxsCVb4bMCOzmcc4/CikfADhTvr16C3uMQApCs+MlcYXpuRmp2r2oj6EUG3I93vgBkHHlKI/7QbQYnCJhTx62NZlk7X3jL4l+GZCr0ckWCjAry9w1gJ7frF1urutlXgkSdnxFxt6fdwmTAVZIoUBr+cCbjz4HeA64BgGl0+nC3GIRnp3az98MBVfW0fgxCs/L/PtKTbPI9Iyz0JfQ5lOhFK2m/LSZwnpJ58TPuZQq7hWBS2+EvX1i1zvKayg4sz20J2VIOhygex8TfrcnjAWXf4zlJOHXEzTdTZth4tP5KTR73qq16h7g"
`endif