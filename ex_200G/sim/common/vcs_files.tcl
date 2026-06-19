
proc get_memory_files {QSYS_SIMDIR QUARTUS_INSTALL_DIR} {
  set memory_files [list]
  lappend memory_files "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/nios2_smg_regfile.hex"
  lappend memory_files "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/rst_ctrl_dram.hex"
  lappend memory_files "$QUARTUS_INSTALL_DIR/libraries/megafunctions/f_tile_soft_reset_ctlr_ip_v1/rst_ctrl_iram.hex"
  lappend memory_files "$QSYS_SIMDIR/../../hardware_test_design/support_logic/eth_f_hw__z1577b_x339_y0_n0.mif"
  return $memory_files
}

proc get_common_design_files {QSYS_SIMDIR} {
  set design_files [dict create]
  dict set design_files "altera_common_sv_packages::eth_f_package" "$QSYS_SIMDIR/../eth_f_2020/sim/eth_f_package.sv"
  return $design_files
}

proc get_design_files {QSYS_SIMDIR $QUARTUS_INSTALL_DIR} {
  set design_files [dict create]
  error "Skipping VCS script generation since VHDL file $QSYS_SIMDIR/../altera_jtag_avalon_master_191/sim/ex_200G_altera_jtag_avalon_master_191_unfwqdy.vhd is required for simulation"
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
    append ELAB_OPTIONS { $QUARTUS_INSTALL_DIR/eda/sim_lib/quartus_dpi.c -debug_access+f +define+QUARTUS_ENABLE_DPI_FORCE}
  }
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


proc get_dpi_libraries {QSYS_SIMDIR} {
  set libraries [dict create]
  
  return $libraries
}

