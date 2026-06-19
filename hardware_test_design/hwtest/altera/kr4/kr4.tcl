# (C) 2001-2026 Altera Corporation. All rights reserved.
# Your use of Altera Corporation's design tools, logic functions and other 
# software and tools, and its AMPP partner logic functions, and any output 
# files from any of the foregoing (including device programming or simulation 
# files), and any associated documentation or information are expressly subject 
# to the terms and conditions of the Altera Program License Subscription 
# Agreement, Altera IP License Agreement, or other applicable 
# license agreement, including, without limitation, that your use is for the 
# sole purpose of programming logic devices manufactured by Altera and sold by 
# Altera or its authorized distributors.  Please refer to the applicable 
# agreement for further details.


# (C) 2001-2019 Intel Corporation. All rights reserved.
# Your use of Intel Corporation's design tools, logic functions and other 
# software and tools, and its AMPP partner logic functions, and any output 
# files from any of the foregoing (including device programming or simulation 
# files), and any associated documentation or information are expressly subject 
# to the terms and conditions of the Intel Program License Subscription 
# Agreement, Intel FPGA IP License Agreement, or other applicable 
# license agreement, including, without limitation, that your use is for the 
# sole purpose of programming logic devices manufactured by Intel and sold by 
# Intel or its authorized distributors.  Please refer to the applicable 
# agreement for further details.


set ver 0.2s10c3
 
 set ADDR_KR4_BASECTRL    0x2c0
 set ADDR_KR4_BASESTAT    0x2c4
 set ADDR_KR4_ANCTRL      0x300
 set ADDR_KR4_ANSTAT      0x308
 set ADDR_KR4_ANOVRD      0x330
 set ADDR_KR4_LTCTRL      0x340
 set ADDR_KR4_LTCTL2      0x344
 set ADDR_KR4_LTSTAT      0x348
 set ADDR_KR4_DEBUG       0x3c0


proc Get_value_in_variable {uservar} {
    global $uservar
    set userval [set $uservar]
    return $userval
}

proc kr_nonce {} {
  global BASE_KR4
  global ADDR_KR4_ANCTRL
  for {set inst_num 0} {$inst_num < $::INSTANCE_NUM} {incr inst_num} {
        # obtain ip inst base addr offset
        set anlt_base_addr [format 0x%X [expr $inst_num << 10]]
  set reg [reg_read   [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_ANCTRL]
  reg_write [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_ANCTRL [expr $reg | 0x80]
  set reg [reg_read   [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_ANCTRL]
  puts "AN CFG1 Register Value:$reg"
}
}

proc kr_read_fsm {} {
  global BASE_KR4
  global ADDR_KR4_DEBUG
  global ADDR_KR4_ANSTAT
  global ADDR_KR4_LTSTAT
  for {set inst_num 0} {$inst_num < $::INSTANCE_NUM} {incr inst_num} {
        # obtain ip inst base addr offset
  set anlt_base_addr [format 0x%X [expr $inst_num << 10]]
  set reg [reg_read   [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_DEBUG]
  puts "FSM:$reg"
  set anlt_base_addr [format 0x%X [expr $inst_num << 10]]
  set reg [reg_read   [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_ANSTAT]
  puts "AN STAT:$reg"
  set anlt_base_addr [format 0x%X [expr $inst_num << 10]]
  set reg [reg_read   [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_LTSTAT]
  puts "LT STAT:$reg"
}
}
proc kr_restart {} {
  global BASE_KR4
  global ADDR_KR4_BASECTRL
  for {set inst_num 0} {$inst_num < $::INSTANCE_NUM} {incr inst_num} {
        # obtain ip inst base addr offset
        set anlt_base_addr [format 0x%X [expr $inst_num << 10]]
  set reg [reg_read   [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_BASECTRL]
  reg_write [expr $anlt_base_addr+$BASE_KR4] $ADDR_KR4_BASECTRL [expr $reg | 0x1]
  puts "FSM:$reg"
}
}

proc kr_pause {} {
  global BASE_KR4
  global ADDR_KR4_BASECTRL
  global ADDR_KR4_BASESTAT
  set reg [reg_read   $BASE_KR4 $ADDR_KR4_BASECTRL]
  reg_write $BASE_KR4 $ADDR_KR4_BASECTRL [expr $reg | 0x80000000]
  #bail if register write didn't work (probably no AN/LT in design, or in reset)
  if {!([reg_read   $BASE_KR4 $ADDR_KR4_BASECTRL] & 0x80000000)} {return}
  #otherwise, wait for acknowledge
  while {!([reg_read $BASE_KR4 $ADDR_KR4_BASESTAT] & 0x80000000)} {}
}

proc kr_unpause {} {
  global BASE_KR4
  global ADDR_KR4_BASECTRL
  global ADDR_KR4_BASESTAT
  set reg [reg_read   $BASE_KR4 $ADDR_KR4_BASECTRL]
  reg_write $BASE_KR4 $ADDR_KR4_BASECTRL [expr $reg & 0x7FFFFFFF]
  while {[reg_read $BASE_KR4 $ADDR_KR4_BASESTAT] & 0x80000000} {}
}

proc an_disable {} {
  global BASE_KR4
  global ADDR_KR4_ANCTRL
  
  set an_c0 [reg_read    $BASE_KR4 $ADDR_KR4_ANCTRL]
  set an_c0 [expr $an_c0 & 0xFFFFFFFE]
  reg_write   $BASE_KR4 $ADDR_KR4_ANCTRL $an_c0
}

proc an_enable {} {
  global BASE_KR4
  global ADDR_KR4_ANCTRL
  
  set an_c0 [reg_read    $BASE_KR4 $ADDR_KR4_ANCTRL]
  set an_c0 [expr $an_c0 | 0x1]
  reg_write   $BASE_KR4 $ADDR_KR4_ANCTRL $an_c0
}
