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


# =====================================================
#     Top level register map: Base Addresses
# =====================================================
#    word address to byte address translations should
#    happen inside the basic.tcl defining write & read
# ______________________________________________________

########## GDR F-Tile ###########
set CLIENT_BASE  $BASE_PacketClient
# =====================================================
#     Ethernet registers (MAC + PHY)
# =====================================================

set REG_TEMP_SENSE     0x0006
# =====================================================
#     test utilities
# =====================================================

set log 0

proc client_init {LOG} {
    global log
    set log $LOG
}

proc check_e_temp {} {
    global CLIENT_BASE
    global REG_TEMP_SENSE
    global rdata
    global log
    set rdata [reg_read $CLIENT_BASE $REG_TEMP_SENSE]
    return $rdata
}


########## GDR F-Tile ###########
proc stop_pkt_gen {{ip_inst_base_addr 0}} {
    global CLIENT_BASE
    global CLIENT_INT_GUI
    global rdata
    global wdata
    global log

    set int_addr [format 0x%X [expr $ip_inst_base_addr + $CLIENT_BASE]]

    if {$CLIENT_INT_GUI == 0 || $CLIENT_INT_GUI == 1} {
	reg_write $int_addr 0x00 0x0
    } elseif {$CLIENT_INT_GUI == 2 || $CLIENT_INT_GUI == 3 || $CLIENT_INT_GUI == 4} {
	reg_write $int_addr 0x10 0x0
    }   
}

proc client_rom {} {
    global CLIENT_BASE
    global log
    global rdata
    global wdata
    reg_write $CLIENT_BASE 0x10 0x2
}

proc client_loop {} {
    global CLIENT_BASE
    reg_write $CLIENT_BASE 0x10 0xf
}

########## GDR F-Tile ###########
proc start_pkt_gen {{ip_inst_base_addr 0}} {
    global CLIENT_BASE
    global CLIENT_INT_GUI
    global log
    global rdata
    global wdata

    set int_addr [format 0x%X [expr $ip_inst_base_addr + $CLIENT_BASE]]

    if {$CLIENT_INT_GUI == 0 || $CLIENT_INT_GUI == 1} {
	reg_write $int_addr 0x00 0x1
    } elseif {$CLIENT_INT_GUI == 2 || $CLIENT_INT_GUI == 3 || $CLIENT_INT_GUI == 4} {
	reg_write $int_addr 0x10 0x1
    }   
}

proc client_reset {} {
    global CLIENT_BASE

    reg_write $CLIENT_BASE 0x16 1
    after 100
    reg_write $CLIENT_BASE 0x16 0
}

proc start_random_pkt_gen { {gap 1} } {
    global CLIENT_BASE
    global log
    global rdata
    global wdata
    if {$gap == 1} {
        #start packet gen, random mode, no gap
        reg_write $CLIENT_BASE 0x10 0x85 
    } elseif {$gap == 0} {
        reg_write $CLIENT_BASE 0x10 0x5
    }
}

proc init_packet_rom {speed ip_inst_base_addr} {
    global CLIENT_BASE
    global CLIENT_INT_GUI

    if {$CLIENT_INT_GUI == 0} {
        if {$speed eq "10G" || $speed eq "25G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 007F
        } elseif {$speed eq "40G" || $speed eq "50G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 004A
        } elseif {$speed eq "100G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 002D
        } elseif {$speed eq "200G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 001F
        } elseif {$speed eq "400G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 0017
        }
	set int_addr [format 0x%X [expr $ip_inst_base_addr + $CLIENT_BASE]]
	set wrdata "0x$init_rom_end_addr$init_rom_start_addr"
    	reg_write $int_addr 0x08 $wrdata
    } elseif {$CLIENT_INT_GUI == 1} {
        if {$speed eq "10G" || $speed eq "25G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 007F
        } elseif {$speed eq "40G" || $speed eq "50G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 003F
        } elseif {$speed eq "100G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 000F
        }
	set int_addr [format 0x%X [expr $ip_inst_base_addr + $CLIENT_BASE]]
	set wrdata "0x$init_rom_end_addr$init_rom_start_addr"
    	reg_write $int_addr 0x08 $wrdata
    }   
}


