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


module eth_f_50g_rx_pp_block_shifter #(
    parameter PW = 7
    ) (
    input   logic               i_clk,
    input   logic               i_reset,
    input   logic               i_valid,
    input   logic   [0:1]       i_inframe,
    input   logic   [PW-1:0]    i_ptr,
    output  logic   [PW-1:0]    o_ptr,
    output  logic               o_valid
);

    logic   phase;  // Phase of next block [0,1]
    logic   if_last;

    logic   [1:0]   sop;

    assign sop = i_inframe & ~{if_last, i_inframe[0]};

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            phase   <= 1'd0;
        end else begin
            if (i_valid) begin
                case (sop) inside
                    2'b00 : phase <= phase;
                    2'b01 : phase <= 1'd1;
                    2'b1? : phase <= 1'd0;
                endcase
            end else begin
                phase <= phase;
            end
        end
    end

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            if_last <= 1'b0;
        end else begin
            if_last <= i_valid ? i_inframe[1] : if_last;
        end
    end

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            o_valid <= 1'b0;
        end else begin
            o_valid <= i_valid;
        end
    end

    always_ff @(posedge i_clk) begin
        if (phase) begin
            case (sop[1]) inside
                1'b0 : o_ptr <= i_ptr - 1'b1;
                1'b1 : o_ptr <= i_ptr;
            endcase
        end else begin
            o_ptr <= i_ptr;
        end
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fk4JIEz7aX+ucbBh/4Iw4Dc2RrugDsLYjcFrLG7fqQjU4KW+2jOVrE2yRafQoVr+ZHcKnoY9BmkiIEWda5ZV6QBDJ249XPD7KGa96/KsmekH2bzAuZeGXuHeaZ0gpBbTq1w918SBcNWYUcY9Z8Xf1zMoRCTBdhPXugY5KskBeZUGfigQpqdwaFbT91vwJvCUl5wzktlfsz5KgPdy2uEAn3KezhB4qXarIHAbxkHR279enh2cmsd7tv7FeMLe5rj+jWAEM2JMtsdsBRN9vTXLfW9Vm4Fy4J10SUTIzfLGW302OhD+NBXa8d4obgFbv8qotO91LwuhGuYpEFbLviAuInsHSCjTkkrt2ZewaDxa2b4A3/dQ2Z9+5I3C40RE/3aSipqdsZmoBRxj+VIRB1HtqpRultEfz740m6oqIfDc7Bw7zc7WpoH80/Otm+B6+72hrleeHnL8d+TnwQ1u3MeotRk25Eq396Rmlq4U77zjtj1QVwsLwDNBVDBQOInJQhVGm6uZAHaHUrXr2whmWwqQlVvp1kGcMm5BS/evHb+mq0dlRaljhbY2Kw5yKb1uJJBgIXg22YAlKlgZyB603b2ls6GT+0If1YQvc1wj2YG8nUwFP9XVMJLElDz/VC0/ck9cgYOSyEHbv1aT+9CDvMFoD87trE7bSSlINgynQIzzFyOb+ETE7YztFroRc641u0IsjeeAhojxptT3KSEjnm4aXPmEE14in9+GIp8QdnXbsfEYZJYdKyKnVxj44vmOskQ0ciB8ChAkkaeM1LP0GD2u126"
`endif