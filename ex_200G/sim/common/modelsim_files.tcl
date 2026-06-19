
proc get_design_libraries {} {
  set libraries [dict create]
  dict set libraries f_tile_soft_reset_ctlr_ip_v1           1
  dict set libraries ctf_avmm1_ai_arbiter                   1
  dict set libraries ctf_avmm2_ai_arbiter                   1
  dict set libraries eth_f_hw_auto_tiles                    1
  dict set libraries altera_common_sv_packages              1
  dict set libraries altera_jtag_dc_streaming_191           1
  dict set libraries timing_adapter_1950                    1
  dict set libraries altera_avalon_sc_fifo_1932             1
  dict set libraries altera_avalon_st_bytes_to_packets_1922 1
  dict set libraries altera_avalon_st_packets_to_bytes_1922 1
  dict set libraries altera_avalon_packets_to_master_1922   1
  dict set libraries channel_adapter_1922                   1
  dict set libraries altera_reset_controller_1924           1
  dict set libraries altera_jtag_avalon_master_191          1
  dict set libraries eth_f_2020                             1
  dict set libraries ftile_adme_100                         1
  dict set libraries altera_s10_user_rst_clkgate_1949       1
  dict set libraries ex_200G                                1
  dict set libraries altera_iopll_2110                      1
  dict set libraries eth_f_sys_pll                          1
  dict set libraries eth_f_jtag_avalon                      1
  dict set libraries altera_in_system_sources_probes_1930   1
  dict set libraries probe8                                 1
  dict set libraries reset_ip                               1
  dict set libraries systemclk_f_404                        1
  dict set libraries systemclk_f_0                          1
  return $libraries
}

proc get_memory_files {QSYS_SIMDIR QUARTUS_INSTALL_DIR} {
  set memory_files [list]
  lappend memory_files "[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/nios2_smg_regfile.hex"]"
  lappend memory_files "[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/rst_ctrl_dram.hex"]"
  lappend memory_files "[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/rst_ctrl_iram.hex"]"
  lappend memory_files "[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/support_logic/eth_f_hw__z1577b_x339_y0_n0.mif"]"
  return $memory_files
}

proc get_common_design_files {QSYS_SIMDIR} {
  set design_files [dict create]
  dict set design_files "altera_common_sv_packages::eth_f_package" "-makelib altera_common_sv_packages \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_package.sv"]\"   -end"
  return $design_files
}

