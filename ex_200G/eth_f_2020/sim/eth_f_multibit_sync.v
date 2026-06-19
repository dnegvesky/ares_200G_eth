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


`timescale 1 ps / 1 ps
// baeckler - 01-20-2010
// weak meta hardening intended for low toggle rate / low priority status signals

module eth_f_multibit_sync #(
	parameter WIDTH = 32
)(
	input clk,
	input reset_n,
	input [WIDTH-1:0] din,
	output [WIDTH-1:0] dout
);

generate
genvar i;
for (i=0; i<WIDTH; i=i+1)
begin : sync
           eth_f_altera_std_synchronizer_nocut #(
                .depth(3),
                .rst_value({WIDTH{1'b0}})
            )  synchronizer_nocut_inst  (
                .clk(clk),
                .reset_n(reset_n),
                .din(din[i]),
                .dout(dout[i])
            );
end
endgenerate

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "RmGb0e+030VhbZlsbrcW+Ikg295telKQbfE1Qft2I2P04FYv59uS/XUwXZnSbAqGVIdmfgR9Z2WTpMoIrNIDdPqFePMv9zX0qNl4m+YeweTcsXfh+hbpG5ADKSJQCRgRchxTLbo0GfVztRqATEHRkkk6C/2Zyd76ftzdzRC3swJrZ6WR9Egl0L2Fm0eX1RgRZrJFTZlhV/h9v1OswekvXY5u+LURPWvZBEkzJonjMqy/GuY/zzEME/H05F/2owJNmVKlA65ruYxdGRwPcH6m9fy/dUWRJrUbOAWsdX5Bbsusw01B/6AFe07rpjytx7fEn7yJr6oJmzgTzPrVr00YD6eVpOCRB3a+Ak3U3FqLnfDTEUgA3Kaw6RjHoSdgT8/vGrrJjxwstSoFcR8uKjO45VntgVYyVrE13D4Z1RmfAbeWQ6yUu2NhFgHUqvAa5WkjsC4jFGAFX+E4XJF5BRWDp190Kv/AqsxfBLWk2k1Dg7bYO+50WXko76XHMFpWrlmMY1eBpFvMEr10s0pd2eiCRKKtZ1+GQG8B99E4gkpkq256I5Ty9xgEVKw0tGk0yUWHW6sImZ6Pu9LI+N+vjEjw+EfrB/49cUPBbrt+HoZ2MHxmmIqjY3cyzgrJMLbjlRCV895C0d03yLhEfsP5ZLPXo6+SobtTTjX6uIZTTMMhKeHtVGkCsr4W5r7ceMlRdlWNSAe7XeE3fTgo4fEW2vBT035QuDyv8LCHmp3sw/RmYMbmwOiZqdZh856DFSdoZS3pV17qO5W7M/jUnePArCmRhBe4fYX86Zn+IbkMV1Fd6RqxjKfZiYN5ucneIFe+53p0j8faUpcGmVOPDirj8RNfj18eyfhrjy2VO9sy39YB10JpDP7Bmm5ao/yGsy7F/VVOz0GnyF4nmh7EbNp1VJ8o/v/iFhzs6hoptsrcUXDY4DRB828gm2Ox/h3NrJxsi2RNC8a7coYQQrG/xO3jG1cOhJ6MJh+lXL4QyvoW80J6Xr9zTeLn1VRdnYJRhfRlh3YN"
`endif