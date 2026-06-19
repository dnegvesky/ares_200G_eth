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


module eth_f_50g_avst2if_pp (
    input   logic               i_clk,
    input   logic               i_reset,

    // Client interface
    input   logic               i_valid,
    input   logic   [127:0]     i_data,
    input   logic               i_sop,
    input   logic               i_eop,
    input   logic   [3:0]       i_empty,
    input   logic               i_error,
    input   logic   [63:0]      i_preamble,
    input   logic               i_skip_crc,

    output  logic   [0:2][63:0] o_data,
    output  logic   [1:0]       o_num_valid,
    output  logic   [0:2]       o_inframe,
    output  logic   [0:2][2:0]  o_empty,
    output  logic   [0:2]       o_error,
    output  logic   [0:2]       o_skip_crc
);

    enum logic {INFRAME, IDLE} mode;

    logic   [1:0]   num_valid_next;
    logic   [0:2]   inframe_next;

    always_ff @(posedge i_clk) begin
        o_data      <= i_sop ? {i_preamble, i_data} : {i_data, 64'd0};
        o_empty     <= {3{i_empty[2:0]}};
        o_error     <= {3{i_error}};
        o_skip_crc  <= {3{i_skip_crc}};
        o_num_valid <= num_valid_next;
        o_inframe   <= inframe_next;
    end

    always_comb begin
        if (i_reset) begin
            num_valid_next = 2'd0;
            inframe_next   = 3'b000;
        end else begin
            if (i_valid) begin
                if (mode == INFRAME) begin
                    if (i_eop) begin
                        if (i_empty[3]) begin
                            num_valid_next = 2'd1;
                            inframe_next   = 3'b000;
                        end else begin
                            num_valid_next = 2'd2;
                            inframe_next   = 3'b100;
                        end
                    end else begin
                        num_valid_next = 2'd2;
                        inframe_next   = 3'b110;
                    end
                end else begin
                    if (i_sop) begin
                        if (i_eop) begin
                            if (i_empty[3]) begin
                                num_valid_next = 2'd2;
                                inframe_next   = 3'b100;
                            end else begin
                                num_valid_next = 2'd3;
                                inframe_next   = 3'b110;
                            end
                        end else begin
                            num_valid_next = 2'd3;
                            inframe_next   = 3'b111;
                        end
                    end else begin
                        num_valid_next = 2'd2;
                        inframe_next   = 3'b000;
                    end
                end
            end else begin
                num_valid_next = 2'd0;
                inframe_next   = 3'b000;
            end
        end
    end

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            mode    <= IDLE;
        end else begin
            if (i_valid) begin
                if (i_eop) begin
                    mode    <= IDLE;
                end else begin
                    if (i_sop) begin
                        mode    <= INFRAME;
                    end else begin
                        mode    <= mode;
                    end
                end
            end else begin
                mode    <= mode;
            end
        end
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fmXRWr11//EJhlfthpejGCXo0naibIq4HFDyraRW/3DIPdegY3HO9acMsmkkLT2TWXbyqxFnQRC3IGyCPxAJ/sWI+0xW6DBeHa8oclV3bKCMBBrxsyJsYWYdR4zI4jE32zfOdDy1AUQj/XpqZnnEitXow6nh09jpm4/XHeYtJ2DgBO/wLHL+MXEAJsBWw7Fiw7VV9K7d8ITe1rx7ckcXCLiZ/GuIsgNRU6xhrrCcTT6My0ltpaUW+FFLBJfTp4SxZdwuPjkLZNFoBll5t1uShd+7Ew55tj65kedOSWi9oCqok11iwd41jNe4+lXJ6IzUzk7e3F0wwUYuEUmRXIab45829/UQ4hFSJLFbTCho/kM85RqZF6SnFNTmW/+QbJJzuwxzlHYpDNW4APFCbo2Qq5ImAa6TXWRxgGi9a61b00R+bvRRK2mqdWGn9NSzBakrgbhD52bcJ8pFz5Z/CfDAzO8G3Qn3SY74yRiL3ylieYNoYkYZwypJngdX0yD2ZmogcHPEBGMlitPd0rFJkeKo60ISnGTsKM20Io86KkJBZYGAJ3nXTwrIUCccry+X8cu1pt6dKtRt5A+2ZWW3DlR9LXOg0jkzM2S3uxPsN8RgGSF26TfIiYVgZIVJZ5l+sk6VKWYQx7GDlm0Gpvat9KOwC/iXqunftaJyMDeDHD/e/uDfkWd3wMWutDLPOW8VznMPlf/3mRm0xwQgDx9RPe3eyvGSRRjOH+LT87bbN04kBB2LcpJAECL82TiJRi8uZ2MWccXyAsdyjrM8ZntTt9HCyBO"
`endif