proc get_design_files {QSYS_SIMDIR QUARTUS_INSTALL_DIR} {
  set design_files [list]
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/maib_filters.sv"]\"   -end"                                                                      
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/f_tile_soft_reset_ctlr_ip_v1.sv"]\"   -end"                                                      
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/f_tile_soft_reset_ctlr_if_mux_v1.sv"]\"   -end"                                                  
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/intc_dec8_t1.v"]\"   -end"                                                                       
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/alt_jtagsr_adapt.v"]\"   -end"                                                                   
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/intc_lut6.v"]\"   -end"                                                                          
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/intc_mlab.v"]\"   -end"                                                                          
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/intc_mlab20_a1r1w1.v"]\"   -end"                                                                 
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/intc_sync20_m.v"]\"   -end"                                                                      
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/nios_jtagsr.v"]\"   -end"                                                                        
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/nios_nios2_smg.v"]\"   -end"                                                                     
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/nios_rst_ctrl.v"]\"   -end"                                                                      
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/altera_std_synchronizer_nocut.v"]\"   -end"                                                      
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/intc_gdr_rst_i_synchronizers.v"]\"   -end"                                                       
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/intc_gdr_rst.sv"]\"   -end"                                                                      
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/ftile_reset.sv"]\"   -end"                                                                       
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/src_ctf_avmm_maib_if.sv"]\"   -end"                                                              
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/src_ctf_avmm2_soft_logic.sv"]\"   -end"                                                          
  lappend design_files "-makelib f_tile_soft_reset_ctlr_ip_v1 \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/src_ft_avmm_32to8_bridge.sv"]\"   -end"                                                          
  lappend design_files "-makelib ctf_avmm1_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm1_ai_arbiter.sv"]\"   -end"                                                                                    
  lappend design_files "-makelib ctf_avmm1_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm1_req_gate.sv"]\"   -end"                                                                                      
  lappend design_files "-makelib ctf_avmm1_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm_act_select.sv"]\"   -end"                                                                                     
  lappend design_files "-makelib ctf_avmm1_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm1_integ_split.sv"]\"   -end"                                                                                   
  lappend design_files "-makelib ctf_avmm1_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/altera_std_synchronizer_nocut.v"]\"   -end"                                                                            
  lappend design_files "-makelib ctf_avmm2_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm2_ai_arbiter.sv"]\"   -end"                                                                                    
  lappend design_files "-makelib ctf_avmm2_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm2_req_gate.sv"]\"   -end"                                                                                      
  lappend design_files "-makelib ctf_avmm2_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm_act_select.sv"]\"   -end"                                                                                     
  lappend design_files "-makelib ctf_avmm2_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_gavmm_page_upd.sv"]\"   -end"                                                                                      
  lappend design_files "-makelib ctf_avmm2_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/ctf_avmm2_integ_split.sv"]\"   -end"                                                                                   
  lappend design_files "-makelib ctf_avmm2_ai_arbiter \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftile_avmm_arb/altera_std_synchronizer_nocut.v"]\"   -end"                                                                            
  lappend design_files "-makelib eth_f_hw_auto_tiles \"[normalize_path "$QUARTUS_INSTALL_DIR/libraries/megafunctions/ftileb_ag_v0.sv"]\"   -end"                                                                                                            
  lappend design_files "-makelib eth_f_hw_auto_tiles \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/support_logic/eth_f_hw_auto_tiles.sv"]\"   -end"                                                                                            
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_avalon_st_jtag_interface.v"]\"   -end"                                                                             
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_jtag_dc_streaming.v"]\"   -end"                                                                                    
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_jtag_sld_node.v"]\"   -end"                                                                                        
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_jtag_streaming.v"]\"   -end"                                                                                       
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_avalon_st_clock_crosser.v"]\"   -end"                                                                              
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_reset_synchronizer.v"]\"   -end"                                                                                   
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_std_synchronizer_nocut.v"]\"   -end"                                                                               
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_avalon_st_pipeline_base.v"]\"   -end"                                                                              
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_avalon_st_idle_remover.v"]\"   -end"                                                                               
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_avalon_st_idle_inserter.v"]\"   -end"                                                                              
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_dc_streaming_191/sim/altera_avalon_st_pipeline_stage.sv"]\"   -L altera_common_sv_packages -end"                                               
  lappend design_files "-makelib timing_adapter_1950 \"[normalize_path "$QSYS_SIMDIR/../timing_adapter_1950/sim/ex_200G_timing_adapter_1950_pauazdy.sv"]\"   -L altera_common_sv_packages -end"                                                             
  lappend design_files "-makelib altera_avalon_sc_fifo_1932 \"[normalize_path "$QSYS_SIMDIR/../altera_avalon_sc_fifo_1932/sim/ex_200G_altera_avalon_sc_fifo_1932_onpcouq.v"]\"   -end"                                                                      
  lappend design_files "-makelib altera_avalon_st_bytes_to_packets_1922 \"[normalize_path "$QSYS_SIMDIR/../altera_avalon_st_bytes_to_packets_1922/sim/altera_avalon_st_bytes_to_packets.v"]\"   -end"                                                       
  lappend design_files "-makelib altera_avalon_st_packets_to_bytes_1922 \"[normalize_path "$QSYS_SIMDIR/../altera_avalon_st_packets_to_bytes_1922/sim/altera_avalon_st_packets_to_bytes.v"]\"   -end"                                                       
  lappend design_files "-makelib altera_avalon_packets_to_master_1922 \"[normalize_path "$QSYS_SIMDIR/../altera_avalon_packets_to_master_1922/sim/altera_avalon_packets_to_master.v"]\"   -end"                                                             
  lappend design_files "-makelib channel_adapter_1922 \"[normalize_path "$QSYS_SIMDIR/../channel_adapter_1922/sim/ex_200G_channel_adapter_1922_rd56ufy.sv"]\"   -L altera_common_sv_packages -end"                                                          
  lappend design_files "-makelib channel_adapter_1922 \"[normalize_path "$QSYS_SIMDIR/../channel_adapter_1922/sim/ex_200G_channel_adapter_1922_5vp3d5a.sv"]\"   -L altera_common_sv_packages -end"                                                          
  lappend design_files "-makelib altera_reset_controller_1924 \"[normalize_path "$QSYS_SIMDIR/../altera_reset_controller_1924/sim/mentor/altera_reset_controller.v"]\"   -end"                                                                              
  lappend design_files "-makelib altera_reset_controller_1924 \"[normalize_path "$QSYS_SIMDIR/../altera_reset_controller_1924/sim/mentor/altera_reset_synchronizer.v"]\"   -end"                                                                            
  lappend design_files "-makelib altera_jtag_avalon_master_191 \"[normalize_path "$QSYS_SIMDIR/../altera_jtag_avalon_master_191/sim/ex_200G_altera_jtag_avalon_master_191_unfwqdy.vhd"]\"   -end"                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_jtag_int_fgt.vhd"]\"   -end"                                                                                                                            
  lappend design_files "-makelib ftile_adme_100 \"[normalize_path "$QSYS_SIMDIR/../ftile_adme_100/sim/ex_200G_ftile_adme_100_bajdfma.sv"]\"   -L altera_common_sv_packages -end"                                                                            
  lappend design_files "-makelib ftile_adme_100 \"[normalize_path "$QSYS_SIMDIR/../ftile_adme_100/sim/alt_xcvr_avmm_arb.sv"]\"   -L altera_common_sv_packages -end"                                                                                         
  lappend design_files "-makelib ftile_adme_100 \"[normalize_path "$QSYS_SIMDIR/../ftile_adme_100/sim/alt_xcvr_arbiter.sv"]\"   -L altera_common_sv_packages -end"                                                                                          
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/ex_200G_eth_f_ftile_adme_2020_qr32zay.vhd"]\"   -end"                                                                                                         
  lappend design_files "-makelib altera_s10_user_rst_clkgate_1949 \"[normalize_path "$QSYS_SIMDIR/../altera_s10_user_rst_clkgate_1949/sim/altera_s10_user_rst_clkgate.sv"]\"   -L altera_common_sv_packages -end"                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_por.vhd"]\"   -end"                                                                                                                                     
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/ex_200G_eth_f_2020_py7ttqq.sv"]\"   -L altera_common_sv_packages -end"                                                                                        
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sip_py7ttqq.sv"]\"   -L altera_common_sv_packages -end"                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_jtag_avmm_py7ttqq.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_hip_py7ttqq.sv"]\"   -L altera_common_sv_packages -end"                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_rcfg_arb.sv"]\"   -L altera_common_sv_packages -end"                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_custom_cadence_controller.sv"]\"   -L altera_common_sv_packages -end"                                                                                   
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_reset_logic.sv"]\"   -L altera_common_sv_packages -end"                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_cadence_gen.sv"]\"   -L altera_common_sv_packages -end"                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_xcvr_debug.sv"]\"   -L altera_common_sv_packages -end"                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_rx_avst_reverse.v"]\"   -end"                                                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_rx_sfc_pfc.sv"]\"   -L altera_common_sv_packages -end"                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_dp_mapping_rx.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_dp_mapping_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sop_eop_detection.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_clock_mon.sv"]\"   -L altera_common_sv_packages -end"                                                                                                   
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_soft_cwbin_counter.sv"]\"   -L altera_common_sv_packages -end"                                                                                          
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_rx_pause.sv"]\"   -L altera_common_sv_packages -end"                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_tx_avst_reverse.v"]\"   -end"                                                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_aib_mapping.sv"]\"   -L altera_common_sv_packages -end"                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_counter_based_cadence_gen.sv"]\"   -L altera_common_sv_packages -end"                                                                                   
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_pause.sv"]\"   -L altera_common_sv_packages -end"                                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_delay_reg.v"]\"   -end"                                                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sl_if_to_avalon.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sl_adapter_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sl_adapter_rx.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sl_avalon_to_if.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/intc_mlab.v"]\"   -end"                                                                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/intc_mlab6_a1r1w1.v"]\"   -end"                                                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_pointer_synchronizer.sv"]\"   -L altera_common_sv_packages -end"                                                                                        
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_accumulators.sv"]\"   -L altera_common_sv_packages -end"                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_scfifo_mlab.v"]\"   -end"                                                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/intc_sync6_m.v"]\"   -end"                                                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_40g_bridge_otn_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_40g_bridge_rx.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mlab.sv"]\"   -L altera_common_sv_packages -end"                                                                                                        
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_stats_tx100a.sv"]\"   -L altera_common_sv_packages -end"                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_data_mux_2to1_tx100a.sv"]\"   -L altera_common_sv_packages -end"                                                                                        
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ready_gen_100g_s.sv"]\"   -L altera_common_sv_packages -end"                                                                                            
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_10g_25g_adapter_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                          
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_10g_25g_adapter_rx.sv"]\"   -L altera_common_sv_packages -end"                                                                                          
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_reset_stretch_16a.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_100g_50g_adapter_rx.sv"]\"   -L altera_common_sv_packages -end"                                                                                         
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_tx_pp_rptr_gen_async.sv"]\"   -L altera_common_sv_packages -end"                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_100g_50g_adapter_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                         
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_40g_bridge_otn_rx.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_adapter_rx.sv"]\"   -L altera_common_sv_packages -end"                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_dropped_frame_count.sv"]\"   -L altera_common_sv_packages -end"                                                                                         
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_rx_pp_rptr_gen_async.sv"]\"   -L altera_common_sv_packages -end"                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_rx_pp_wptr_gen.sv"]\"   -L altera_common_sv_packages -end"                                                                                          
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_100g_avalon_to_if.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_data_rotate_8to8_tx100a.sv"]\"   -L altera_common_sv_packages -end"                                                                                     
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_rx_wptr_gen_async.sv"]\"   -L altera_common_sv_packages -end"                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_if2avst.sv"]\"   -L altera_common_sv_packages -end"                                                                                                     
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_tx_pp_data_rotate_3to4_async.sv"]\"   -L altera_common_sv_packages -end"                                                                            
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_rptr_gen_tx100a.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_preamble_filter2.sv"]\"   -L altera_common_sv_packages -end"                                                                                            
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_100g_rx_aligner.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_100g_adapter_wptr_addgen.sv"]\"   -L altera_common_sv_packages -end"                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_100g_adapter_rptr_addgen.sv"]\"   -L altera_common_sv_packages -end"                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_stats_txpp50s.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_rx_pp_data_rotate_async.sv"]\"   -L altera_common_sv_packages -end"                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_if_filter5.sv"]\"   -L altera_common_sv_packages -end"                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_adapter_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_40g_bridge_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ready_gen_100g_a.sv"]\"   -L altera_common_sv_packages -end"                                                                                            
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_100g_adapter_data_aligner_async.sv"]\"   -L altera_common_sv_packages -end"                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_rx_rptr_gen_async.sv"]\"   -L altera_common_sv_packages -end"                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_rx_pp_block_shifter.sv"]\"   -L altera_common_sv_packages -end"                                                                                     
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_50g_avst2if_pp.sv"]\"   -L altera_common_sv_packages -end"                                                                                              
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_dcfifo_mlab.sv"]\"   -L altera_common_sv_packages -end"                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_wptr_gen_tx100a.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_undersized_frame_csr.sv"]\"   -L altera_common_sv_packages -end"                                                                                        
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_word_delay_mlab.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_rx_deskew.sv"]\"   -L altera_common_sv_packages -end"                                                                                                   
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_tx_deskew.sv"]\"   -L altera_common_sv_packages -end"                                                                                                   
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_alt_xcvr_arbiter.sv"]\"   -L altera_common_sv_packages -end"                                                                                            
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_avmm_csr.sv"]\"   -L altera_common_sv_packages -end"                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/bb_avmm.v"]\"   -end"                                                                                                                                         
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ptp_csr_reg.v"]\"   -end"                                                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_csr.sv"]\"   -L altera_common_sv_packages -end"                                                                                                         
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ctfb_avmm1_soft_logic.sv"]\"   -L altera_common_sv_packages -end"                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ctfb_avmm_maib_if.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_base_sip_csr.v"]\"   -end"                                                                                                                              
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ptp_csr.sv"]\"   -L altera_common_sv_packages -end"                                                                                                     
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_alt_xcvr_avmm_arb.sv"]\"   -L altera_common_sv_packages -end"                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ft_avmm_32to8_bridge.sv"]\"   -L altera_common_sv_packages -end"                                                                                        
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ptp_csr_clock_crosser.v"]\"   -end"                                                                                                                     
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_rf_lf_logic.sv"]\"   -L altera_common_sv_packages -end"                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_avmm2.sv"]\"   -L altera_common_sv_packages -end"                                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ctfb_avmm2_soft_logic.sv"]\"   -L altera_common_sv_packages -end"                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_400g_lfrf_logic.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_alt_xcvr_resync_etile.sv"]\"   -L altera_common_sv_packages -end"                                                                                       
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_multibit_sync.v"]\"   -end"                                                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_lut6.v"]\"   -end"                                                                                                                                      
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc5h07t1.v"]\"   -end"                                                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_and3t0.v"]\"   -end"                                                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc5h1ft1.v"]\"   -end"                                                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_reverse_bytes.v"]\"   -end"                                                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux2w1t0s1.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_fmon8.v"]\"   -end"                                                                                                                                     
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_altera_std_synchronizer_nocut.v"]\"   -end"                                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc5h18t1.v"]\"   -end"                                                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_metronome320000.v"]\"   -end"                                                                                                                           
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc5h1bt1.v"]\"   -end"                                                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux8w1t2s1.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc19h4e1fbt2.v"]\"   -end"                                                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ripple16.v"]\"   -end"                                                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_reverse_bits.v"]\"   -end"                                                                                                                              
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux2w1t0s2.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc4h9t1.v"]\"   -end"                                                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_cnt6.v"]\"   -end"                                                                                                                                      
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_reverse_3bits.v"]\"   -end"                                                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_metronome32000.v"]\"   -end"                                                                                                                            
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_reverse_2bits.v"]\"   -end"                                                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_data_sync.sv"]\"   -L altera_common_sv_packages -end"                                                                                                   
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux2w1t0s0.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_and3t1.v"]\"   -end"                                                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc5h0ft1.v"]\"   -end"                                                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_dual_port_sram.sv"]\"   -L altera_common_sv_packages -end"                                                                                              
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eqc15h7cfbt2.v"]\"   -end"                                                                                                                              
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux4w1t0s0.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_and4t0.v"]\"   -end"                                                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux4w1t0s1.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sync1r1.v"]\"   -end"                                                                                                                                   
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_xcvr_resync_std.sv"]\"   -L altera_common_sv_packages -end"                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_reset_synchronizer.v"]\"   -end"                                                                                                                        
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_and4t1.v"]\"   -end"                                                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux2w1t1s2.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_mux4w1t1s1.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_packing_rearr.sv"]\"   -L altera_common_sv_packages -end"                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_packing_tx.sv"]\"   -L altera_common_sv_packages -end"                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_neq_5_ena.v"]\"   -end"                                                                                                                                 
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_ccc_w_fifo.v"]\"   -end"                                                                                                                                
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_sync_regs_aclr_m2.v"]\"   -end"                                                                                                                         
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_gray_to_bin_5.v"]\"   -end"                                                                                                                             
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_gray_cntr_5_sl.v"]\"   -end"                                                                                                                            
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_gray_cntr_3.v"]\"   -end"                                                                                                                               
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_fmmlab.v"]\"   -end"                                                                                                                                    
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_eq_5_ena.v"]\"   -end"                                                                                                                                  
  lappend design_files "-makelib eth_f_2020 \"[normalize_path "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_wys_lut.v"]\"   -end"                                                                                                                                   
  lappend design_files "-makelib ex_200G \"[normalize_path "$QSYS_SIMDIR/ex_200G.vhd"]\"   -end"                                                                                                                                                            
  lappend design_files "-makelib altera_iopll_2110 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_sys_pll/altera_iopll_2110/sim/eth_f_sys_pll_altera_iopll_2110_chq6rfi.vo"]\"   -end"                                             
  lappend design_files "-makelib eth_f_sys_pll \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_sys_pll/sim/eth_f_sys_pll.vhd"]\"   -end"                                                                                            
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_avalon_st_jtag_interface.v"]\"   -end"                            
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_jtag_dc_streaming.v"]\"   -end"                                   
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_jtag_sld_node.v"]\"   -end"                                       
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_jtag_streaming.v"]\"   -end"                                      
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_avalon_st_clock_crosser.v"]\"   -end"                             
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_reset_synchronizer.v"]\"   -end"                                  
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_std_synchronizer_nocut.v"]\"   -end"                              
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_avalon_st_pipeline_base.v"]\"   -end"                             
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_avalon_st_idle_remover.v"]\"   -end"                              
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_avalon_st_idle_inserter.v"]\"   -end"                             
  lappend design_files "-makelib altera_jtag_dc_streaming_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_dc_streaming_191/sim/altera_avalon_st_pipeline_stage.sv"]\"   -end"                           
  lappend design_files "-makelib timing_adapter_1950 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/timing_adapter_1950/sim/eth_f_jtag_avalon_timing_adapter_1950_pauazdy.sv"]\"   -end"                               
  lappend design_files "-makelib altera_avalon_sc_fifo_1932 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_avalon_sc_fifo_1932/sim/eth_f_jtag_avalon_altera_avalon_sc_fifo_1932_onpcouq.v"]\"   -end"           
  lappend design_files "-makelib altera_avalon_st_bytes_to_packets_1922 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_avalon_st_bytes_to_packets_1922/sim/altera_avalon_st_bytes_to_packets.v"]\"   -end"      
  lappend design_files "-makelib altera_avalon_st_packets_to_bytes_1922 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_avalon_st_packets_to_bytes_1922/sim/altera_avalon_st_packets_to_bytes.v"]\"   -end"      
  lappend design_files "-makelib altera_avalon_packets_to_master_1922 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_avalon_packets_to_master_1922/sim/altera_avalon_packets_to_master.v"]\"   -end"            
  lappend design_files "-makelib channel_adapter_1922 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/channel_adapter_1922/sim/eth_f_jtag_avalon_channel_adapter_1922_rd56ufy.sv"]\"   -end"                            
  lappend design_files "-makelib channel_adapter_1922 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/channel_adapter_1922/sim/eth_f_jtag_avalon_channel_adapter_1922_5vp3d5a.sv"]\"   -end"                            
  lappend design_files "-makelib altera_reset_controller_1924 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_reset_controller_1924/sim/mentor/altera_reset_controller.v"]\"   -end"                             
  lappend design_files "-makelib altera_reset_controller_1924 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_reset_controller_1924/sim/mentor/altera_reset_synchronizer.v"]\"   -end"                           
  lappend design_files "-makelib altera_jtag_avalon_master_191 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/altera_jtag_avalon_master_191/sim/eth_f_jtag_avalon_altera_jtag_avalon_master_191_unfwqdy.vhd"]\"   -end"
  lappend design_files "-makelib eth_f_jtag_avalon \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/eth_f_jtag_avalon/sim/eth_f_jtag_avalon.vhd"]\"   -end"                                                                                
  lappend design_files "-makelib altera_in_system_sources_probes_1930 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/probe8/altera_in_system_sources_probes_1930/sim/altsource_probe.vhd"]\"   -end"                                     
  lappend design_files "-makelib probe8 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/probe8/sim/probe8.vhd"]\"   -end"                                                                                                                 
  lappend design_files "-makelib altera_s10_user_rst_clkgate_1949 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/reset_ip/altera_s10_user_rst_clkgate_1949/sim/altera_s10_user_rst_clkgate.sv"]\"   -end"                                
  lappend design_files "-makelib reset_ip \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/reset_ip/sim/reset_ip.vhd"]\"   -end"                                                                                                           
  lappend design_files "-makelib systemclk_f_404 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/systemclk_f_0/systemclk_f_404/sim/ft_avmm_32to8_bridge.sv"]\"   -end"                                                                    
  lappend design_files "-makelib systemclk_f_404 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/systemclk_f_0/systemclk_f_404/sim/syspll_f_alt_xcvr_resync_std.v"]\"   -end"                                                             
  lappend design_files "-makelib systemclk_f_404 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/systemclk_f_0/systemclk_f_404/sim/syspll_f_altera_std_synchronizer_nocut.v"]\"   -end"                                                   
  lappend design_files "-makelib systemclk_f_404 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/systemclk_f_0/systemclk_f_404/sim/systemclk_f_0_systemclk_f_404_prlljuy.sv"]\"   -end"                                                   
  lappend design_files "-makelib systemclk_f_0 \"[normalize_path "$QSYS_SIMDIR/../../hardware_test_design/common/systemclk_f_0/sim/systemclk_f_0.vhd"]\"   -end"                                                                                            
  return $design_files
}

