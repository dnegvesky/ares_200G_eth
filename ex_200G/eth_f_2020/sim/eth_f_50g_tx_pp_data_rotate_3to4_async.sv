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
module eth_f_50g_tx_pp_data_rotate_3to4_async #(
    parameter WIDTH = 8
) (
    input   logic                       i_clk,
    input   logic   [1:0]               i_rotation,
    input   wire    [0:2][WIDTH-1:0]    i_data,
    output  logic   [0:3][WIDTH-1:0]    o_data
);
    localparam BLANK = {WIDTH{1'b0}};

    always_ff @(posedge i_clk) begin
        case (i_rotation)
            2'd0 : o_data <= {i_data[0], i_data[1], i_data[2], BLANK    };
            2'd1 : o_data <= {BLANK,     i_data[0], i_data[1], i_data[2]};
            2'd2 : o_data <= {i_data[2], BLANK,     i_data[0], i_data[1]};
            2'd3 : o_data <= {i_data[1], i_data[2], BLANK,     i_data[0]};
        endcase
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fnZO9gvmhci8ZMMgtY4+aUTKcu2aAM9VMgV36vaMWguj4URlIlX7IWX3TKsmBYww5yYV4Wux9pHE6kjL3HpkJLXLtYKupiBsLU6UxG7twS5Hhs4PIccTuLBhB8oww1x/i1c9etphwOq6sAlo217hIlBuruUQI/WD7KrkQbYntU+junWTejwTJvM9LAfTl6+rw83sIF53tL5Ej+i8idvJR5C/gqq+GJ95dBXbGq7WNi4AMqNYl0jfiJD3NZWdh2UZ1bf8upivbr+AxUnAKhXyOpkG7UisLU3glZcH3wgbCBgtsj1a/Yq3B7hx8wi4j2KLik2UqPutXGj8Sfr/xFRR6bMgs+nHpgifsqRP8AE2vh0pGMIb2MVnzOQa/yo6jhQUWddyZ4zg3wHb5m1Cy2+tjvqxxXvq5UagU/aZgqyxhLJvs6Poc1SuuqNxNsYz//pB3u4YO/OfRLtwqwzxik0HEEGtJXIcTBOhabZOGO0RysCyh8yW/2BLNcoh9Dh3GHrUn4uuw3h+yLMCl/KS4DU+FfIOVQQhRSOv+eKZwFILzHgkwr9LVkGHAjVOhTz5kyuRz2B1FQeR32D7IODO241kbqYnGHpgcZ8tiEgqF0tHRwGvAVGzkYJVrshZ/CqWRjitKLRMjovsnqqzvhMzl+VIjkCiqa3iySOpT/qRYyqzd1aHAu9H7cV+Pp/c5POQ6L+ulSk9o9/Tw7MUnlajFin1W2v2SkEmYtT693GsmJCl2fHwVUKIhcJi2+58uN00N9PgiLaydXgfqH5G4QYwO84K6wd"
`endif