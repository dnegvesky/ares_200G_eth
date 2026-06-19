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
module eth_f_data_mux_2to1_tx100a  #(
    parameter WIDTH                 = 8,
	parameter EHIP_RATE             = "100G",
	parameter I_DATA_SIZE 			= (EHIP_RATE == "100G") ? 2 : 4,
	parameter O_DATA_SIZE 			= (EHIP_RATE == "100G") ? 1 : 2
) (
    input   logic                       i_clk,
    input   logic                       i_sel,
    input   wire    [0:I_DATA_SIZE-1][WIDTH-1:0]    i_data,
    output  logic   [0:O_DATA_SIZE-1][WIDTH-1:0]    o_data
);
	
    always_ff @(posedge i_clk) begin
        case (i_sel)
            1'd0 : o_data  <= i_data[0: (I_DATA_SIZE/2)-1];
            1'd1 : o_data  <= i_data[(I_DATA_SIZE/2):(I_DATA_SIZE-1)];
        endcase
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fml7qxf2Jl2TvVan2oYcgYs13KgPLjR3kDF5cPLlmQW5JvP/0qa2y/UmcfTU4kYp8SkcivWS05gFCFCxj/dMhvUu1+R/La2jPb+pbKhJWan4K8cgBXSolNWvjIE3cc8Otn/pkVustl4nNK6iuHdiOQ2oqrSZryT7mfPdhze2Idg52GAkqvqwyp3eTbIOBWanNrnpbv0bwB8uTm2dHsizbAfmbxzbLO2w0/AHUJo/5wooaE/sdSekRFXlqPq1zaEDehBZNkz48E7Is0md7u2ScTwg4gcE08dEyS0uURNGHJUKxs0LiUqplRdTduZ4MiOKYLEka8cO5q3Rmy+Ks18dZy+aayOnNQ85OP+F/xGLB/TRThQAs/aylMBuaFbTxQrtrAzJ5DeJ0zp86eAn6WbJsV7cM6/mdq5P6wNegkliND65tpb+Ne3uHXdQvkvzP79qnq2hm9k/cMixmVQnlXo7C2x1M60pUe9Jkx95+ALp6C1pXfz3SuZzjnY5esaxer3BPOKA7QZKZ0xPxwqHG7Xbq7KddvzDxzopldPVd/GBtVBTblOjhoD7ZPn2Lwm99wKD6qLzPnGQ8RPXsdnfDDpI9CZS28SPLrldnlIEjJZf5n59vNpJa9dqhPbz3mCQDa+ZwhXfJvSBJOOdyP+SHmmJPMRKTdm7tjKWUWakOD1qCywRwl8ByraPPHwR+VhlBTIMyuyTTHFr29mQy3z1kHPkMGoUtu9jKGbemj2cE/1pYDxCHZLKd3CkNhed1QV3tDh+P5yp1f6qrRuEWG8IEQatp9N"
`endif