proc get_non_duplicate_elab_option {ELAB_OPTIONS NEW_ELAB_OPTION} {
  set IS_DUPLICATE [string first $NEW_ELAB_OPTION $ELAB_OPTIONS]
  if {$IS_DUPLICATE == -1} {
    return $NEW_ELAB_OPTION
  } else {
    return ""
  }
}


proc get_elab_options {SIMULATOR_TOOL_BITNESS} {
  set ELAB_OPTIONS ""
  if ![ string match "bit_64" $SIMULATOR_TOOL_BITNESS ] {
  } else {
    append ELAB_OPTIONS {  -voptargs=+acc -voptargs=-noprotectopt -suppress 7063\,7061\,3009\,3053\,12003\,8630\,12023\,8604\,3839\,7033 -nocvg}
    append ELAB_OPTIONS {  -voptargs=-noprotectopt -suppress 7063\,7061\,3009\,3053\,12003\,8630\,12023\,8604\,3839\,7033 -nocvg}
  }
  append ELAB_OPTIONS { -t fs}
  return $ELAB_OPTIONS
}


proc get_sim_options {SIMULATOR_TOOL_BITNESS} {
  set SIM_OPTIONS ""
  if ![ string match "bit_64" $SIMULATOR_TOOL_BITNESS ] {
  } else {
  }
  return $SIM_OPTIONS
}


proc get_env_variables {SIMULATOR_TOOL_BITNESS} {
  set ENV_VARIABLES [dict create]
  set LD_LIBRARY_PATH [dict create]
  dict set ENV_VARIABLES "LD_LIBRARY_PATH" $LD_LIBRARY_PATH
  if ![ string match "bit_64" $SIMULATOR_TOOL_BITNESS ] {
  } else {
  }
  return $ENV_VARIABLES
}


proc normalize_path {FILEPATH} {
    if {[catch { package require fileutil } err]} { 
        return $FILEPATH 
    } 
    set path [fileutil::lexnormalize [file join [pwd] $FILEPATH]]  
    if {[file pathtype $FILEPATH] eq "relative"} { 
        set path [fileutil::relative [pwd] $path] 
    } 
    return $path 
} 
proc get_dpi_libraries {QSYS_SIMDIR} {
  set libraries [dict create]
  
  return $libraries
}

