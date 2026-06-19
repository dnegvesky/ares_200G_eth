# 200G Ethernet Example Design for reflex ces Agilex 7 Ares SOM 

## Overview

This repository contains a Quartus example design for **200GBASE-SR4** (4x56G PAM4) Ethernet using the F-Tile Ethernet Hard IP.  It can be used on either the 1.2M LE or the 2.7M LE SOM.  Pre-compiled .sof files are available for both SOM versions in the /output_files directory if you don't want to compile the full design.

The design was generated from the IP Parameter Editor for the **F-Tile Ethernet Hard IP** in Quartus 26.1, using the **Generate Example Design...** option.  An IOPLL with 125 MHz output was added to support the reconfig clock.  QSFP control signals (`qsfp_lowpwr` and `qsfp_rstn`) are driven to proper states at the top level.

---

### Non-default IP Settings Applied

- Ethernet mode set to **200GE-4**
- FEC mode set to **IEEE 802.3 RS(544,514) (CL 119)**
- Enabled **32-bit soft CWBIN counters**
- Enabled **debug endpoints** for full support of Transceiver Toolkit (TTK) and Ethernet Toolkit
- Modified default TX Equalization settings:
  - `pre tap 2 = 1`, `pre tap 1 = 10`, `main tap = 55`, `post tap = 5`
- Reconfig clock set to **125 MHz**

---

### Usage

1. Modify /hardware_test_design/eth_f_hw.qsf to choose the correct device (default is 1.2M LE, or choose 2.7M LE FPGA).
2. Open the project /hardware_test_design/eth_f_hw.qpf in Quartus Prime Pro v26.1.
3. Compile the design to generate the .sof file.
4. Program the board (SOM should be plugged into reflex ces Ares Carrier Board with QSFP56 loopback module plugged into QSFP connector on carrier).
5. Use **Ethernet Toolkit** or **Transceiver Toolkit** for validation.
