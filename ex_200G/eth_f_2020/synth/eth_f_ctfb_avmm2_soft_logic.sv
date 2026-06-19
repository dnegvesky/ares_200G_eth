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


//-------------------------------------------------------------------------------------------------
// Name:        ctfb_avmm2_soft_logic.sv
// Author:      Ensheng Huang
// Description: This is a multi-channel wrapper file that connects agx_f avmm building blocks
//              or hip, to ct3_avmm_soft_logic_core.
//-------------------------------------------------------------------------------------------------
 
module eth_f_ctfb_avmm2_soft_logic
#(
  parameter avmm_interfaces                  = 1,                        //Number of AVMM interfaces required - one for each bonded_lane, PLL, and Master CGB
  parameter rcfg_enable                      = 0                        //Enable/disable reconfig interface in the XCVR PMA or PCIe IPs
) (
  // AVMM slave interface signals (user)
  input  wire  [avmm_interfaces-1     :0] avmm_clk,
  input  wire  [avmm_interfaces-1     :0] avmm_reset,
  input  wire  [avmm_interfaces*8-1   :0] avmm_writedata, 
  input  wire  [avmm_interfaces*21-1  :0] avmm_address, // Same address width as shown in avmm2 atom
  input  wire  [avmm_interfaces-1     :0] avmm_write,
  input  wire  [avmm_interfaces-1     :0] avmm_read,
  output reg   [avmm_interfaces*8-1   :0] avmm_readdata, 
  output wire  [avmm_interfaces-1     :0] avmm_waitrequest,
  //AVMM interface busy with calibration
  output wire  [avmm_interfaces-1     :0] avmm_busy,
     
  // Expose clkchnl to wire up with pld_adapt avmmclk for Place and Route in Fitter
  output  wire  [avmm_interfaces-1    :0] avmm_clkchnl,
 
  // ports to/from hip ports of building block
  output wire  [avmm_interfaces-1     :0]  hip_avmm_read_real,
  input  wire  [avmm_interfaces*8-1   :0]  hip_avmm_readdata_real,
  input  wire  [avmm_interfaces-1     :0]  hip_avmm_readdatavalid_real,
  output wire  [avmm_interfaces*21-1  :0]  hip_avmm_reg_addr_real,
  input  wire  [avmm_interfaces*5-1   :0]  hip_avmm_reserved_out_real,
  output wire  [avmm_interfaces-1     :0]  hip_avmm_write_real,
  output wire  [avmm_interfaces*8-1   :0]  hip_avmm_writedata_real,
  input  wire  [avmm_interfaces-1     :0]  hip_avmm_writedone_real,
  input  wire  [avmm_interfaces-1     :0]  pld_avmm2_busy_real,
  output wire  [avmm_interfaces-1     :0]  pld_avmm2_clk_rowclk_real,
  input  wire  [avmm_interfaces-1     :0]  pld_avmm2_cmdfifo_wr_full_real,
  input  wire  [avmm_interfaces-1     :0]  pld_avmm2_cmdfifo_wr_pfull_real,
  output wire  [avmm_interfaces-1     :0]  pld_avmm2_request_real,
  input  wire  [avmm_interfaces-1     :0]  pld_pll_cal_done_real,
  // below are unused ports in hip mode
  output wire  [avmm_interfaces-1     :0]  pld_avmm2_write_real,
  output wire  [avmm_interfaces-1     :0]  pld_avmm2_read_real,
  output wire  [avmm_interfaces*9-1   :0]  pld_avmm2_reg_addr_real,
  input  wire  [avmm_interfaces*8-1   :0]  pld_avmm2_readdata_real,
  output wire  [avmm_interfaces*8-1   :0]  pld_avmm2_writedata_real,
  input  wire  [avmm_interfaces-1     :0]  pld_avmm2_readdatavalid_real,
  output wire  [avmm_interfaces*6-1  :0]  pld_avmm2_reserved_in_real,
  input  wire  [avmm_interfaces-1   :0]  pld_avmm2_reserved_out_real
 
 );
 
//****************************************************
//                   SIGNALS
//****************************************************
wire  [avmm_interfaces-1  :0]   avmm_readdatavalid;
wire  [avmm_interfaces-1  :0]   avmm_request;
wire  [avmm_interfaces*8-1:0]   avmm_readdata_int;
wire  [avmm_interfaces-1  :0]   avmm_cmdfifo_pfull;
wire  [avmm_interfaces*3-1  :0] avmm_reservedout;
wire  [avmm_interfaces-1  :0]   avmm_writedone;
wire  [avmm_interfaces-1  :0]   soft_avmm_read;
wire  [avmm_interfaces-1  :0]   soft_avmm_write;
 
 
assign  hip_avmm_reg_addr_real    =   avmm_address;
assign  hip_avmm_writedata_real   =   avmm_writedata;
assign  pld_avmm2_clk_rowclk_real =   avmm_clk;
assign  avmm_clkchnl              =   avmm_clk;