proc chk_pkt_counters {{ip_inst_base_addr 0}} {
    global CLIENT_BASE
    
    set int_addr [format 0x%X [expr $ip_inst_base_addr + $CLIENT_BASE]]

    puts "Tx Start Packet Counter :[expr [reg_read $int_addr 0x18 ]]"
    puts "Tx End Packet Counter   :[expr [reg_read $int_addr 0x20 ]]"
    puts "Rx Start Packet Counter :[expr [reg_read $int_addr 0x30 ]]"
    puts "Rx End Packet Counter   :[expr [reg_read $int_addr 0x38 ]]"
    puts "Rx Error Counter        :[expr [reg_read $int_addr 0x50 ]]"
}


proc clear_pkt_counters {{ip_inst_base_addr 0}} {
    global CLIENT_BASE
    
    set int_addr [format 0x%X [expr $ip_inst_base_addr + $CLIENT_BASE]]

    reg_write $int_addr 0x58 0x1
    reg_write $int_addr 0x58 0x0
}


proc ptp_init_packet_rom {speed ip_inst_base_addr} {
    global CLIENT_BASE
    global CLIENT_INT_GUI

    if {$CLIENT_INT_GUI == 0} {
        if {$speed eq "10G" || $speed eq "25G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 00FF
        } elseif {$speed eq "50G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 007F
        } elseif {$speed eq "100G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 003F
        } elseif {$speed eq "200G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 001F
        } elseif {$speed eq "400G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 001F
        }
    } else {
        if {$speed eq "10G" || $speed eq "25G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 00FF
        } elseif {$speed eq "50G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 007F
        } elseif {$speed eq "100G"} {
            set init_rom_start_addr 0000
            set init_rom_end_addr 001F
        }
    }

    set int_addr [format 0x%X [expr $ip_inst_base_addr + $CLIENT_BASE]]
    set wrdata "0x$init_rom_end_addr$init_rom_start_addr"
    reg_write $int_addr 0x08 $wrdata

}

proc start_incr_pkt_gen { {start 64} {end 9600} {number 100} {stop_mode 0} {gap 1}} {
    global CLIENT_BASE
    global log
    global rdata
    global wdata
    # set start and end packet sizes
    set value [format 0x%X [expr ($end << 16) + $start]]
    reg_write $CLIENT_BASE 0x8 $value

    # set number of packets to send
    if {$stop_mode == 1} {
        set number [format 0x%X $number]
        reg_write $CLIENT_BASE 0x9 $number

        if {$gap == 1} {
            # start packet gen without gap
            reg_write $CLIENT_BASE 0x10 0xE5
        } else {
            # start packet gen with gap
            reg_write $CLIENT_BASE 0x10 0x65
        }
    } elseif {$stop_mode == 0} { 
        # manual stopping mode
        if {$gap == 1} {
            # start packet gen without gap
            reg_write $CLIENT_BASE 0x10 0xA5
        } else {
            # start packet gen with gap
            reg_write $CLIENT_BASE 0x10 0x25
        }
    }

}


proc start_fixed_pkt_gen { {size 64} {number 100} {stop_mode 0} {gap 1}} {
    global CLIENT_BASE
    global log
    global rdata
    global wdata
    # set start and end packet sizes
    set size [format 0x%X $size]
    reg_write $CLIENT_BASE 0x8 $size

    # set number of packets to send
    if {stop_mode == 1} {
        set number [format 0x%X $number]
        reg_write $CLIENT_BASE 0x9 $number

        if {$gap == 1} {
            # start packet gen without gap
            reg_write $CLIENT_BASE 0x10 0xD5
        } else {
            # start packet gen with gap
            reg_write $CLIENT_BASE 0x10 0x55
        }
    } elseif {stop_mode == 0} {
        if {$gap == 1} {
            # start packet gen without gap
            reg_write $CLIENT_BASE 0x10 0x95
        } else {
            # start packet gen with gap
            reg_write $CLIENT_BASE 0x10 0x15
        }
    }

}
