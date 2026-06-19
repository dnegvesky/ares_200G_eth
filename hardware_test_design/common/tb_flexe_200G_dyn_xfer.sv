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


`timescale 1ps/1ps

module tb_top;
    import gdr_pkt_pkg::*;
      
    logic clk, clkf, rst, clk_avmm;
    
    always @(*) begin
	clkf <= #1000 !clkf;
    end
    
    always @(*) begin
	clk <= #2000 !clk;
    end
    
    always @(*) begin
	clk_avmm <= #4500 !clk_avmm;
    end
    
    
  localparam RX2TX_LB = 0;
   parameter FIX_PKT_LEN_NO_PKT_GEN  = 500,
             FIX_PKT_LEN_NO_PKT_XFER = 500,
             INC_PKT_LEN_NO_PKT_GEN  = 1000,
             INC_PKT_LEN_NO_PKT_XFER = 1000,
             RND_PKT_LEN_NO_PKT_GEN  = 1000,
             RND_PKT_LEN_NO_PKT_XFER = 1000;
   
   parameter                 PARAM_AUTO_XFER_PKT     = 1
                           , PARAM_RATE_OP           = 3   // MODE_200G
                           , PARAM_MODE_OP           = 1   // MODE_FLEXE
                           , PARAM_PKT_LEN_MODE      = 0 
                           , PARAM_DAT_PAT_MODE      = 1
                           , PARAM_TX_IPG_DLY        = 32 
                           , PARAM_CONT_XFER_PKT     = 0
		           , PARAM_DISABLE_AM_INS    = 1
                           , PARAM_RX2TX_LB          = 0
		           , PARAM_TMII_RDY_FIX_DLY  = 3
		           , PARAM_FIX_PKT_LEN       = 256
		           , PARAM_FIX_DAT_PAT       = 'ha6
		           , PARAM_NO_OF_INC_BYTES   = 1
		           , PARAM_NO_OF_PKT_GEN     = 10
		           , PARAM_NO_OF_XFER_PKT    = 10
		           , PARAM_AM_INS_PERIOD     = 40960
			   , PARAM_AM_INS_CYC        = 2
                           , PARAM_DYN_PKT_GEN       = 1     
                           , INIT_FILE_DATA = "init_file_data.hex"
                           , INIT_FILE_DATA_B = "init_file_data_b.hex" 
                           , INIT_FILE_CTL  = "init_file_ctrl.hex"
                           , INTF_DATA_WD = 1 << (PARAM_RATE_OP + 6)
			   , INTF_CTL_WD = 1 << (PARAM_RATE_OP + 3)
			   , INTF_SYNC_WD = 1 << (PARAM_RATE_OP + 1);
   
    logic rx2tx_lb_en;
    
    
    
    //----------------------------------------------------------------------------------------
    // csr interface
    logic [9:0] address, address_0, address_1;
    logic [31:0] writedata, writedata_0, writedata_1;
    logic 	 read, read_0, read_1;
    logic 	 write, write_0, write_1;
    
    logic [31:0] readdata, readdata_0, readdata_1;
    logic 	 readdatavalid, readdatavalid_0, readdatavalid_1;
    logic 	 waitrequest, waitrequest_0, waitrequest_1;
    
    //----------------------------------------------------------------------------------------
    // tmii
    logic 	 tx_mii_ready;
    
    //PCS_D_16_WRD_s tx_mii_d, tx_mii_d_0, tx_mii_d_1;
    //PCS_C_16_WRD_s tx_mii_c, tx_mii_c_0, tx_mii_c_1;
    //PCS_SYNC_16_WRD_s tx_mii_sync, tx_mii_sync_0, tx_mii_sync_1;
    logic [INTF_DATA_WD-1:0] tx_mii_d, tx_mii_d_0, tx_mii_d_1;
    logic [INTF_CTL_WD-1:0] tx_mii_c, tx_mii_c_0, tx_mii_c_1;
    logic [INTF_SYNC_WD-1:0] tx_mii_sync, tx_mii_sync_0, tx_mii_sync_1;
    logic 	 tx_mii_vld, tx_mii_vld_0, tx_mii_vld_1;
    logic 	 tx_mii_am, tx_mii_am_0, tx_mii_am_1;
    
    //----------------------------------------------------------------------------------------
    // rmii 
    //PCS_D_16_WRD_s rx_mii_d, rx_mii_d_0, rx_mii_d_1;
    //PCS_SYNC_16_WRD_s rx_mii_sync, rx_mii_sync_0, rx_mii_sync_1;
    //PCS_C_16_WRD_s rx_mii_c, rx_mii_c_0, rx_mii_c_1;
    logic [INTF_DATA_WD-1:0] rx_mii_d, rx_mii_d_0, rx_mii_d_1;
    logic [INTF_SYNC_WD-1:0] rx_mii_sync, rx_mii_sync_0, rx_mii_sync_1;
    logic [INTF_CTL_WD-1:0] rx_mii_c, rx_mii_c_0, rx_mii_c_1;
    logic 	 rx_mii_vld, rx_mii_vld_0, rx_mii_vld_1;
    logic 	 rx_mii_am, rx_mii_am_0, rx_mii_am_1;
    
    CFG_MODE_0_s cfg_mode_reg_0, cfg_mode_1_reg_0;
    CFG_MODE_1_s cfg_mode_reg_1, cfg_mode_1_reg_1;
    CFG_MODE_2_s cfg_mode_reg_2, cfg_mode_1_reg_2;
    CFG_MODE_3_s cfg_mode_reg_3, cfg_mode_1_reg_3;
    CFG_START_PKT_GEN_s cfg_start_pkt_gen_reg, cfg_start_pkt_gen_1_reg;
    CFG_START_XFER_PKT_s cfg_xfer_pkt_reg, cfg_xfer_pkt_1_reg;
    CFG_CNT_STATS_s cnt_reg, cnt_1_reg;
    logic 	 test_fail, test_fail_stats, test_fail_1, test_fail_stats_1;
    CFG_DREG_s readdata_reg, readdata_1_reg;

    //----------------------------------------------------------------------------------------
    //----------------------------------------------------------------------------------------
    // AM Insertion logic checker
    logic [3:0]  tb_am_ins_cyc, tb_am_ins_cyc_cnt, tb_am_ins_sample_cnt,
		 tb_am_ins_cnt, am_ins_chk_err_cnt;
    logic [16:0] tb_am_ins_period, tb_am_ins_period_cnt;
    logic 	 tb_am_ins_en, tb_tx_vld_end, tb_tx_vld_start,
		 tb_am_ins_cyc_en, 
                 tb_am_ins_cyc_end, tb_am_ins_cyc_start,
		 tb_tx_mii_am_pos, tb_tx_mii_am_neg, tb_start_am_ins_sample,
		 tx_mii_am_c1, am_ins_chk_err, am_ins_chk_err_stat;
    
    //----------------------------------------------------------------------------------------
    //----------------------------------------------------------------------------------------
    
    always_ff @(posedge clk_avmm) begin
	if (test_fail)
	    test_fail_stats <= '1;
	
	if (rst)
	    test_fail_stats <= '0;
    end
    
    always_ff @(posedge clk_avmm) begin
	if (test_fail_1)
	    test_fail_stats_1 <= '1;
	
	if (rst)
	    test_fail_stats_1 <= '0;
    end
   
    initial begin
	//$vcdpluson;	 
	Init;

	test_ed;
       		
	repeat (10) @(posedge clk);
        
	$finish;
    end // initial begin

    task test_ed;
       begin	  
	    sys_reset;
	  
	    repeat (200) @(posedge clk_avmm);	 
	    $display("***********************************************************************");
	    $display("**** Test: DYN_PKT_GEN=%0d; RATE_MODE=%0d; MODE_OP=%0d; PKT_LEN_MODE=%0d; ****"
                           , PARAM_DYN_PKT_GEN
                           , PARAM_RATE_OP
                           , PARAM_MODE_OP
                           , PARAM_PKT_LEN_MODE );
	    $display("************************************************************************");
	    test_lb(   MODE_OP_e'(MODE_PCS), 
		       MODE_e'(MODE_400G), 
		       PKT_LEN_MODE_e'(FIX_PKT_LEN),
	               DAT_PAT_MODE_e'(INC_DAT_PAT),
		       8'd1,        // no_of_inc_bytes
		       11'd256,     // fix_pkt_len
		       FIX_PKT_LEN_NO_PKT_GEN,      // no_of_pkt_gen	     
		       FIX_PKT_LEN_NO_PKT_XFER       // no_of_xfer_pkt		       
		   );

	    soft_reset;	  
	    repeat (200) @(posedge clk_avmm);
	    $display("***********************************************************************");
	    $display("**** Test: DYN_PKT_GEN=%0d; RATE_MODE=%0d; MODE_OP=%0d; PKT_LEN_MODE=%0d; ****"
                           , PARAM_DYN_PKT_GEN
                           , PARAM_RATE_OP
                           , PARAM_MODE_OP
                           , PARAM_PKT_LEN_MODE );
	    $display("************************************************************************");
	    
	    test_lb(MODE_OP_e'(MODE_PCS), 
		       MODE_e'(MODE_400G), 
		       PKT_LEN_MODE_e'(INC_PKT_LEN),
		       DAT_PAT_MODE_e'(INC_DAT_PAT),
		       8'd1,        // no_of_inc_bytes
		       11'd256,     // fix_pkt_len
		       INC_PKT_LEN_NO_PKT_GEN,      // no_of_pkt_gen	     
		       INC_PKT_LEN_NO_PKT_XFER       // no_of_xfer_pkt		       
		   );	   
	  
	    repeat (200) @(posedge clk_avmm);
            soft_reset;
	    $display("***********************************************************************");
	    $display("**** Test: DYN_PKT_GEN=%0d; RATE_MODE=%0d; MODE_OP=%0d; PKT_LEN_MODE=%0d; ****"
                           , PARAM_DYN_PKT_GEN
                           , PARAM_RATE_OP
                           , PARAM_MODE_OP
                           , PARAM_PKT_LEN_MODE );
	    $display("************************************************************************");
	    
	    test_lb(MODE_OP_e'(MODE_PCS), 
		    MODE_e'(MODE_400G), 
		    PKT_LEN_MODE_e'(RND_PKT_LEN),
	            DAT_PAT_MODE_e'(RND_DAT_PAT),
		    8'd1,        // no_of_inc_bytes
		    11'd256,     // fix_pkt_len
		    RND_PKT_LEN_NO_PKT_GEN,      // no_of_pkt_gen	     
		    RND_PKT_LEN_NO_PKT_XFER       // no_of_xfer_pkt		       
		   );	    
	   
       end
    endtask // test_am_PCS_400G_fix_pkt_len
   
      
    task test_lb;
	input MODE_OP_e      mode_op;
	input MODE_e         mode;
	input PKT_LEN_MODE_e pkt_len_mode;
        input DAT_PAT_MODE_e pat_mode;
	input [7:0] no_of_inc_bytes;
	input [10:0] fix_pkt_len;
	input [12:0] no_of_pkt_gen;      
	input [15:0] no_of_xfer_pkt;
	
	logic disable_am_ins;
	logic [3:0]  am_ins_cyc;
	logic [16:0] am_ins_period;
	begin
	    
	    disable_am_ins = '1;
	    am_ins_cyc = '0;
	    am_ins_period = '0;
	    
	    rx2tx_lb_en = '1;
	    
	    //sys_reset;
	    
	    cfg_dev_0 ( mode_op,
			mode,
			pkt_len_mode,
			pat_mode,
       			no_of_inc_bytes,
			fix_pkt_len,
       			no_of_pkt_gen,      
			no_of_xfer_pkt,
			!rx2tx_lb_en,         
			disable_am_ins,
			am_ins_cyc,
			am_ins_period
			);
	    
	    cfg_dev_1 ( mode_op,
			mode,
			pkt_len_mode,
			pat_mode,
       			no_of_inc_bytes,
			fix_pkt_len,
       			no_of_pkt_gen,      
			no_of_xfer_pkt,
			rx2tx_lb_en,         
			disable_am_ins,
			am_ins_cyc,
			am_ins_period
			);
	    
	    
	    repeat (10) @(posedge clk_avmm);
	    
	   // generate pkts "write pkt data to buffer memory" and transmit pkt after pkt generation
	   gen_n_xfer_pkt(no_of_xfer_pkt, 32'd0);

	   // clr counters exd_0;
	   //csr_wr_clr_cnt();

	   // clr counters exd_1;
	   //csr_wr_clr_cnt_1();

	   // stop pkt_gen
	   //csr_stop_pkt_gen();
	   
	   // generate pkts "write pkt data to buffer memory" and transmit pkt after pkt generation
	   //gen_n_xfer_pkt(no_of_xfer_pkt, 32'd0);
	   
	   
	   /*
	   $display("***********************************************************************");
	   $display("****                   Wait for Initialization Complete            ****");

	    repeat (7000) @(posedge clk_avmm);
	    
	    csr_rd_access( {ADDR_CFG_MODE_0, 2'd0} );
	    
	    while (!cfg_mode_reg_0.init_done) begin
		csr_rd_access( {ADDR_CFG_MODE_0, 2'd0} );
		repeat (2000) @(posedge clk_avmm);
		
	    end
	    
	    $display("****                   Initialization Complete                     ****");
	    $display("***********************************************************************\n");	 
	    */  
	end
    endtask // test_lb
   
    // Config Device 0
    task cfg_dev_0;
	input MODE_OP_e      mode_op;
	input MODE_e         mode;
	input PKT_LEN_MODE_e pkt_len_mode;
        input DAT_PAT_MODE_e pat_mode;
	input [7:0] no_of_inc_bytes;
	input [10:0] fix_pkt_len;
	input [12:0] no_of_pkt_gen;      
	input [15:0] no_of_xfer_pkt;
	input 	     rx2tx_lb;
	input 	     disable_am_ins;
	input [3:0]  am_ins_cyc;
	input [16:0] am_ins_period;
	
	CFG_MODE_0_s cfg_mode_reg_0;
	CFG_MODE_1_s cfg_mode_reg_1;
	CFG_MODE_2_s cfg_mode_reg_2;
	CFG_MODE_3_s cfg_mode_reg_3;
	
	begin
	    $display("***********************************************************************");
	    $display("****            Read Config Registers Default Settings             ****\n");
	    csr_rd_cfg_reg;
	    
	    repeat (20) @(posedge clk_avmm);
	    
	    $display("***********************************************************************");
	    $display("**** Start Config Registers: Rd Modify Wr to Cfg Register          ****");	    
	    csr_rd_access({ADDR_CFG_MODE_3, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    cfg_mode_reg_3 = readdata_reg;
	    cfg_mode_reg_3.am_ins_cyc = am_ins_cyc;
	    cfg_mode_reg_3.am_ins_period = am_ins_period;
	    // set am info
	    csr_wr_access ({ADDR_CFG_MODE_3, 2'd0}, cfg_mode_reg_3);
	    repeat (2) @(posedge clk_avmm);

	    
	    csr_rd_access({ADDR_CFG_MODE_2, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    cfg_mode_reg_2 = readdata_reg;
	    cfg_mode_reg_2.no_of_pkt_gen  = no_of_pkt_gen;
	    cfg_mode_reg_2.no_of_xfer_pkt = no_of_xfer_pkt;
	    // set number of pkt to transmit
	    csr_wr_access ({ADDR_CFG_MODE_2, 2'd0}, cfg_mode_reg_2);
	    repeat (2) @(posedge clk_avmm);
	    
	    csr_rd_access({ADDR_CFG_MODE_1, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    cfg_mode_reg_1 = readdata_reg;
	    cfg_mode_reg_1.fix_pkt_len = fix_pkt_len;
	    cfg_mode_reg_1.no_of_inc_bytes = no_of_inc_bytes;	 
	    // set fix_pkt_len and no_of_inc_bytes
	    csr_wr_access ({ADDR_CFG_MODE_1, 2'd0}, cfg_mode_reg_1);
	    repeat (2) @(posedge clk_avmm);
	    
	    csr_rd_access({ADDR_CFG_MODE_0, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    cfg_mode_reg_0 = readdata_reg;
	    cfg_mode_reg_0.mode           = PARAM_RATE_OP;
	    cfg_mode_reg_0.mode_op        = PARAM_MODE_OP;
	    cfg_mode_reg_0.pkt_len_mode   = pkt_len_mode; 
	    cfg_mode_reg_0.pat_mode       = pat_mode;
	    cfg_mode_reg_0.rx2tx_lb       = rx2tx_lb;
	    cfg_mode_reg_0.disable_am_ins = disable_am_ins;
	    // set mode of operation
	    csr_wr_access ({ADDR_CFG_MODE_0, 2'd0}, cfg_mode_reg_0);
	    repeat (10) @(posedge clk_avmm);
	    $display("****        Dev_0 Read Config Registers After Configuration        ****");
	    csr_rd_cfg_reg;
	    $display("****                     Config Registers Done                     ****");
	    $display("***********************************************************************\n");
	end
    endtask
	
    // Config Device 1
    task cfg_dev_1;
	input MODE_OP_e      mode_op;
	input MODE_e         mode;
	input PKT_LEN_MODE_e pkt_len_mode;
        input DAT_PAT_MODE_e pat_mode;
	input [7:0] no_of_inc_bytes;
	input [10:0] fix_pkt_len;
	input [12:0] no_of_pkt_gen;      
	input [15:0] no_of_xfer_pkt;
	input 	     rx2tx_lb;
	input 	     disable_am_ins;
	input [3:0]  am_ins_cyc;
	input [16:0] am_ins_period;
       	
	CFG_MODE_0_s t1_cfg_mode_0;
	CFG_MODE_1_s t1_cfg_mode_1;
	CFG_MODE_2_s t1_cfg_mode_2;
	CFG_MODE_3_s t1_cfg_mode_3;
	
	begin
	    $display("***********************************************************************");
	    $display("****        Dev_1 Read Config Registers Default Settings           ****\n");
	    csr_rd_cfg_reg_1;
	    
	    repeat (20) @(posedge clk_avmm);
	    
	    $display("***********************************************************************");
	    $display("**** Dev_1 Start Config Registers: Rd Modify Wr to Cfg Register    ****");
	    csr_rd_access_1({ADDR_CFG_MODE_3, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    t1_cfg_mode_3 = readdata_1_reg;
	    t1_cfg_mode_3.am_ins_cyc = am_ins_cyc;
	    t1_cfg_mode_3.am_ins_period = am_ins_period;
	    // set am info
	    csr_wr_access_1 ({ADDR_CFG_MODE_3, 2'd0}, t1_cfg_mode_3);
	    repeat (2) @(posedge clk_avmm);
	    
	    csr_rd_access_1({ADDR_CFG_MODE_2, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    t1_cfg_mode_2 = readdata_1_reg;
	    t1_cfg_mode_2.no_of_pkt_gen  = no_of_pkt_gen;
	    t1_cfg_mode_2.no_of_xfer_pkt = no_of_xfer_pkt;
	    // set number of pkt to transmit
	    csr_wr_access_1 ({ADDR_CFG_MODE_2, 2'd0}, t1_cfg_mode_2);
	    repeat (2) @(posedge clk_avmm);
	    
	    csr_rd_access_1({ADDR_CFG_MODE_1, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    t1_cfg_mode_1 = readdata_1_reg;
	    t1_cfg_mode_1.fix_pkt_len = fix_pkt_len;
	    t1_cfg_mode_1.no_of_inc_bytes = no_of_inc_bytes;	 
	    // set fix_pkt_len and no_of_inc_bytes
	    csr_wr_access_1 ({ADDR_CFG_MODE_1, 2'd0}, t1_cfg_mode_1);
	    repeat (2) @(posedge clk_avmm);
	    
	    csr_rd_access_1({ADDR_CFG_MODE_0, 2'd0});
	    repeat (2) @(posedge clk_avmm);
	    t1_cfg_mode_0 = readdata_1_reg;
	    t1_cfg_mode_0.mode           = mode;
	    t1_cfg_mode_0.mode_op        = mode_op;
	    t1_cfg_mode_0.pkt_len_mode   = pkt_len_mode;
	    t1_cfg_mode_0.pat_mode       = pat_mode;
	    t1_cfg_mode_0.rx2tx_lb       = rx2tx_lb;
	    t1_cfg_mode_0.disable_am_ins = disable_am_ins;
	    
	    // set mode of operation
	    csr_wr_access_1 ({ADDR_CFG_MODE_0, 2'd0}, t1_cfg_mode_0);
	    repeat (10) @(posedge clk_avmm);
	    $display("****        Dev_1 Read Config Registers After Configuration        ****");
	    csr_rd_cfg_reg_1;
	    $display("****                Dev_1 Config Registers Done                    ****");
	    $display("***********************************************************************\n");
	end
    endtask

	
    task sys_reset;
	begin	    
	    rst = '1;	 
	    
	    repeat (100) @(posedge clk_avmm);
	    rst = '0;
	    repeat (1000) @(posedge clk_avmm);
	    
	    $display("***********************************************************************");
	    $display("****                   System Reset                                ****\n");
	    /*
	    $display("***********************************************************************");
	    $display("****                   Wait for Initialization Complete            ****");

	    repeat (7000) @(posedge clk_avmm);
	    
	    csr_rd_access( {ADDR_CFG_MODE_0, 2'd0} );
	    
	    while (!cfg_mode_reg_0.init_done) begin
		csr_rd_access( {ADDR_CFG_MODE_0, 2'd0} );
		repeat (2000) @(posedge clk_avmm);
		
	    end
	    
	    $display("****                   Initialization Complete                     ****");
	    $display("***********************************************************************\n");
	     */
	end
    endtask

   task soft_reset;
      $display("*********************************************************************** ");
      $display("****        Soft Reset                                             **** ");
	   // soft reset exd_0
	   csr_wr_access( {ADDR_SW_RST, 2'd0}, '1);
	   repeat (10) @(posedge clk_avmm);
	   csr_wr_access( {ADDR_SW_RST, 2'd0}, '0);
	   repeat (10) @(posedge clk_avmm);

	   // soft reset exd_1
	   csr_wr_access_1( {ADDR_SW_RST, 2'd0}, '1);
	   repeat (10) @(posedge clk_avmm);
	   csr_wr_access_1( {ADDR_SW_RST, 2'd0}, '0);
	   repeat (10) @(posedge clk_avmm);
   endtask // sys_reset
   
   task Init;
       begin
	   clk  = '0;
	   clkf = '1;
	   clk_avmm = '0;
	   rst = '1;
	  
	   test_fail = '0;
	   rx2tx_lb_en = '0;
	   
	   address = '0;
	   writedata = '0;
	   read = '0;
	   write = '0;
	   
	   address_1 = '0;
	   writedata_1 = '0;
	   read_1 = '0;
	   write_1 = '0;

	   tb_am_ins_cyc = '0;
	   tb_am_ins_period = '0;
	   tb_am_ins_en = '0;
	   
	   //sys_reset;
	   
	 

	   repeat (1000) @(posedge clk);
       end
   endtask // Init

   logic [15:0] tx_mii_rdy_cnt;
   
   always_ff @(posedge clkf) begin
      tx_mii_rdy_cnt <= tx_mii_rdy_cnt + 1'b1;
      
      if (rst)
	tx_mii_rdy_cnt <= '0;
   end

   always_ff @(posedge clkf) begin
      if (tx_mii_rdy_cnt[7:2] == 6'h20)
	tx_mii_ready <= '0;
      else
	tx_mii_ready <= '1;
   end

    //-----------------------------------------------------------------------------------------
    // Packets Transmission
    task xfer_pkt;
	input [31:0] cnt_exp;
	input [31:0] err_cnt_exp;
	
	begin
	    CFG_START_XFER_PKT_s xfer_pkt_gen_reg;
	    CFG_MODE_2_s mode_2_reg;
	    
	    //csr_rd_cfg_reg;
	    repeat (100) @(posedge clk_avmm);
	    
	    xfer_pkt_gen_reg = '0;
	    xfer_pkt_gen_reg.start_xfer_pkt = '1;
	    $display("***********************************************************************");
	    $display("****             Start Packet Transmission                         ****");
	    
	    // initiate pkt transmission
	    csr_wr_access ({ADDR_CFG_START_XFER_PKT, 2'd0}, xfer_pkt_gen_reg);
	    
	    repeat (100) @(posedge clk_avmm);
	    csr_rd_access( {ADDR_CFG_START_XFER_PKT, 2'd0});
	    
	    while (!cfg_xfer_pkt_reg.pkt_xfer_done_stat) begin
		csr_rd_access( {ADDR_CFG_START_XFER_PKT, 2'd0} );
		repeat (5000) @(posedge clk_avmm);
	    end
	    
	    repeat (500) @(posedge clk_avmm);
	    $display("****               Packet Transmission Finish                      ****");
	    $display("***********************************************************************\n");
	    
	    repeat (1000) @(posedge clk_avmm);
	    // read dev_0 expected counters stats
	    csr_rd_cnt_exp(cnt_exp, err_cnt_exp);
	    
	    // read dev_1 expected counters stats
	    csr_rd_cnt_exp_1(cnt_exp, err_cnt_exp);	 
            
	    //csr_rd_cnt;
	    repeat (200) @(posedge clk_avmm);
	    
	    // check fail/pass stat
	    if (test_fail_stats | am_ins_chk_err_stat) begin
		if (test_fail_stats)
		    $display("**** Stats Check Error  ****");
		else if (am_ins_chk_err_stat)
		    $display("**** AM Insertion Check Error  ****");
		
		$display("**** Test FAILED **** \n");
		repeat (200) @(posedge clk_avmm);
		$finish;
	    end
	    else
		$display("**** Test PASSED **** \n");
	end
    endtask


   
   // packet generation
   task gen_pkt;

      begin
	 CFG_START_PKT_GEN_s start_pkt_gen_reg;
	 start_pkt_gen_reg = '0;
	 start_pkt_gen_reg.start_pkt_gen = '1;

	 $display("***********************************************************************");
	 $display("****                   Start Packet Generation                     ****");
	 csr_wr_access ({ADDR_CFG_START_PKT_GEN, 2'd0}, start_pkt_gen_reg);
	 repeat (100) @(posedge clk_avmm);
	 csr_rd_access( {ADDR_CFG_START_PKT_GEN, 2'd0} );
	 
	 while (!cfg_start_pkt_gen_reg.pkt_gen_done_stat) begin
	    csr_rd_access( {ADDR_CFG_START_PKT_GEN, 2'd0} );
	    repeat (10000) @(posedge clk_avmm);
	 end

	 $display("****              Packet Generation Finish                         ****");
	 $display("***********************************************************************\n");
      end
   endtask // gen_pkt

   // packet generation and xfer packet
   task gen_n_xfer_pkt;
      input [31:0] cnt_exp;
      input [31:0] err_cnt_exp;
      begin
	 CFG_START_PKT_GEN_s start_pkt_gen_reg;
	 start_pkt_gen_reg = '0;
	 start_pkt_gen_reg.sw_gen_pkt    = '0;
	 start_pkt_gen_reg.dyn_pkt_gen   = '0;
	 start_pkt_gen_reg.start_pkt_gen = '1;
	 start_pkt_gen_reg.last_mem_addr = 'h1;
	 
	 $display("***********************************************************************");
	 $display("****                   Start Packet Generation                     ****");
	 csr_wr_access ({ADDR_CFG_START_PKT_GEN, 2'd0}, start_pkt_gen_reg);
	 repeat (100) @(posedge clk_avmm);
	 csr_rd_access( {ADDR_CFG_START_PKT_GEN, 2'd0} );
	 
	 while (!cfg_start_pkt_gen_reg.pkt_gen_done_stat) begin
	    csr_rd_access( {ADDR_TX_PKT_CNT, 2'd0});
	    csr_rd_access( {ADDR_CFG_START_PKT_GEN, 2'd0} );
	    repeat (5000) @(posedge clk_avmm);
	 end

	 /*
	 $display("****              Packet Generation Finish                         ****");
	 $display("***********************************************************************\n");

	 $display("***********************************************************************");
	 $display("****             Start Packet Transmission                         ****");
	  */
	 repeat (100) @(posedge clk_avmm);
	 csr_rd_access( {ADDR_CFG_START_XFER_PKT, 2'd0});
	    
	 while (!cfg_xfer_pkt_reg.pkt_xfer_done_stat) begin
	    csr_rd_access( {ADDR_TX_PKT_CNT, 2'd0});
	    csr_rd_access( {ADDR_CFG_START_XFER_PKT, 2'd0} );	    
	    repeat (5000) @(posedge clk_avmm);
	 end
	    
	 repeat (10) @(posedge clk_avmm);
	 $display("****               Packet Transmission Finish                      ****");
	 $display("***********************************************************************\n");

	 repeat (1000) @(posedge clk_avmm);
	 // read dev_0 expected counters stats
	 csr_rd_cnt_exp(cnt_exp, err_cnt_exp);
	 
	 // read dev_1 expected counters stats
	 csr_rd_cnt_exp_1(cnt_exp, err_cnt_exp);	 
         
	 //csr_rd_cnt;
	 repeat (200) @(posedge clk_avmm);
	 
	 // check fail/pass stat
	 if (test_fail_stats | am_ins_chk_err_stat) begin
	    if (test_fail_stats)
	      $display("**** Stats Check Error  ****");
	    else if (am_ins_chk_err_stat)
	      $display("**** AM Insertion Check Error  ****");
	    
	    $display("**** Test FAILED **** \n");
	    repeat (200) @(posedge clk_avmm);
	    $finish;
	 end
	 else
	   $display("**** Test PASSED **** \n");
      end
   endtask // gen_n_xfer_pkt

   
   //-----------------------------------------------------------------------------------------
   // csr start pkt gen config exd_0
   task csr_start_pkt_gen;
      CFG_START_PKT_GEN_s start_pkt_gen_reg;
      
      begin
	 $display("**** DEV0: Start Pkt Gen Enable **** ");
	 csr_rd_access({ADDR_CFG_START_PKT_GEN, 2'd0});
	 repeat (2) @(posedge clk_avmm);
	 start_pkt_gen_reg = readdata_reg;
	 start_pkt_gen_reg.start_pkt_gen   = '1;
	 // set number of pkt to transmit
	 csr_wr_access ({ADDR_CFG_START_PKT_GEN, 2'd0}, start_pkt_gen_reg);
	 repeat (2) @(posedge clk_avmm);
      end
   endtask // csr_start_pkt_gen

   //-----------------------------------------------------------------------------------------
   // csr stop pkt gen config exd_0
   task csr_stop_pkt_gen;
      CFG_START_PKT_GEN_s start_pkt_gen_reg;
 
      begin
	 $display("**** DEV0: Start Pkt Gen Enable **** ");
	 csr_rd_access({ADDR_CFG_START_PKT_GEN, 2'd0});
	 repeat (2) @(posedge clk_avmm);
	 start_pkt_gen_reg = readdata_reg;
	 start_pkt_gen_reg.start_pkt_gen   = '0;
	 // set number of pkt to transmit
	 csr_wr_access ({ADDR_CFG_START_PKT_GEN, 2'd0}, start_pkt_gen_reg);
	 repeat (2) @(posedge clk_avmm);
      end
   endtask // csr_start_pkt_gen

   //-----------------------------------------------------------------------------------------
   // csr start pkt gen config exd_1
   task csr_start_pkt_gen_1;
      CFG_START_PKT_GEN_s start_pkt_gen_reg;
      
      begin
	 $display("**** DEV0: Start Pkt Gen Enable **** ");
	 csr_rd_access_1({ADDR_CFG_START_PKT_GEN, 2'd0});
	 repeat (2) @(posedge clk_avmm);
	 start_pkt_gen_reg = readdata_reg;
	 start_pkt_gen_reg.start_pkt_gen   = '1;
	 // set number of pkt to transmit
	 csr_wr_access_1({ADDR_CFG_START_PKT_GEN, 2'd0}, start_pkt_gen_reg);
	 repeat (2) @(posedge clk_avmm);
      end
   endtask 

   //-----------------------------------------------------------------------------------------
   // csr stop pkt gen config exd_1
   task csr_stop_pkt_gen_1;
      CFG_START_PKT_GEN_s start_pkt_gen_reg;
 
      begin
	 $display("**** DEV0: Start Pkt Gen Enable **** ");
	 csr_rd_access({ADDR_CFG_START_PKT_GEN, 2'd0});
	 repeat (2) @(posedge clk_avmm);
	 start_pkt_gen_reg = readdata_reg;
	 start_pkt_gen_reg.start_pkt_gen   = '0;
	 // set number of pkt to transmit
	 csr_wr_access ({ADDR_CFG_START_PKT_GEN, 2'd0}, start_pkt_gen_reg);
	 repeat (2) @(posedge clk_avmm);
      end
   endtask // csr_start_pkt_gen
   
   //-----------------------------------------------------------------------------------------
   // csr read config registers from exd_0
   task csr_rd_cfg_reg;
      begin
	 $display("**** Dev_0 Read Config Registers **** ");
	 csr_rd_access( {ADDR_CFG_MODE_0, 2'd0});
	 csr_rd_access( {ADDR_CFG_MODE_1, 2'd0});
	 csr_rd_access( {ADDR_CFG_MODE_2, 2'd0});
	 csr_rd_access( {ADDR_CFG_MODE_3, 2'd0});
	 $display(" \n ");
      end
   endtask // csr_rd_cfg_reg

   //-----------------------------------------------------------------------------------------
   // csr read config registers from exd_1
   task csr_rd_cfg_reg_1;
      begin
	 $display("**** Dev_1 Read Config Registers **** ");
	 csr_rd_access_1( {ADDR_CFG_MODE_0, 2'd0});
	 csr_rd_access_1( {ADDR_CFG_MODE_1, 2'd0});
	 csr_rd_access_1( {ADDR_CFG_MODE_2, 2'd0});
	 csr_rd_access_1( {ADDR_CFG_MODE_3, 2'd0});
	  $display(" \n ");
      end
   endtask 

   //-----------------------------------------------------------------------------------------
   // csr clr counters from exd_0
   task csr_wr_clr_cnt;
      begin
	 $display("**** Clear Counter Registers exd_0 **** ");
	 csr_wr_access( {ADDR_TX_SOP_CNT, 2'd0}, '0);
         csr_wr_access( {ADDR_TX_EOP_CNT, 2'd0}, '0);
         csr_wr_access( {ADDR_TX_PKT_CNT, 2'd0}, '0);
	 csr_wr_access( {ADDR_RX_CRC_OK_CNT, 2'd0}, '0);
         csr_wr_access( {ADDR_RX_CRC_ERR_CNT, 2'd0}, '0);
         csr_wr_access( {ADDR_RX_SOP_CNT, 2'd0}, '0);
         csr_wr_access( {ADDR_RX_EOP_CNT, 2'd0}, '0);
         csr_wr_access( {ADDR_RX_PKT_CNT, 2'd0}, '0);
	 csr_wr_access( {ADDR_CFG_START_XFER_PKT, 2'd0}, '0);
	 csr_wr_access( {ADDR_CFG_START_PKT_GEN, 2'd0}, '0);
	 
         $display(" \n ");
      end
   endtask // csr_wr_clr_cnt

   //-----------------------------------------------------------------------------------------
   // csr clr counters from exd_1
   task csr_wr_clr_cnt_1;
      begin
	 $display("**** Clear Counter Registers exd_1 **** ");
	 csr_wr_access_1( {ADDR_TX_SOP_CNT, 2'd0}, '0);
         csr_wr_access_1( {ADDR_TX_EOP_CNT, 2'd0}, '0);
         csr_wr_access_1( {ADDR_TX_PKT_CNT, 2'd0}, '0);
	 csr_wr_access_1( {ADDR_RX_CRC_OK_CNT, 2'd0}, '0);
         csr_wr_access_1( {ADDR_RX_CRC_ERR_CNT, 2'd0}, '0);
         csr_wr_access_1( {ADDR_RX_SOP_CNT, 2'd0}, '0);
         csr_wr_access_1( {ADDR_RX_EOP_CNT, 2'd0}, '0);
         csr_wr_access_1( {ADDR_RX_PKT_CNT, 2'd0}, '0);
	 csr_wr_access_1( {ADDR_CFG_START_XFER_PKT, 2'd0}, '0);
	 csr_wr_access_1( {ADDR_CFG_START_PKT_GEN, 2'd0}, '0);
	 
          $display(" \n ");
      end
   endtask 
   
   //-----------------------------------------------------------------------------------------
   // csr read counters from exd_0
   task csr_rd_cnt;
      begin
	 $display("**** Read Counter Registers exd_0 **** ");
	 csr_rd_access( {ADDR_TX_SOP_CNT, 2'd0});
         csr_rd_access( {ADDR_TX_EOP_CNT, 2'd0});
         csr_rd_access( {ADDR_TX_PKT_CNT, 2'd0});
	 csr_rd_access( {ADDR_RX_CRC_OK_CNT, 2'd0});
         csr_rd_access( {ADDR_RX_CRC_ERR_CNT, 2'd0});
         csr_rd_access( {ADDR_RX_SOP_CNT, 2'd0});
         csr_rd_access( {ADDR_RX_EOP_CNT, 2'd0});
         csr_rd_access( {ADDR_RX_PKT_CNT, 2'd0});
          $display(" \n ");
      end
   endtask // csr_rd_cnt

    //-----------------------------------------------------------------------------------------
    // csr read counters from exd_1
    task csr_rd_cnt_1;
	begin
	    $display("**** Dev_1 Read Counter Registers exd_1 **** ");
	    csr_rd_access_1( {ADDR_RX_SOP_CNT, 2'd0});
            csr_rd_access_1( {ADDR_RX_EOP_CNT, 2'd0});
            csr_rd_access_1( {ADDR_RX_PKT_CNT, 2'd0});
	    csr_rd_access_1( {ADDR_RX_CRC_OK_CNT, 2'd0});
            csr_rd_access_1( {ADDR_RX_CRC_ERR_CNT, 2'd0});
            
	    csr_rd_access_1( {ADDR_TX_SOP_CNT, 2'd0});
            csr_rd_access_1( {ADDR_TX_EOP_CNT, 2'd0});
            csr_rd_access_1( {ADDR_TX_PKT_CNT, 2'd0});
	    
         $display(" \n ");
	end
    endtask 

    //-----------------------------------------------------------------------------------------
    // csr read counters from exd_0
    task csr_rd_cnt_exp;
	input [31:0] cnt_exp;
	input [31:0] err_cnt_exp;
	
	begin
	    $display("**** Read Counters Stats exd_0 **** ");
	    csr_rd_access_exp( {ADDR_TX_SOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp( {ADDR_TX_EOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp( {ADDR_TX_PKT_CNT, 2'd0},     cnt_exp);
	    csr_rd_access_exp( {ADDR_RX_CRC_OK_CNT, 2'd0},  cnt_exp);
            csr_rd_access_exp( {ADDR_RX_CRC_ERR_CNT, 2'd0}, err_cnt_exp);
            csr_rd_access_exp( {ADDR_RX_SOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp( {ADDR_RX_EOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp( {ADDR_RX_PKT_CNT, 2'd0},     cnt_exp);
	    repeat (10) @(posedge clk_avmm);
            $display(" \n ");
	end
    endtask // csr_rd_cnt_exp

    //-----------------------------------------------------------------------------------------
    // csr read counters from exd_1
    task csr_rd_cnt_exp_1;
	input [31:0] cnt_exp;
	input [31:0] err_cnt_exp;
	
	begin
	    $display("**** Dev_1 Read Counters Stats exd_1 **** ");
	    
            csr_rd_access_exp_1( {ADDR_RX_SOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp_1( {ADDR_RX_EOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp_1( {ADDR_RX_PKT_CNT, 2'd0},     cnt_exp);
	    csr_rd_access_exp_1( {ADDR_RX_CRC_OK_CNT, 2'd0},  cnt_exp);
            csr_rd_access_exp_1( {ADDR_RX_CRC_ERR_CNT, 2'd0}, err_cnt_exp);
	    csr_rd_access_exp_1( {ADDR_TX_SOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp_1( {ADDR_TX_EOP_CNT, 2'd0},     cnt_exp);
            csr_rd_access_exp_1( {ADDR_TX_PKT_CNT, 2'd0},     cnt_exp);
            $display(" \n ");
	end
    endtask
    

   //-----------------------------------------------------------------------------------------
   // csr read to exd_0
   task csr_rd_access;
      input [9:0] addr;      

      begin
	 wait (tb_top.exd.waitrequest === 0)

	   @(posedge clk_avmm) begin
	      read      <= '1;
	      address   <= addr;
	      write     <= '0;
	      writedata <= '0;
	   end
	 
	 repeat (1) @(posedge clk_avmm);
	 #10;
	 
	 wait (tb_top.exd.waitrequest === 1)
	   @(posedge clk_avmm) begin
	      read      <= '0;
	      write     <= '0;
	   end
	 repeat (4) @(posedge clk_avmm);
      end
   endtask // csr_rd_access

   //-----------------------------------------------------------------------------------------
   // csr read to exd_1
   task csr_rd_access_1;
      input [9:0] addr;      

      begin
	 wait (tb_top.exd_1.waitrequest === 0)

	   @(posedge clk_avmm) begin
	      read_1      <= '1;
	      address_1   <= addr;
	      write_1     <= '0;
	      writedata_1 <= '0;
	   end
	 
	 repeat (1) @(posedge clk_avmm);
	 #10;
	 
	 wait (tb_top.exd_1.waitrequest === 1)
	   @(posedge clk_avmm) begin
	      read_1      <= '0;
	      write_1     <= '0;
	   end
	 repeat (4) @(posedge clk_avmm);
      end
   endtask

   //-----------------------------------------------------------------------------------------
   // csr read to exd_0
   task csr_rd_access_exp;
      input [9:0] addr;   
      input [31:0] exp_rdata;
   
      begin
	 test_fail = '0;
	 
	 wait (tb_top.exd.waitrequest === 0)

	   @(posedge clk_avmm) begin
	      read      <= '1;
	      address   <= addr;
	      write     <= '0;
	      writedata <= '0;
	   end
	 
	 repeat (1) @(posedge clk_avmm);
	 #10;
	 
	 wait (tb_top.exd.waitrequest === 1)	 
	   @(posedge clk_avmm) begin
	      read      <= '0;
	      write     <= '0;
	   end

	 #10;
	 wait (tb_top.exd.readdatavalid === 1)
	   if (readdata !== exp_rdata) begin
	     $display("RD ERROR: Expected data = %0d; Actual data = %0d;", exp_rdata, readdata);
	      test_fail = '1;
	   end

	 repeat (4) @(posedge clk_avmm);
      end
      
   endtask // csr_rd_access

   //-----------------------------------------------------------------------------------------
   // csr read to exd_1
   task csr_rd_access_exp_1;
      input [9:0] addr;   
      input [31:0] exp_rdata;
   
      begin
	 test_fail_1 = '0;
	 
	 wait (tb_top.exd_1.waitrequest === 0)

	   @(posedge clk_avmm) begin
	      read_1      <= '1;
	      address_1   <= addr;
	      write_1     <= '0;
	      writedata_1 <= '0;
	   end
	 
	 repeat (1) @(posedge clk_avmm);
	 #10;
	 
	 wait (tb_top.exd_1.waitrequest === 1)	 
	   @(posedge clk_avmm) begin
	      read_1      <= '0;
	      write_1     <= '0;
	   end

	 #10;
	 wait (tb_top.exd_1.readdatavalid === 1)
	   if (readdata_1 !== exp_rdata) begin
	     $display("Dev_1 RD ERROR: Expected data = %0d; Actual data = %0d;", exp_rdata, readdata_1);
	      test_fail_1 = '1;
	   end

	 repeat (4) @(posedge clk_avmm);
      end
      
   endtask // csr_rd_access_exp
   
   //-----------------------------------------------------------------------------------------
   // csr write to exd_0
   task csr_wr_access;
      input [9:0] addr;
      input [31:0] wdata;

      begin
	 wait (tb_top.exd.waitrequest === 0)

	   @(posedge clk_avmm) begin
	      write      <= '1;
	      read       <= '0;
	      address    <= addr;
	      writedata  <= wdata;
	   end
	 
	 repeat (1) @(posedge clk_avmm);
	 #10;
	 
	 wait (tb_top.exd.waitrequest === 1)
	   @(posedge clk_avmm) begin
	      read      <= '0;
	      write     <= '0;
	   end

	 repeat (4) @(posedge clk_avmm);
      end      
   endtask // csr_wr_access

   //-----------------------------------------------------------------------------------------
   // csr write to exd_1
   task csr_wr_access_1;
      input [9:0] addr;
      input [31:0] wdata;

      begin
	 wait (tb_top.exd_1.waitrequest === 0)

	   @(posedge clk_avmm) begin
	      write_1      <= '1;
	      read_1       <= '0;
	      address_1    <= addr;
	      writedata_1  <= wdata;
	   end
	 
	 repeat (1) @(posedge clk_avmm);
	 #10;
	 
	 wait (tb_top.exd_1.waitrequest === 1)
	   @(posedge clk_avmm) begin
	      read_1      <= '0;
	      write_1     <= '0;
	   end

	 repeat (4) @(posedge clk_avmm);
      end      
   endtask


   always_comb begin
      // rx2tx loopback enable
      if (rx2tx_lb_en) begin
	 rx_mii_d = tx_mii_d_1;
	 rx_mii_c = tx_mii_c_1;
	 rx_mii_sync = tx_mii_sync_1;
	 rx_mii_vld  = tx_mii_vld_1;
	 rx_mii_am = tx_mii_am_1;
	 
      end
      // normal op:  loopback at tx2rx of exd_0
      else begin
	 rx_mii_d = tx_mii_d;
	 rx_mii_c = tx_mii_c;
	 rx_mii_sync = tx_mii_sync;
	 rx_mii_vld  = tx_mii_vld;
	 rx_mii_am = tx_mii_am;
      end
   end // always_comb
   
   // example design
   pcs_packet_client #(    .PARAM_AUTO_XFER_PKT (PARAM_AUTO_XFER_PKT) 
	   , .PARAM_RATE_OP (PARAM_RATE_OP)
           , .PARAM_MODE_OP (PARAM_MODE_OP)           
           , .PARAM_PKT_LEN_MODE (PARAM_PKT_LEN_MODE)      
           , .PARAM_DAT_PAT_MODE (PARAM_DAT_PAT_MODE)      
           , .PARAM_TX_IPG_DLY (PARAM_TX_IPG_DLY)        
           , .PARAM_CONT_XFER_PKT (PARAM_CONT_XFER_PKT)     
	   , .PARAM_DISABLE_AM_INS (PARAM_DISABLE_AM_INS)    
	   , .PARAM_RX2TX_LB (PARAM_RX2TX_LB)          
	   , .PARAM_TMII_RDY_FIX_DLY (PARAM_TMII_RDY_FIX_DLY)  
	   , .PARAM_FIX_PKT_LEN (PARAM_FIX_PKT_LEN)       
	   , .PARAM_FIX_DAT_PAT (PARAM_FIX_DAT_PAT)       
	   , .PARAM_NO_OF_INC_BYTES (PARAM_NO_OF_INC_BYTES)   
	   , .PARAM_NO_OF_PKT_GEN (PARAM_NO_OF_PKT_GEN)     
	   , .PARAM_NO_OF_XFER_PKT (PARAM_NO_OF_XFER_PKT)    
	   , .PARAM_AM_INS_PERIOD  (PARAM_AM_INS_PERIOD)    
	   , .PARAM_AM_INS_CYC (PARAM_AM_INS_CYC)
	   , .PARAM_DYN_PKT_GEN (PARAM_DYN_PKT_GEN)
	   , .INIT_FILE_DATA (INIT_FILE_DATA)
	   , .INIT_FILE_DATA_B (INIT_FILE_DATA_B)
           , .INIT_FILE_CTL (INIT_FILE_CTL)
           , .INTF_DATA_WD (INTF_DATA_WD)
	   , .INTF_CTL_WD (INTF_CTL_WD)
	   , .INTF_SYNC_WD (INTF_SYNC_WD)
	     ) exd
     (// inputs
      .tclk (clkf), 
      .clk (clk),
      .clk_avmm (clk_avmm),
      .rst (rst),

      //------------------------------------------------------------------------------------
      // csr interface
      // inputs
      .address (address),
      .writedata (writedata),
      .read (read),
      .write (write),
      
      // outputs
      .readdata (readdata),
      .readdatavalid (readdatavalid),
      .waitrequest (waitrequest),

      //--------------------------------------------------------------------------------------
      // tmii
      // inputs
      .tx_mii_ready ('1),

      // outputs
      .tx_mii_d (tx_mii_d),
      .tx_mii_c (tx_mii_c),
      .tx_mii_sync (tx_mii_sync),
      .tx_mii_vld (tx_mii_vld),
      .tx_mii_am (tx_mii_am),
      //--------------------------------------------------------------------------------------

      //--------------------------------------------------------------------------------------
      // rmii
      .rx_mii_d (rx_mii_d),
      .rx_mii_c (rx_mii_c),
      .rx_mii_sync (rx_mii_sync),
      .rx_mii_vld (rx_mii_vld),
      .rx_mii_am (rx_mii_am)

      );

   

    // example design
    pcs_packet_client#(    .PARAM_AUTO_XFER_PKT (PARAM_AUTO_XFER_PKT) 
	   , .PARAM_RATE_OP (PARAM_RATE_OP)
           , .PARAM_MODE_OP (PARAM_MODE_OP)           
           , .PARAM_PKT_LEN_MODE (PARAM_PKT_LEN_MODE)      
           , .PARAM_DAT_PAT_MODE (PARAM_DAT_PAT_MODE)      
           , .PARAM_TX_IPG_DLY (PARAM_TX_IPG_DLY)        
           , .PARAM_CONT_XFER_PKT (PARAM_CONT_XFER_PKT)     
	   , .PARAM_DISABLE_AM_INS (1)    
	   , .PARAM_RX2TX_LB (1)          
	   , .PARAM_TMII_RDY_FIX_DLY (PARAM_TMII_RDY_FIX_DLY)  
	   , .PARAM_FIX_PKT_LEN (PARAM_FIX_PKT_LEN)       
	   , .PARAM_FIX_DAT_PAT (PARAM_FIX_DAT_PAT)       
	   , .PARAM_NO_OF_INC_BYTES (PARAM_NO_OF_INC_BYTES)   
	   , .PARAM_NO_OF_PKT_GEN (PARAM_NO_OF_PKT_GEN)     
	   , .PARAM_NO_OF_XFER_PKT (PARAM_NO_OF_XFER_PKT)    
	   , .PARAM_AM_INS_PERIOD  (PARAM_AM_INS_PERIOD)    
	   , .PARAM_AM_INS_CYC (PARAM_AM_INS_CYC)     
           , .PARAM_DYN_PKT_GEN (PARAM_DYN_PKT_GEN)  
           , .INIT_FILE_DATA (INIT_FILE_DATA)
	   , .INIT_FILE_DATA_B (INIT_FILE_DATA_B)
           , .INIT_FILE_CTL (INIT_FILE_CTL)
           , .INTF_DATA_WD (INTF_DATA_WD)
	   , .INTF_CTL_WD (INTF_CTL_WD)
	   , .INTF_SYNC_WD (INTF_SYNC_WD) 
          ) exd_1
     (// inputs
      .tclk (clkf), 
      .clk (clk),
      .clk_avmm (clk_avmm),
      .rst (rst),

      //------------------------------------------------------------------------------------
      // csr interface
      // inputs
      .address (address_1),
      .writedata (writedata_1),
      .read (read_1),
      .write (write_1),
      
      // outputs
      .readdata (readdata_1),
      .readdatavalid (readdatavalid_1),
      .waitrequest (waitrequest_1),

      //--------------------------------------------------------------------------------------
      // tmii
      // inputs
      .tx_mii_ready ('1),

      // outputs
      // output to exd_0 if rx2tx_lb_en=1
      .tx_mii_d (tx_mii_d_1),
      .tx_mii_c (tx_mii_c_1),
      .tx_mii_sync (tx_mii_sync_1),
      .tx_mii_vld (tx_mii_vld_1),
      .tx_mii_am (tx_mii_am_1),
      //--------------------------------------------------------------------------------------

      //--------------------------------------------------------------------------------------
      // rmii
      // connect from exd_0
      .rx_mii_d (tx_mii_d),
      .rx_mii_c (tx_mii_c),
      .rx_mii_sync (tx_mii_sync),
      .rx_mii_vld (tx_mii_vld),
      .rx_mii_am (tx_mii_am)

      );

  
   
   always_comb begin
      cfg_mode_reg_0        = readdata;
      cfg_mode_reg_1        = readdata;
      cfg_mode_reg_2        = readdata;
      cfg_mode_reg_3        = readdata;
      cfg_start_pkt_gen_reg = readdata;
      cfg_xfer_pkt_reg      = readdata;
      cnt_reg               = readdata;

      
   end
   
   always_ff @(posedge clk_avmm) begin
      if (readdatavalid) begin
	 readdata_reg <= readdata;
	 
	 case (address[9:2])
	   ADDR_CFG_MODE_0: begin
	      $display("RD_REG: cfg_mode_reg_0: init_done=%0d; "
                 ,cfg_mode_reg_0.init_done );
	       
	      case (cfg_mode_reg_0.mode_op)
		MODE_OP_e'(MODE_PCS): $display("RD_REG: cfg_mode_reg_0: mode_op=MODE_PCS;");
                MODE_OP_e'(MODE_FLEXE): $display("RD_REG: cfg_mode_reg_0: mode_op=MODE_FLEXE; ");
                MODE_OP_e'(MODE_OTN): $display("RD_REG: cfg_mode_reg_0: mode_op=MODE_OTN;");
	      endcase
              case (cfg_mode_reg_0.mode)
		MODE_e'(MODE_10_25G) : $display("RD_REG: cfg_mode_reg_0: mode=MODE_10_25G;");
		MODE_e'(MODE_40_50G) : $display("RD_REG: cfg_mode_reg_0: mode=MODE_40_50G;");
		MODE_e'(MODE_100G) : $display("RD_REG: cfg_mode_reg_0: mode=MODE_100G;");
		MODE_e'(MODE_200G) : $display("RD_REG: cfg_mode_reg_0: mode=MODE_200G;");
		MODE_e'(MODE_400G) : $display("RD_REG: cfg_mode_reg_0: mode=MODE_400G;");
	      endcase
	      case (cfg_mode_reg_0.pkt_len_mode)
	        PKT_LEN_MODE_e'(FIX_PKT_LEN) : $display("RD_REG: cfg_mode_reg_0: pkt_len_mode=FIX_PKT_LEN;");
		PKT_LEN_MODE_e'(INC_PKT_LEN) : $display("RD_REG: cfg_mode_reg_0: pkt_len_mode=INC_PKT_LEN;");
		PKT_LEN_MODE_e'(RND_PKT_LEN) : $display("RD_REG: cfg_mode_reg_0: pkt_len_mode=RND_PKT_LEN;");
	      endcase
	      case (cfg_mode_reg_0.pat_mode)
		DAT_PAT_MODE_e'(FIX_DAT_PAT): $display("RD_REG: cfg_mode_reg_0: pat_mode=FIX_DAT_PAT;");
		DAT_PAT_MODE_e'(INC_DAT_PAT): $display("RD_REG: cfg_mode_reg_0: pat_mode=INC_DAT_PAT;");
		DAT_PAT_MODE_e'(RND_DAT_PAT): $display("RD_REG: cfg_mode_reg_0: pat_mode=RND_DAT_PAT;");
	      endcase
		
	          
	      $display("RD_REG: cfg_mode_reg_0: cont_xfer_mode=%0d; disable_am_ins=%0d; "
                 ,cfg_mode_reg_0.cont_xfer_mode
		 ,cfg_mode_reg_0.disable_am_ins
		       );

	      $display("RD_REG: cfg_mode_reg_0: rx2tx_lb=%0d; ipg_dly=%0d; tmii_rdy_fix_dly=%0d;"                 
	         ,cfg_mode_reg_0.rx2tx_lb
		 ,cfg_mode_reg_0.ipg_dly
                 ,cfg_mode_reg_0.tmii_rdy_fix_dly);
	      
	   end // case: ADDR_CFG_MODE_0
	   ADDR_CFG_MODE_1: begin
	      $display("RD_REG: cfg_mode_reg_1: no_of_inc_bytes=%0d;",cfg_mode_reg_1.no_of_inc_bytes);

	      $display("RD_REG: cfg_mode_reg_1: fix_pattern=0x%0h; fix_pkt_len=%0d;"
		,cfg_mode_reg_1.fix_pattern
	        ,cfg_mode_reg_1.fix_pkt_len);
	   end
	   ADDR_CFG_MODE_2: begin
	      $display("RD_REG: cfg_mode_reg_2: no_of_pkt_gen=%0d; no_of_xfer_pkt=%0d;"
                ,cfg_mode_reg_2.no_of_pkt_gen
		,cfg_mode_reg_2.no_of_xfer_pkt);
	   end
	   ADDR_CFG_MODE_3: begin
	      $display("RD_REG: cfg_mode_reg_3: am_ins_period=%0d; am_ins_cyc=%0d;"
                ,cfg_mode_reg_3.am_ins_period
		,cfg_mode_reg_3.am_ins_cyc);
	   end
	   ADDR_CFG_START_PKT_GEN: begin
	      $display("RD_REG: cfg_start_pkt_gen_reg : start_pkt_gen=%0d; pkt_gen_done_stat=%0d; dyn_pkt_gen=%0d; sw_gen_pkt=%0d; "
                ,cfg_start_pkt_gen_reg.start_pkt_gen
		,cfg_start_pkt_gen_reg.pkt_gen_done_stat
                ,cfg_start_pkt_gen_reg.dyn_pkt_gen
                ,cfg_start_pkt_gen_reg.sw_gen_pkt);
	   end
	   ADDR_CFG_START_XFER_PKT: begin
	      $display("RD_REG:  cfg_xfer_pkt_reg: start_xfer_pkt=%0d; pkt_xfer_done_stat=%0d;"
                ,cfg_xfer_pkt_reg.start_xfer_pkt
	        ,cfg_xfer_pkt_reg.pkt_xfer_done_stat);
	   end
	   ADDR_TX_SOP_CNT: $display("RD_REG:  tx_sop_cnt=%0d; ",cnt_reg );
	   ADDR_TX_EOP_CNT: $display("RD_REG:  tx_eop_cnt=%0d; ",cnt_reg );
           ADDR_TX_PKT_CNT: $display("RD_REG:  tx_pkt_cnt=%0d; ",cnt_reg );
	   ADDR_RX_SOP_CNT: $display("RD_REG:  rx_sop_cnt=%0d; ",cnt_reg );
	   ADDR_RX_EOP_CNT: $display("RD_REG:  rx_eop_cnt=%0d; ",cnt_reg );
           ADDR_RX_PKT_CNT: $display("RD_REG:  rx_pkt_cnt=%0d; ",cnt_reg );
	   ADDR_RX_CRC_OK_CNT: $display("RD_REG:  rx_crc_ok_cnt=%0d; ",cnt_reg );
	   ADDR_RX_CRC_ERR_CNT: $display("RD_REG:  rx_crc_err_cnt=%0d; ",cnt_reg );
	   
	 endcase 

      end // if (readdatavalid)
   end // always_ff @ (posedge clk_avmm)


   always_comb begin
      cfg_mode_1_reg_0        = readdata_1;
      cfg_mode_1_reg_1        = readdata_1;
      cfg_mode_1_reg_2        = readdata_1;
      cfg_mode_1_reg_3        = readdata_1;
      cfg_start_pkt_gen_1_reg = readdata_1;
      cfg_xfer_pkt_1_reg      = readdata_1;
      cnt_1_reg               = readdata_1;     
   end
   
   always_ff @(posedge clk_avmm) begin
      if (readdatavalid_1) begin
	 readdata_1_reg <= readdata_1;
	 
	 case (address_1[9:2])
	     
	   ADDR_CFG_MODE_0: begin
	      $display("Dev_1 RD_REG: cfg_mode_reg_0: init_done=%0d; "
                 ,cfg_mode_1_reg_0.init_done );
	       
	      case (cfg_mode_1_reg_0.mode_op)
		MODE_OP_e'(MODE_PCS): $display("Dev_1 RD_REG: cfg_mode_reg_0: mode_op=MODE_PCS;");
                MODE_OP_e'(MODE_FLEXE): $display("Dev_1 RD_REG: cfg_mode_reg_0: mode_op=MODE_FLEXE; ");
                MODE_OP_e'(MODE_OTN): $display("Dev_1 RD_REG: cfg_mode_reg_0: mode_op=MODE_OTN;");
	      endcase
              case (cfg_mode_1_reg_0.mode)
		MODE_e'(MODE_10_25G) : $display("Dev_1 RD_REG: cfg_mode_reg_0: mode=MODE_10_25G;");
		MODE_e'(MODE_40_50G) : $display("Dev_1 RD_REG: cfg_mode_reg_0: mode=MODE_40_50G;");
		MODE_e'(MODE_100G) : $display("Dev_1 RD_REG: cfg_mode_reg_0: mode=MODE_100G;");
		MODE_e'(MODE_200G) : $display("Dev_1 RD_REG: cfg_mode_reg_0: mode=MODE_200G;");
		MODE_e'(MODE_400G) : $display("Dev_1 RD_REG: cfg_mode_reg_0: mode=MODE_400G;");
	      endcase
	      case (cfg_mode_1_reg_0.pkt_len_mode)
	        PKT_LEN_MODE_e'(FIX_PKT_LEN) : $display("Dev_1 RD_REG: cfg_mode_reg_0: pkt_len_mode=FIX_PKT_LEN;");
		PKT_LEN_MODE_e'(INC_PKT_LEN) : $display("Dev_1 RD_REG: cfg_mode_reg_0: pkt_len_mode=INC_PKT_LEN;");
		PKT_LEN_MODE_e'(RND_PKT_LEN) : $display("Dev_1 RD_REG: cfg_mode_reg_0: pkt_len_mode=RND_PKT_LEN;");
	      endcase
	      case (cfg_mode_1_reg_0.pat_mode)
		DAT_PAT_MODE_e'(FIX_DAT_PAT): $display("Dev_1 RD_REG: cfg_mode_reg_0: pat_mode=FIX_DAT_PAT;");
		DAT_PAT_MODE_e'(INC_DAT_PAT): $display("Dev_1 RD_REG: cfg_mode_reg_0: pat_mode=INC_DAT_PAT;");
		DAT_PAT_MODE_e'(RND_DAT_PAT): $display("Dev_1 RD_REG: cfg_mode_reg_0: pat_mode=RND_DAT_PAT;");
	      endcase
		
	          
	      $display("Dev_1 RD_REG: cfg_mode_reg_0: cont_xfer_mode=%0d; disable_am_ins=%0d;"
                 ,cfg_mode_1_reg_0.cont_xfer_mode
		 ,cfg_mode_1_reg_0.disable_am_ins
	         );

	      $display("Dev_1 RD_REG: cfg_mode_reg_0: rx2tx_lb=%0d; ipg_dly=%0d; tmii_rdy_fix_dly=%0d;"
                 ,cfg_mode_1_reg_0.rx2tx_lb
		 ,cfg_mode_1_reg_0.ipg_dly
                 ,cfg_mode_1_reg_0.tmii_rdy_fix_dly);
	   end // case: ADDR_CFG_MODE_0
	   ADDR_CFG_MODE_1: begin
	      $display("Dev_1 RD_REG: cfg_mode_reg_1: no_of_inc_bytes=%0d; ",cfg_mode_1_reg_1.no_of_inc_bytes);
	      
	      $display("Dev_1 RD_REG: cfg_mode_reg_1: fix_pattern=0x%0h; fix_pkt_len=%0d;"
                 ,cfg_mode_1_reg_1.fix_pattern
                 ,cfg_mode_1_reg_1.fix_pkt_len);
	   end
	   ADDR_CFG_MODE_2: begin
	      $display("Dev_1 RD_REG: cfg_mode_reg_2: no_of_pkt_gen=%0d; no_of_xfer_pkt=%0d;"
                ,cfg_mode_1_reg_2.no_of_pkt_gen
		,cfg_mode_1_reg_2.no_of_xfer_pkt);
	   end
	   ADDR_CFG_MODE_3: begin
	      $display("Dev_1 RD_REG: cfg_mode_reg_3: am_ins_period=%0d; am_ins_cyc=%0d;"
                ,cfg_mode_1_reg_3.am_ins_period
		,cfg_mode_1_reg_3.am_ins_cyc);
	   end
	   ADDR_CFG_START_PKT_GEN: begin
	      $display("Dev_1 RD_REG: cfg_start_pkt_gen_reg : start_pkt_gen=%0d; pkt_gen_done_stat=%0d; dyn_pkt_gen=%0d; sw_gen_pkt=%0d;"
                ,cfg_start_pkt_gen_1_reg.start_pkt_gen
		,cfg_start_pkt_gen_1_reg.pkt_gen_done_stat
                ,cfg_start_pkt_gen_1_reg.dyn_pkt_gen
                ,cfg_start_pkt_gen_1_reg.sw_gen_pkt);
	   end
	   ADDR_CFG_START_XFER_PKT: begin
	      $display("Dev_1 RD_REG:  cfg_xfer_pkt_reg: start_xfer_pkt=%0d; pkt_xfer_done_stat=%0d;"
                ,cfg_xfer_pkt_1_reg.start_xfer_pkt
		,cfg_xfer_pkt_1_reg.pkt_xfer_done_stat);
	   end
	   ADDR_TX_SOP_CNT: $display("Dev_1 RD_REG:  tx_sop_cnt=%0d; ",cnt_1_reg );
	   ADDR_TX_EOP_CNT: $display("Dev_1 RD_REG:  tx_eop_cnt=%0d; ",cnt_1_reg );
           ADDR_TX_PKT_CNT: $display("Dev_1 RD_REG:  tx_pkt_cnt=%0d; ",cnt_1_reg );
	   ADDR_RX_SOP_CNT: $display("Dev_1 RD_REG:  rx_sop_cnt=%0d; ",cnt_1_reg );
	   ADDR_RX_EOP_CNT: $display("Dev_1 RD_REG:  rx_eop_cnt=%0d; ",cnt_1_reg );
           ADDR_RX_PKT_CNT: $display("Dev_1 RD_REG:  rx_pkt_cnt=%0d; ",cnt_1_reg );
	   ADDR_RX_CRC_OK_CNT: $display("Dev_1 RD_REG:  rx_crc_ok_cnt=%0d; ",cnt_1_reg );
	   ADDR_RX_CRC_ERR_CNT: $display("Dev_1 RD_REG:  rx_crc_err_cnt=%0d; ",cnt_1_reg );
	   
	 endcase 

      end // if (readdatavalid)
   end
   
endmodule // tb
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "1IvCnct2QrVsLQsJMJ+F+xsg2QK5HwbXZruZH1MbwNWiObP6104lMsXS5X6rp9neBjc4ByRo0xqVF/9lJ8xvKRimsJAj/4q043nh8BwGoiXWBqhVbG+f4jfWJvKcDOlwltBJBPVqd/t7AOQ1R1PmOAxsGPMpfUUFZowoo3XKzfOtP1EGUiSXk4W076ljb0Fx1ZHpFCidLwVBs3/ASWjAGZW4pQzHue8FgI5MVM8g4eag7961MsSt7v6SxFtYNrIrNrRfVVbiDHOUNTx3u/8OOT86WJAEOGmhVlgSEw3QjqNGlhXvzABNjBccEu+NbqhARLdlDn2gnabkUfXOuCj3uJxU6/bhyjkh3qLrtWP2nWfX0Mk5Qrz4ksHhzHLdn6htTIbYa0eH1CsYIiLoWyRpB+/RcKKKp2vIHNtNSQjXQ676zMKxHDzJSPtB2iMJm+FvlAx3whzRiz2LkV8btHZZHp6WO1wAWkxMjqZ/gpUG+6tSxzy4tCWyfdTZLQxEKftj8LLCplec686DH50CG2m/23EhErs1vMRUguIqngEHJJpLx1WAHj7zna+0dWm/rfvIxHuFmzD55cUke+Z4Psgw42GuHYyckVhfULckrTaWRoqt1EvFsVPPBK79hOPevt+jz+7ZAd1biprHRiC328+S8mG7W+0BTKYtNSTTPWq9fqPA7FiegRS+HS3yiP7QsA/cSVXvGFfWc0MNY0cQ97p222ftfKMurcZ63g9focs9B+tU/IGuiQudgXGaRjISlBDyzTI2fV4LclfPpvOsP+XRf0XbBtz/NAWco+zQ8pF1Kz0e2mdyZAnrrf/22AcmvLC2AMMaIYWP+UMtC/vjbdVXHXTjqkx3y6nOBpURgxAaCfb1k6tSGTNrzxJNFLShnyJBh8CaH+GNgWajY4U9YcUyu1cPu53tqWJpLSMq1U6Iu3FwNNgLrvVwGT9FDpNxGOZ8+N48vjJMGJiu3jTAJxRWZvlws4/c5pLddRKaqklwKObWjr+4xWgq8EmxkQmURdwf"
`endif