assign avmm_busy = '0; //no driver, assign 0
 
// Connect the AVMM2 building block to soft logic per interface
generate
genvar ig;
for( ig=0; ig<avmm_interfaces; ig=ig+1 ) begin : avmm_sip_insts
 
   assign  avmm_reservedout             [ig*3  +: 3]   =   3'h0;
   
   // Use the common soft logic module, parameterized for AVMM2
   eth_f_ctfb_avmm_maib_if
   #(
   .avmm_interface_type        ("avmm2"                         ),           
   .rcfg_enable                (rcfg_enable                     )
   ) agx_xcvr_avmm_soft_logic_inst (
   //Inputs
   .avmm_clk                   (avmm_clk            [ig]        ),
   .avmm_reset                 (avmm_reset          [ig]        ),
   .avmm_writedata             (avmm_writedata      [ig*8+:8]   ), 
   .avmm_address               (avmm_address        [ig*21+:21] ),
   .avmm_write                 (avmm_write          [ig]        ),
   .avmm_read                  (avmm_read           [ig]        ),
   .avmm_readdata_int          (hip_avmm_readdata_real   [ig*8+:8]   ),
   .avmm_readdatavalid         (hip_avmm_readdatavalid_real  [ig]     ),
   .avmm_cmdfifo_pfull         (pld_avmm2_cmdfifo_wr_pfull_real  [ig] ),
   .avmm_busy                  (pld_avmm2_busy_real       [ig]        ),
   .avmm_reservedout           (avmm_reservedout    [ig*3+:3]   ),
   .avmm_writedone             (hip_avmm_writedone_real [ig]    ),
   //Outputs
   .avmm_readdata              (avmm_readdata       [ig*8+:8]   ), 
   .avmm_waitrequest           (avmm_waitrequest    [ig]        ),
   .avmm_request               (pld_avmm2_request_real [ig]     ),
   .soft_avmm_write            (hip_avmm_write_real    [ig]     ),
   .soft_avmm_read             (hip_avmm_read_real     [ig]     )  //Specific to AVMM2
 );
 
   assign  pld_avmm2_write_real         [ig]      = 1'b0;
   assign  pld_avmm2_read_real          [ig]      = 1'b0;
   assign  pld_avmm2_reg_addr_real      [ig*9+:9] = 9'h0;
   assign  pld_avmm2_writedata_real     [ig*8+:8]      = 8'b0;
   assign  pld_avmm2_reserved_in_real [ig*6+:6] = 6'h0;
 
 
end //  for each interface
endgenerate
 
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqy/45LyrXgMYtNiWZJmLCGFiST79NMiSSHS+hb6l3ORPY5oBGp0waQWLG38uC3nnxKaaJS3itx+GkviKHXCzUtkyZxq13PmLUFvscvkHbt4GPrU3WhSBsJM+rMcCYVmtxtzgAZg8jJXscIdGkflYu5pgxyqBQqTwlr27pckhE8VPOqNM10HtHwa2NV5sUrWyIYR9F/MBl/1ejssWikB63w6VHiVaUDWQbYH7tnItrhwrP3NwnAZ7pIUPz7d2Pp2chKGfOaKEUYBRqhRCy+wQR/Mt8cGQTXpn0GIpfUR1LZ6rc3dd1oTYdLwiIyRunbVF3cTXEjGM+HjsQHGyo5P7tdYqf3SLUyd7KobVusHTGkUE6LDBQeZvGAAgBfiv0/UI60kvg4YfW1JwxQpGRv4celgEz5PovlR35xYYSRO7A6SC87Cdjf8B/ftBiccwL5EGruZRfZqSaUPgN0tG8xd2GUaTT9YSCrxTLaT9cbGiISwH90zd1ZWJjNI1dd7tbYtXhHBj74bVc39J4vPiGYzYkx0bSEDENWHePH5/oeh3ia3jkNih2j0GQyL6yBxUT8MES5U+48C+wMUzvdR94rSX9YeVn40aCsamQxirD/n41UANk2Q2DZ3FHanBhq+jIcNDz3ZzwYgEq5JKXrTTeQCR8DQOzH3gDq+2ISJl+sYVKaPOaSpMdze517lBNqnCWLTHe96C+JLOnDcC3E3JX+Xrx805RPLza6cfnwa0Wbevmitr/5wWwl9Xf+SEaNlL5WOz/bzRGYEu54MLr4R8pBp+1uq"
`endif