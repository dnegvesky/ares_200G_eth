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

module eth_f_pkt_gen_pingpong_bf #(
        parameter WIDTH = 32   
    )(
        input  logic        clk,
        input  logic        rst,

        input  logic                 wr,
        input  logic [WIDTH-1:0]     wdata,
        input  logic                 rd,
        output logic [WIDTH-1:0]     rdata,
		  output logic [2:0]           usedw,
        output logic                 full,
        output logic                 empty
);

logic [2:0] bf_cnt;
always @ (posedge clk) begin
    if (rst) begin
            bf_cnt <= 3'b0;
            full   <= 1'b0;
            empty  <= 1'b1;
    end else if (wr & !rd) begin
            bf_cnt <= bf_cnt + 1'b1;
            full   <= (bf_cnt >= 3);
            empty  <= 1'b0;
    end else if (!wr & rd) begin
            bf_cnt <= bf_cnt - 1'b1;
            full   <= 1'b0;
            empty  <= (bf_cnt < 1);
    end
end
assign usedw = bf_cnt;

//assign full  = (bf_cnt==2'h2);
//assign empty = (bf_cnt==2'h0);

logic [1:0] bf_wptr, bf_rptr;
always @ (posedge clk) begin
    if (rst) begin
            bf_wptr <= 2'b0;
    end else if (wr) begin
           // bf_wptr <= !bf_wptr;
           bf_wptr <= bf_wptr + 1'b1;
    end
end
always @ (posedge clk) begin
    if (rst) begin
            bf_rptr <= 2'b0;
    end else if (rd) begin
          //  bf_rptr <= !bf_rptr;
           bf_rptr <= bf_rptr + 1'b1;
    end
end

logic [WIDTH-1:0]    bf0, bf1, bf2, bf3;
always @ (posedge clk) begin
    if (rst) begin
        bf0 <= 0;
        bf1 <= 0;
        bf2 <= 0;
        bf3 <= 0;
    end else if (wr) begin
        if (bf_wptr==0) bf0 <= wdata;
        if (bf_wptr==1) bf1 <= wdata;
        if (bf_wptr==2) bf2 <= wdata;
        if (bf_wptr==3) bf3 <= wdata;
    end
end

always @ (posedge clk) begin
if (rd) rdata <= (bf_rptr==3) ? bf3 : ((bf_rptr==2) ? bf2 : ((bf_rptr==1) ? bf1 : bf0));
end

//assign rdata = (bf_rptr==3) ? bf3 : ((bf_rptr==2) ? bf2 : ((bf_rptr==1) ? bf1 : bf0));
//always @ (posedge clk) begin
//    if (rd)    rdata <= (bf_rptr==0) ? bf0 : bf1;
//end

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAo9pV38fKmNkKz5d/RlfrQF6Bh4TJjvP3BTbecg4hA4AiIiOnD0oXDb9QKSOJcfhG/ogPFmax/z2k3gJVK4OH6Qv3ydoZMZHluuqSaB5pB1o2tdI8bPzhaFn+MfsEW637/DfXBPO5IGpCbtCeN35a8I1GEut/yv8ygbd4pUiTnbxQGgkDUkw6VtsBZChjxgDldvciiYR4RADjCWeMTjBkJKWA+5eRaQOn3GPOUFmrZbYMc4mmp8Wc/nMhf9Cidt66oJtTp+EWH/CcYzYO47bdyHe4ySDRSSN1RZwreliulVZ7i5ByOlcy8zVrn2zD7R8P0xBUdIOoDmTUZ00W/RDqGPt+gQJwm78/NR/VMQsYI18yf4bAmSjs1/9vwBbtX5LEMhmPB3+Sayg5o8lIbBGZ0vHbcC8bmw3KVyzT3deMZ/hSUHPNBp3itlBIWfz58NN0CTiOm6rhKW92dMQKI+TlRmNpQFTw0g0BykwEffbcljM9O4pusy1bAsYRvEAzlEz4Cscf65GRKhJtqPUsP9lrW6eksXzS47ff+WFjCx39sLkCltulsHUnG0Je3mzgoEkSJz3fSHJd+v0mWC1v6Oz2s9ER21zNaAVrD2Kwh1qctd/EAs3d0PuQyeNZ57b55qtius06Pku7n1kzWZdYzxmBCugpFJfDYH0Xd4K7nXEhn+l37UVhcBK51T4FO2VTVtBab9iHcHluoPhBPsN800VyG8GyavHMil7QJVO8X7Y4OtoiDV+XmIPrY2esOYkpVEeNlqfSCs4j6LD2oC7eeJkIfj"
`endif