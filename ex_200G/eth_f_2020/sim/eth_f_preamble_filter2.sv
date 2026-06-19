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

module eth_f_preamble_filter2 (
    input   logic           i_clk,
    input   logic           i_reset,
    input   logic           i_valid,
    input   logic   [0:1]   i_inframe,
    output  logic           o_valid,
    output  logic   [0:1]   o_inframe
);

    logic if_last;

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            if_last <= 1'b0;
        end else begin
            if_last <= i_valid ? i_inframe[1] : if_last;
        end
    end

    always_ff @(posedge i_clk) begin
        o_valid         <= i_valid;
        o_inframe[0]    <= if_last      & i_inframe[0];
        o_inframe[1]    <= i_inframe[0] & i_inframe[1];
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fk0u2jT8+stfnKULeb3ja++cbeldn0bp5fQhMyc5xYXcySwhKl9MqnQrpYVUnS5zTGZ5ATOdNzpbY3UC5fsX3QitQD/OqoahNNA6Ts15dSwHMYUnfJ2OoAkAix7JoirKvUq+Xr4v0xNTq8zWIes25igSxjZvi87DnHNEP4zOQuHkdONYMQIrQP4BiFxbTbG5QXcIBhu6QIfIHaq/LgyO8sqssc1SYRkXUuo7ELZesWVvOiy1XkrnndqtpDQnITYEL7LNw1q2o8VYLO/cQbisZRFgizDaBfHfJYLrfSOomGu1ikc66ldbVCTJb3/3OpQa+CfihKmtvAf8Lmy37aKmbRYxOffrAuZf4eVvVg0r4XFN17v51b1jjfFLFIopPIe62qYW0+Y8ZQuuS95wJK4n/0cz3AJXW9SE0P4/4wRkfNVcyjPnD8jUrBy99xn7B/qD/tvKvsO+MNta4gKL02iCIE5JrBGkkOxhcqdcBGFWChPAaPN8KWU5mtmBqwKvszAz55K0j9n5LXg3J6wNhHnkw69UhHoHEyaEWF+P0/RLXb00uMi0XCiU5pDQ8w3KGgYsrN5JWQ/BcOUIHPbZkoy4jSINfuxKtdDb5t3D3Ff6oLs3+2btfXoAJIyJiQkBFGWvyVJBuHBzu/ZQHK331qfQjpTsfGQvyLN+oNktpkqa4AQwDApno2gplPK8IJiQBrDGQExE8iJYmaHPHkcNECMh8C9VefGAqeE2OJV8Qxx4lfaGGSAjna4OppUS/GUqGuQ11RA87NhFcVsmBW8QI1QKYRZ"
`endif