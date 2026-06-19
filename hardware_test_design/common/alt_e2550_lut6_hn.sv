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

// HN edited:  Modified for internal use
module alt_e2550_lut6_hn #(
    parameter MASK = 64'h80000000_00000000) (
    input [5:0] din,
    output dout
);

generate
    assign dout = MASK [din];
    
    /*
    if (SIM_EMULATE) begin
        assign dout = MASK [din];
    end else begin
        //Note: the S5 cell is 99the same, and compatible
        //stratixv_lcell_comb a10c (
        twentynm_lcell_comb a10c (
            .dataa (din[0]),
            .datab (din[1]),
            .datac (din[2]),
            .datad (din[3]),
            .datae (din[4]),
            .dataf (din[5]),
            .datag(1'b1),
            .cin(1'b1),.sharein(1'b0),
            .sumout(),.cout(),.shareout(),
            .combout(dout)
        );
        defparam a10c .lut_mask = MASK;
        defparam a10c .shared_arith = "off";
        defparam a10c .extended_lut = "off";
    end
     */
endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "Rd3lMDneNU+8+CQ6kN/y6rycN+tgr3pOJEqDgNBXtPfXWIKsVLVQ81KI1a7f0/p98HAIp/r8eNEqQuaHdBpq1sjLxbevX4pjwvtB6v5HtHlzPZTUyvpClOTTZecEyi9knS94/5slY0NGtaMA1IL9M5llFbgsWucsAqGazJesa/9uW5M0ZPYSB+4JysTBiPPpkbXFBCRixs/B8ArFpP8p4UgDErhxUkqCZ64P7ldLWaheIzuPuyB4OQKlUNcKxaPQwimrHMpB6fXhCfrB/ls2ZJjq/YSqU+N3IFEtrTNWJZRynlF03XRkYquffgyYDMH3N1SZLCJrMJuNBSbHju6umhK2uzJ7+Sw5L3WV4Ypn6OiX0i3ftEulhxkcQg1+leQtk3oxAHoagUeltRfEJlQIw36ZEaTyWCyZQxhptPrPQG1w0E/R5+U9QRXIZtBcMlxU2iZ/FcARxYR89kMRGoE4pFEvYtGVrfRmhZBj9P7Ct0l91sIl5+bG7/xMjG9Fkoeq+5dUT2xU9R5Ux43oeoO3BRDntpSRG5BMUqKJiLC2ry9ABIWOtgdLXXcwKLeH8j5Aah9GpUPfq6VGVpJOi4VtxUEjvGwLyfeK0LYT3hlBinRf5Rv0ziIIp/vSorg+VFeqxmIzeAlcVzkL2Fey/5nw1GVHMPkU1JRLptxSNQgM1bAFV8Q5tzCFUDn6u0vF41ALocqKBZI3KDwC2KaTsfg+vVxbjEyzIju3fAa3RuofQ3fH4qLAae6s4uhZYI/FoEUtgorLSjjloQaDLRfvUz286GdsBx83d0TOb4pXVb+msJ4kLnHEVavemCBRS//dtjfzw2US7Ogn9/d2LKJyzMzSGuCh6EHfqPOgrwcmeEcoee0yXGrdZNX+bcRGNvTz58OTdxVhTjLgk6W/7DtdWVp1JIJpBFW6B0YYr6XLrkskpdm/95Lfk0eUiqmBG+Vrax1T6looebHSnYzDDEUN2MaGcDgL1BDo4dQ6PnqpUFWUR15kziQUOVn4ljuVBD6WR1YP"
`endif