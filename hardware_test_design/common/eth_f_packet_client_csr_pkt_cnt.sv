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

module eth_f_packet_client_csr_pkt_cnt(
        input  logic                  clk,
        input  logic                  rst,

        //---stat interface---
        input  logic                  cnt_clr,
        input  logic                  cnt_in_vld,
        input  logic [7:0]            cnt_in,
        output logic [63:0]           cnt_out
);

logic [7:0]       cnt_sync;
logic [55:0]      cnt_high;
logic             cnt_b7_r, cnt_b7_r2, cnt_in_overflow;
logic             cnt_clr_r;

//---------------------------------------------
logic    cnt_vld_sync, cnt_vld_r, cnt_vld_r2, cnt_vld;
always @(posedge clk) begin
    if (rst) begin
        cnt_vld_sync <= 1'b0;
        cnt_vld_r    <= 1'b0;
        cnt_vld_r2   <= 1'b0;
    end else begin
        cnt_vld_sync <= cnt_in_vld;
        cnt_vld_r    <= cnt_vld_sync;
        cnt_vld_r2   <= cnt_vld_r;
    end
end
assign cnt_vld = cnt_vld_r & !cnt_vld_r2;

//---------------------------------------------
always @(posedge clk)     cnt_clr_r <= cnt_clr;
always @(posedge clk) begin
    if (rst | cnt_clr | cnt_clr_r) begin
        cnt_sync   <= 8'b0;
    end else if (cnt_vld) begin
        cnt_sync   <= cnt_in;
    end
end

assign cnt_in_overflow = cnt_sync[7] & !cnt_in[7];
assign cnt_out = {cnt_high, cnt_sync};

always @ (posedge clk) begin
    if (rst | cnt_clr | cnt_clr_r) begin
        cnt_high <= 0;
    end else if (cnt_vld & cnt_in_overflow) begin
        cnt_high <= cnt_high + 1'b1;
    end
end

//---------------------------------------------
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAqFVJDt0+SBNPjIWOro8Hg52TbGgt5vgGYEKjE+jWWKVmR19+HpSJvu/36Ry1fgP0LWKoNCbHcCdmb736FXuv/AueGrnw5LMQ61DZDGKpzN40XHk2DcF2as7Ue8n9IVDTIWZA0lzMdqUvUYKoW1h83NiR8TuEx8mgoEj1s5PJuEEpWhkbVWbHWkIDJbwKIl4+/qnlX1ZCwcnRUm+wThWhmhIFhcKT0jzHmxIw7dWkyWKVBO4Wqbhyp9oInX5Maa681j2bzv0bdnoLJ6uByNmX6+vGgq2Gu4DvGr+9J8gHQI1xxU5s/e4dHMBcZWobF/o0yrhj4IJItAWPJ/bUSmF1sDsPiyRhL9C+1jMjtkz0LgBVPMyfgQjCu3vLRLZPud+EzVWfGYkrShGTd9DIwYuntBVnBDyikZ5E4PDRyu7CkssoaKzltzH5I2fAHH42NwcjOUQTu5+FP8isRPjevjgqCA2JciHg3wVpKAe+v7W8DtsbLS/Cq4waC/wfn6LdaIiiNNBP2Fol4FNuu/uY/1RkdDXkFHXD1XdstQ02314kt79CDRXwQmKreIP5oda6sOBwEZU9JczgNIixPyZVaGcGQ/MRBx3j+FDtbhOEPxRybNIngT+IE8O2JnWpbD1CcmCk/3GKQ2JbEShC5sTstKgJqxnODvRzgEKHJ4sIA+s+TeGQJ3okjChjdSFWvwKtw7M5zxir5r+j0bIjVANq35zsNaQO0Bd6DnnYfuRFCePsQwXM00eLnfUW/MyV/k7r8UV0Q35opJMBgTtZIKSReJkiOP"
`endif