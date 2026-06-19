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

module eth_f_lut6 #(
    parameter MASK = 64'h80000000_00000000,
    parameter SIM_EMULATE = 1'b0
) (
    input [5:0] din,
    output dout
);

generate
    if (SIM_EMULATE) begin : g_sim_emulate
        assign dout = MASK [din];
    end else begin : g_sim_10nm
        //Note: the S5 cell is 99% the same, and compatible
        //stratixv_lcell_comb a10c (
 
        tennm_lcell_comb a10c (
            .dataa (din[0]),
            .datab (din[1]),
            .datac (din[2]),
            .datad (din[3]),
            .datae (din[4]),
            .dataf (din[5]),
            .datag(1'b1),
            .cin(1'b1),
            // synthesis translate_off
            // this is for stratix 10 (fourteen) but not the others
            .datah(1'b1),
            // this does not exist in S10, but is partially there in the models right this second
            .sharein(1'b0),
            // synthesis translate_on
            
            .sumout(),.cout(),.shareout(),
            .combout(dout)
        );
        defparam a10c .lut_mask = MASK;
        defparam a10c .shared_arith = "off";
        defparam a10c .extended_lut = "off";
    end
endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqyS/oGWIL/XzrfM5vJUx+dFCA+o1IUa85amvaYJlbpAiAsF+NQAo0bZmcGsBwnszpem10lGMcHZ8JL2LxEWiIg1lMRs3udz3jtCTowArGA+YdTM5ntGm1+gPouqv16SETUPrTXd2BocVAcegpvuVy05HfsJppP5xvXXLPfNpHnVgJhN69MzudilauGESR8uyVWepfEkI17dese3ptjK2dqiCPqK0qGuPzQwvvm+r/iH722H0MiUsSXhBMte2FTpVpDuo+R15ElL7jBuoRWoH6mkz5D+3TcszfxlLVTZlKWo3k4NotpfbFt81H3W5i21ue9zjoeSnwshWde8KQb9G+lvp7xXjLhMk0NdzDwG8w0y0+NFqIqVTEfvyxSLK6pYLeZ6tv84K6bD22X0nQFLriHQAp1JeviEQTo6y08u0qi4lq1zCqPpHmYqlkJJjeTlm0AzSEY2mX6nArkU2ZIOUMSH/cf2Lmi/4mUZYdyBCnFPlMLGo5Rt/Gdph7PCXh1Fv0Say55rLws9tTFOMPVj5HcfgGpSzPirL8tPuXtafKGeywHJ1RDy7S/tp4yHHNHIcTfMFTXfn1y2mlOqsWTDblAq1WKvmTiGBnDEk5GqtYZljSGGjflPSz7pf27oh61h9R1+lr3ApoW0uGuVR/nJZUhLSIDgpu7jWr7JB0Bxv80brh+JZVM/sUiQUqp71kEtz08e+GUIdh2fZUUHbFPZYgfstoFb9t8vX5fpnHYDZJS+t6svsULiWhL8MPF4QDt0zaYWTM5Y90xVZwjB0Cu6sxIN"
`endif