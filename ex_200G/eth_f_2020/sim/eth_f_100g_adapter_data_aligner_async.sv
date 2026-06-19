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

module eth_f_100g_adapter_data_aligner_async #(
    parameter WIDTH = 32
) (
    input   logic                       clk,
    input   wire    [0:7][WIDTH-1:0]    din,
    input   logic   [2:0]               index,
    output  logic   [0:7][WIDTH-1:0]    dout
);

    logic   [0:7][WIDTH-1:0]            temp;
    (* dont_merge *) reg [0:7][1:0]     index_2;

    always_ff @(posedge clk) begin
        index_2 <= {8{index[2:1]}};
        case (index[0])
            1'd0 : temp <= din;
            1'd1 : temp <= {din[1:7], din[0]};
        endcase
    end

    // always_ff @(posedge clk) begin
    //     case (index_2)
    //         2'd0 : dout <= temp;
    //         2'd1 : dout <= {temp[2:7], temp[0:1]};
    //         2'd2 : dout <= {temp[4:7], temp[0:3]};
    //         2'd3 : dout <= {temp[6:7], temp[0:5]};
    //     endcase
    // end

    always_ff @(posedge clk) begin
        case (index_2[0])
            2'd0 : dout[0] <= temp[0];
            2'd1 : dout[0] <= temp[2];
            2'd2 : dout[0] <= temp[4];
            2'd3 : dout[0] <= temp[6];
        endcase

        case (index_2[1])
            2'd0 : dout[1] <= temp[1];
            2'd1 : dout[1] <= temp[3];
            2'd2 : dout[1] <= temp[5];
            2'd3 : dout[1] <= temp[7];
        endcase

        case (index_2[2])
            2'd0 : dout[2] <= temp[2];
            2'd1 : dout[2] <= temp[4];
            2'd2 : dout[2] <= temp[6];
            2'd3 : dout[2] <= temp[0];
        endcase

        case (index_2[3])
            2'd0 : dout[3] <= temp[3];
            2'd1 : dout[3] <= temp[5];
            2'd2 : dout[3] <= temp[7];
            2'd3 : dout[3] <= temp[1];
        endcase

        case (index_2[4])
            2'd0 : dout[4] <= temp[4];
            2'd1 : dout[4] <= temp[6];
            2'd2 : dout[4] <= temp[0];
            2'd3 : dout[4] <= temp[2];
        endcase

        case (index_2[5])
            2'd0 : dout[5] <= temp[5];
            2'd1 : dout[5] <= temp[7];
            2'd2 : dout[5] <= temp[1];
            2'd3 : dout[5] <= temp[3];
        endcase

        case (index_2[6])
            2'd0 : dout[6] <= temp[6];
            2'd1 : dout[6] <= temp[0];
            2'd2 : dout[6] <= temp[2];
            2'd3 : dout[6] <= temp[4];
        endcase

        case (index_2[7])
            2'd0 : dout[7] <= temp[7];
            2'd1 : dout[7] <= temp[1];
            2'd2 : dout[7] <= temp[3];
            2'd3 : dout[7] <= temp[5];
        endcase
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fmiS9tg/WOfbN+U5QTZQ2buVV3T6BB+1vLseupRWyQkyUK2WaZGv0fRMEsAKTSQuqEuUYxcfTX6JhbCqIdhvszHP+Y3PX/gnO6mFIC8Z5djVua1vUbix+4PCeqVG4wS77SW/XiZRAJEsxKwxOkL9wvs6rXrSp2jIjNLlnkMUtq1zT/1XR5nzgucAHUi7EnuNf20w4jZuC8C4PY/7xL0tmMGH9QbxxsuWh0nQZxCuZy+d6V9dvwwHej4u7LW7E5/pztAeTXRUAjblO7wYj1BSon/2iOfQvI7NQ4EmigLUkjDJXW0t/xLxbE9VD2ekJE1Aew1KoaX2OABdSdjdxY4bAdgiekwUfnZNFRXuCsdAspoLA/110lffp9tNiMdGknYjC067Yvqn7W8kZqKoLCfLMJgpmi7ErQeCwjXClh+yqU2STaOYNP8/aD9AzsYGpn0r+eD9rhXjmHUUDxnuim4uNn6JDWUqlX2hW5yUDhHCPiEzXH9ryW77PExV7xvRHTx3HrDS8EotHJMyEhDqQH9X6zU+Dyi0rioxOkUBAKvx4PCQiZaqTtHA1LGm5XgMAcWqYXIitIQ1ze36lsJwOsrgDUGna/20VOZaq5qWK7fhkI+QwWfopnzCJDdKLaIYPinAwk6rSMkhcd3HUXjJ/jFe1yoRJn/aBAXTcLh/4fI32VdtcjID65VLPGiLPatuWJ7Nc/2mHKRd0uTeStW4Vu14VJMaaPQdLZFHIo4PIxaFjKbfW/JvhVPKicv3ggtHUvJq9MC+ypAT+81EDvD0f15hjjF"
`endif