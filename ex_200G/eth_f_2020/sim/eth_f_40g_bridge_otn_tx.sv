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

module eth_f_40g_bridge_otn_tx #(
 parameter SIM_EMULATE    = 0,
 parameter WIDTH         = 66
)
(
    input   logic                                      i_clk,
    input   logic                                       i_reset,
    output  logic                                 o_tx_ready,
    input   logic                                   i_tx_valid,
    input   wire    [0:1][WIDTH -1:0]               i_tx_data,
    input   logic                                 i_tx_am,

    
    output  logic   [0:3][WIDTH -1:0]             o_tx_data,
    output  logic                                   o_tx_am,
    output  logic                                   o_tx_valid,
    input   logic                                  i_ready
    
 );
 
  localparam  BWIDTH = 1+WIDTH; // data
  
  logic                                 empty_w;
  logic                                 full_w;
  logic [1:0]                           mem_sel;
  logic [1:0]                           empty;
  logic [1:0]                           full;
  logic [0:1] [BWIDTH-1:0]              fifo_0_wr_data;
  logic [0:1] [BWIDTH-1:0]              fifo_1_wr_data;
  logic [0:3] [BWIDTH-1:0]              fifo_rd_data;
  logic [0:3] [BWIDTH-1:0]              fifo_dout_reg;
  logic [7:0]                           cnt;
  logic                                 fifo_dummy_wr, fifo_dummy_wr_delay;
  reg   [30:0]  used;
  logic                                 tx_am_rising_edge;
  logic                                 tx_am_falling_edge;
  logic                                 tx_am_delayed;
  logic                                 tx_valid_delayed;
  logic [3:0]                           tx_am_pulse;
  
  
  always @ (posedge i_clk) begin
    if(i_reset) begin 
        tx_am_delayed    <= 1'b0;
        tx_valid_delayed <= 1'b0;
    end else begin 
    
        if(i_tx_valid) begin
            tx_am_delayed    <= i_tx_am;
        end
        tx_valid_delayed <= i_tx_valid;
    end
  end
  
  assign tx_am_rising_edge = i_tx_am & ~tx_am_delayed;
  assign tx_am_falling_edge = ~i_tx_am & tx_am_delayed;


