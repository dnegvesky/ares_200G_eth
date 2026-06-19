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


## ===================================================== 
## 	Top level register map: Base Addresses
## ===================================================== 

## ================================================================== 
## 	Ethernet registers MAC(Tx and Rx)
## ================================================================== 
##
set  ADDR_RXMAC_TFLCFG 0x00
set  ADDR_RXMAC_SZECFG 0x01
set  ADDR_RXMAC_CRCCFG 0x02
set  ADDR_RXMAC_LNKFLT 0x03

proc chkmac_rx_maxframe_length {{device 0}} {
    global BASE_RXMAC
    global ADDR_RXMAC_TFLCFG
    global ADDR_RXMAC_SZECFG
    global ADDR_RXMAC_CRCCFG
    global ADDR_RXMAC_LNKFLT
    global BASE_NDEVICE
    puts "Accessing Mac Frame Length register in Rx MAC"; reg_read  [expr ($BASE_NDEVICE * $device) + $BASE_RXMAC ] $ADDR_RXMAC_SZECFG
    puts "Modifying Mac Frame Length register in Rx MAC"; reg_write [expr ($BASE_NDEVICE * $device) + $BASE_RXMAC ] $ADDR_RXMAC_SZECFG 0x1550
    puts "Verifying Mac Frame Length register in Rx MAC"; reg_read  [expr ($BASE_NDEVICE * $device) + $BASE_RXMAC ] $ADDR_RXMAC_SZECFG
}
