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


// S10 32 deep mlab dc fifo
// Fifo synchronizes aclr
// No underflow or overflow protection
// synthesis translate_off
`timescale 1ns / 1ps
// synthesis translate_on

module eth_f_dcfifo_mlab #(
    parameter WIDTH         = 32,
    parameter SYNC_ACLR_W   = "ON",
    parameter SYNC_ACLR_R   = "ON"
) (
    input   logic               aclr,

    input   logic               wclk,
    input   logic               write,
    input   logic   [WIDTH-1:0] wdata,
    output  logic               full,

    input   logic               rclk,
    input   logic               read,
    output  logic   [WIDTH-1:0] rdata,
    output  logic               empty
);

    dcfifo #(
        .enable_ecc             ("FALSE"),
        .intended_device_family ("Stratix 10"),
        .lpm_hint               ("RAM_BLOCK_TYPE=MLAB,MAXIMUM_DEPTH=32,DISABLE_DCFIFO_EMBEDDED_TIMING_CONSTRAINT=TRUE"),
        .lpm_numwords           (32),
        .lpm_showahead          ("OFF"),
        .lpm_type               ("dcfifo"),
        .lpm_width              (WIDTH),
        .lpm_widthu             (5),
        .overflow_checking      ("OFF"),
        .rdsync_delaypipe       (4),
        .read_aclr_synch        (SYNC_ACLR_R),
        .underflow_checking     ("OFF"),
        .use_eab                ("ON"),
        .write_aclr_synch       (SYNC_ACLR_W),
        .wrsync_delaypipe       (4)
    ) dcfifo_component (
        .aclr       (aclr),
        .data       (wdata),
        .rdclk      (rclk),
        .rdreq      (read),
        .wrclk      (wclk),
        .wrreq      (write),
        .q          (rdata),
        .rdempty    (empty),
        .wrfull     (full),
        .eccstatus  (/* unused */),
        .rdfull     (/* unused */),
        .rdusedw    (/* unused */),
        .wrempty    (/* unused */),
        .wrusedw    (/* unused */)
    );

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fkAwNCwcafAniF6EXDO4k53WOy86Tj3aEEtZhDOUlDF4DBUyNrmGVCeH3l45/vTAeRJXdeYXpx+Emwxb7YPQpB/uLfFiaCcrRjfW0M1bl8TxM2krPBRi4NRMsL1Mq9tEF1onfJ6PRUk4tfAL9/4S0l/tNZ0KO7XvckskxTaN3IFfMPJTFFfa3pFTvlAksf1bqRdUzpHb7ZC4Kzyd4W17KDbF6+YIlIjYSrkfWjuip01uT8mjymt0G4Lq/YNh3WggmkgRqWsU1iDylVTEeC7GNZL52x5FlFkt36lRH76lHOdboRQpgisCc5EEhanfirILFg4ffY1fMnS9muWLYST4OLME6Ge49Qfn+xvbrIm8TlTgHq5c8DKQDZfQMIBRT7VLRgAlYiyV+YGRx/e34OhjukXQva9WyLe2lgnMC45Meaoe9CJwlvkXOirxpOKuiFiy+6KIaHeQ2R2Cv2tIm4v8oJ6WsduJmFF5eHtr8jR5nC+R6zeQ6UF9lJ7bc7xfHfJAs1YzaBuVbNz5wk02Pnlt3/pI8m63Nv0YwF2bZI9XiFb4uXWauslfpkEjQmTqeq86MOpq5JO1wp3km4cUBnXT4TiK5MD5LVGKJhanOUuehbabFtFtQwt75nAQ84SO8yp7LA8gEfmPJmkvVDuuEkG8CUURsx7dBaKiyCEo//fA1qF2CunIbch+pdoKpldbcsBkpOs8haZIF4FmoYYAgWchfGJBcQ7cJKEgeE9/sy6ZSma5l+JRY5Au27k9WnNMqFnTOUthODaWdkW4Eg7XF+FwUuh"
`endif