// when am pulse ?
// assign tx_am_rising_edge = i_tx_valid & i_tx_am;

    
//write toggle logic
//Dummy write asserted when the incoming AM is detected on the ODD Cycle. This it to prevent the AM pulse corruption at output due to data misalignment
    always @(posedge i_clk)
    begin
      if (i_reset) begin
         mem_sel  <= 2'b01;
         fifo_dummy_wr <= 'd0;
         fifo_dummy_wr_delay <= 'd0;
      end 
      else begin 
        if(i_tx_valid) begin
            if(tx_am_rising_edge && mem_sel[1]) begin
                fifo_dummy_wr <= 'd1;    
            end else begin
                fifo_dummy_wr <= 'd0;            
            end 
            
            if(fifo_dummy_wr_delay) begin
                mem_sel  <= 2'b10;          // Ponting back to Buffer 2 when Dummy write is detected
            end else begin
                mem_sel[0] <= !mem_sel[0] ; // Buffer 1 selection
                mem_sel[1] <= !mem_sel[1];  // Buffer 2 selection. Very First write happens to Buffer 2.
            end             
        end
        fifo_dummy_wr_delay <= fifo_dummy_wr;
      end
    end

 
  always @ (posedge i_clk) begin
    if(i_tx_valid) begin
        if (mem_sel[1]) begin
            fifo_0_wr_data[0] <= {i_tx_am,i_tx_data[0]};   // Data registering for Buffer 1
            fifo_0_wr_data[1] <= {i_tx_am,i_tx_data[1]};
        end 
        
        if (mem_sel[0] || fifo_dummy_wr_delay) begin
            fifo_1_wr_data[0] <= {i_tx_am,i_tx_data[0]};   // Data registering for Buffer 2
            fifo_1_wr_data[1] <= {i_tx_am,i_tx_data[1]};
        end 
    end
  end

 
  eth_f_scfifo_mlab #(
        .SIM_EMULATE (SIM_EMULATE),
        .WIDTH       (2*BWIDTH)
    ) i_ehip_scfifo_mlab_1 (
        .clk     (i_clk),
        .sclr    (i_reset),
        .wdata   ({fifo_0_wr_data[0],fifo_0_wr_data[1]}),
        .wreq    ((tx_valid_delayed && mem_sel[0]==1) || fifo_dummy_wr_delay),
        .full    (full[0]),
        .rdata   ({fifo_rd_data[2],fifo_rd_data[3]}), //read out first set of blocks at mem_sel=0
        .rreq    (~empty[0] && ~empty[1] && i_ready),
        .empty   (empty[0])
    );
                
   eth_f_scfifo_mlab #(
        .SIM_EMULATE (SIM_EMULATE),
        .WIDTH       (2*BWIDTH)
    ) i_ehip_scfifo_mlab_2 (
        .clk     (i_clk),
        .sclr    (i_reset),
        .wdata   ({fifo_1_wr_data[0],fifo_1_wr_data[1]}),
        .wreq    (tx_valid_delayed && mem_sel[1]==1),
        .full    (full[1]),
        .rdata   ({fifo_rd_data[0],fifo_rd_data[1]}),
        .rreq    (~empty[0] && ~empty[1] && i_ready),
        .empty   (empty[1])
    );    
    
    always @(posedge i_clk)
    begin
        fifo_dout_reg[0] <=  fifo_rd_data[0];
        fifo_dout_reg[1] <=  fifo_rd_data[1];
        fifo_dout_reg[2] <=  fifo_rd_data[2];
        fifo_dout_reg[3] <=  fifo_rd_data[3];
    end
    
    assign {tx_am_pulse[0],o_tx_data[0]} = fifo_dout_reg[0];
    assign {tx_am_pulse[1],o_tx_data[1]} = fifo_dout_reg[1];
    assign {tx_am_pulse[2],o_tx_data[2]} = fifo_dout_reg[2];
    assign {tx_am_pulse[3],o_tx_data[3]} = fifo_dout_reg[3];

    assign o_tx_am = &tx_am_pulse;
        
    eth_f_delay_reg #(
        .CYCLES (1),
        .WIDTH  (1)
    ) valid_out_delay (
        .clk    (i_clk),
        .din    (~empty[0] && ~empty[1] && i_ready),
        .dout   (o_tx_valid)
    );
 
 
   //Ready generation logic
   //Input ready from Tile carries cadence for 156M (4 lanes)
   //Output ready to Adapter needs to carry cadence for 312M (2 lanes)
   //This logic creates 2x high cycles for every 1x input high cycle
   always @(posedge i_clk)
   begin
    if(i_reset)
        cnt <= 8'd0;
    else if(o_tx_ready & i_ready)
        cnt <= cnt + 8'd1;
    else if(o_tx_ready)
        cnt <= cnt - 8'd1;
    else if(i_ready)
        cnt <= cnt + 8'd2;
   end
   assign o_tx_ready = (cnt > 8'd0);
 
 
// logic to monitor 'used' variable  
   assign empty_w  = empty[0];
   assign full_w   = full[0];
   wire    write   = (i_tx_valid && mem_sel[1]==1) && !full_w;
   wire    read    = (~empty_w && ~empty[1] && i_ready) && !empty_w;
     always @(posedge i_clk) begin
        if (i_reset) begin
            used <= 31'd0;
        end else begin
            if (write) begin
                if (read) begin
                    used <= used;
                end else begin
                    used <= {used[29:0], 1'b1};
                end
            end else begin
                if (read) begin
                    used <= {1'b0, used[30:1]};
                end else begin
                    used <= used;
                end
            end
        end
    end
endmodule 




`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fn+6Xz88Ti5RIb/EJWWhv9eNGDKs8XnYZPoyIJQ00fPai27840YymzKsDyw4mr5cqli5jNmr1C0qMI//yapaQLangjIyLxYzugWusyHfR3QT4ClSXYMly4yjoB+Ft2abdTYwa6lnNAhUAcOTqiJARGKB+hA50c8+QXB6scM62n/AAjO6MSgLG8Ex6XFBnDTVDx/1UyWl6zZ/7gktlgIAfaTwnci7u3WrxVf1Shqpo3hZaYAMfFTEFBMzIrynL8ZHRjGv0Gdoi/obX3NK+DiU+12Y5IoCtNdXmbHArzDeP9HB6cKFK+N5VdDyKfyjIqRSy2crYT5hJDjI7ZzDSqlwf8eriDp0mj0d/Z0afEGWYYMSW8ABhTPKxOhA2LIfvKN91WveY2Lr+uN+5ca5L/v3DDSt5AzmcA6ucmEXzqWjJPbFEceHcDFpf+cgf8AwNePbVPpYjdrzKfRfKZWWZGjD5kBbO98Xpgo6RS40DlXWDbl8dn5e0bLKO1tnqfhuM5KruqXsY5bqKpDN0bNOZWzG4h3EFUF6jb7SBirSjuJ41fY+4j4WfUjgPBUNlaKT0gQg/c1ngR07GXJ3bUyqqID3z+ZYd67gaIaK9hfdBryHWYi1ucTgE14hGzAl/sfbXGsLZmxnQIBvWONZzkCyM5OlD3wPMtk6sgrrkkMbNWIOW/MiFZtOww+8Xqv4zf82MulB6Ct3+JwctmEcN/1j+o5J1Eaubwnm2Mtkru7DxCel7xQ+C+Behkvxp4cFj3uhTrEY0CmuTAtMN+gr9Lg91LbLdts"
`endif