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


// synthesis translate_off
`timescale 1ns / 1ps
// synthesis translate_on

module eth_f_data_sync #(
    parameter WIDTH = 32
) (
    input   logic               aclr,

    input   logic               clk_in,
    input   logic   [WIDTH-1:0] data_in,
    input   logic               clk_out,
    output  logic   [WIDTH-1:0] data_out
);

    logic   reset_in;
    logic   valid;
    logic   valid_last;
    logic   valid_sync;

    logic   ack;
    logic   ack_last;
    logic   ack_sync;

    logic   [WIDTH-1:0] din_reg;

    always_ff @(posedge clk_in or posedge aclr) begin
        if (aclr) begin
		valid <= 1'b0;
        end else begin
            valid   <= ~ack_sync;
        end
    end

    always_ff @(posedge clk_in) begin
	    valid_last <= valid;
        if (valid && !valid_last) begin
            din_reg <= data_in;
        end else begin
            din_reg <= din_reg;
        end
    end

    always_ff @(posedge clk_out) begin
        ack         <= valid_sync;
        ack_last    <= ack;

        if (ack && !ack_last) begin
            data_out <= din_reg;
        end
    end

//    eth_f_reset_synchronizer rst_sync_0 (
//        .aclr       (aclr),
//        .clk        (clk_in),
//        .aclr_sync  (reset_in)
//    );

    eth_f_altera_std_synchronizer_nocut rst_sync_0 (
        .clk     (clk_in),
        .reset_n (1'b1),
        .din     (aclr),
        .dout    (reset_in)
    );

    eth_f_altera_std_synchronizer_nocut valid_sync_0 (
        .clk     (clk_out),
        .reset_n (1'b1),
        .din     (valid),
        .dout    (valid_sync)
    );

    eth_f_altera_std_synchronizer_nocut ack_sync_0 (
        .clk     (clk_in),
        .reset_n (1'b1),
        .din     (ack),
        .dout    (ack_sync)
    );
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqwy+zzeLZr+QNG/hWd37GfXRZJTQGr1686OhL0wFMCdAemIoyCSN6ay6nCA4BZJ7mqPBe5VSlPkH3hsZLJhAKfMP54Vo/ZeOC9l71kNmnIC6BjLsf+KJFapGLY3dCj9vR2uXmYQnalQ3NcdPtzHSTGhnVk7Ao0c3QFh9Ob9mHFkX0/7AErrJcTCuhfazb+7UVOpaEFfROcuDGiYBUs3crtq/vhbqPvy3kR1K3s3oqupSHzfUpRGZ4bVParo1u4hOfC6JYO6ObCM+Fb/tXNjDeFf9SAWr5yHpZPKyGib5+sNfmlI8AW9QaV7xB/cH3FZSF/Ur17MrHssoL38sGU1VfL4irv3IgObFc+DDKSwlth7oqCJ0Pt+o5S7ACKlbXYkMXxy/4zbbVymJ4cmBAB/gMNrIecLxMP9BxK9MvVdrxbUIRaczl0JRedUtOY5/Q5U4c+loaXUDgIMKN01QkUzjca44sO8yHvcg//LT1P+TMJBg1672fmZaqbfaBHNne2iNE+UCYlO4xb3+16R3Z58FA9jyat2J88Nb/vQjNl73N4k/IG9VhKelWbVibEWA+wMg96PmrkSDlomoAgqYpDthn/pVCMk73Xr46TZ5xr7HrdwLh6Korj8rJVC4fZK54M8nYPXE2mzICAdC/2/5fEuGEBAnDw7oagmo7GYmmsMJtEjgUnlalhQ84XHHSOpGp7DNV4YknbijDtSaSlgk/uNDNaCnFK0BlQWNIS8qCY1qi7DCsYNFu4LoI8ZU894JC+Ky3jTCxMVL8t5YzdQg4Uceaub"
`endif