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

module eth_f_scfifo_mlab #(
    parameter SIM_EMULATE       = 1'b0,
    parameter WIDTH             = 64
)(
    input                   clk,
    input                   sclr,
    input  [WIDTH-1:0]      wdata,
    input                   wreq,
    output                  full,
    output [WIDTH-1:0]      rdata,
    input                   rreq,
    output                  empty,
    output reg [4:0]	    cnt
);

    reg [4:0]   w_ptr;
    reg [4:0]   r_ptr;
    reg [30:0]  used;
    reg [4:0] cntnxt; 

    reg     [WIDTH-1:0] readdata_reg;
    wire    [WIDTH-1:0] readdata_int;

    wire    write   = wreq && !full;
    wire    read    = rreq && !empty;


    always @(*) begin
	cntnxt = (write & !read)  ? cnt + 1'b1 :
		     (!write & read)  ? cnt - 1'b1 :
                                      cnt  ;	
    end
    always @ (posedge clk) begin
        cnt <= cntnxt;
        if(sclr)
        cnt <= 5'd0;
    end // always_ff @ (posedge clk)


    assign full = used[30];
    assign empty = !used[0];
    assign rdata = readdata_reg;

    always @(posedge clk) begin
        if (sclr) begin
            readdata_reg <= {WIDTH{1'b0}};
        end else begin
            if (read) begin
                readdata_reg <= readdata_int;
            end else begin
                readdata_reg <= readdata_reg;
            end
        end
    end

    always @(posedge clk) begin
        if (sclr) begin
            used <= 31'd0;
        end else begin
            if (write) begin
                if (read) begin
                    used <= used;
                end else begin
                    used <= {used[29:0], 1'b1};
                end
            end else begin
                if (read) begin
                    used <= {1'b0, used[30:1]};
                end else begin
                    used <= used;
                end
            end
        end
    end

    always @(posedge clk) begin
        if (sclr) begin
            w_ptr <= 5'd0;
        end else begin
            if (write) begin
                w_ptr <= w_ptr + 1'b1;
            end else begin
                w_ptr <= w_ptr;
            end
        end

    end

    always @(posedge clk) begin
        if (sclr) begin
            r_ptr <= 5'd0;
        end else begin
            if (read) begin
                r_ptr <= r_ptr + 1'b1;
            end else begin
                r_ptr <= r_ptr;
            end
        end
    end

    eth_f_mlab #(
        .WIDTH       (WIDTH),
        .ADDR_WIDTH  (5),
        .SIM_EMULATE (SIM_EMULATE)
    ) sm0 (
        .wclk       (clk),
        .wena       (write),
        .waddr_reg  (w_ptr),
        .wdata_reg  (wdata),
        .raddr      (r_ptr),
        .rdata      (readdata_int)
    );
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fkNEl3skn+nV7UpotACOkuW0FdZozbKLmTfWxyXizTi3xkmYHnnmtCgiGOJLARciWYO32fzWEP6JJiLQyWPk+QgmQj2gdhg4n3alNMjDorZpYke+YWM+DxnSU9u+9L7Kp0+bF9SxETiRWY2CDfvalXubh86gN9FfE7Nvdt1t/OVJ2jKyjdpOmVr18lNUQ8vBgv5sZeNyAzG6Z37l/nFfKYDVOOQwyt2o+RPBqwVV8QhSkpv4Y+l+zh+axco03ftO5fvHlTxRYkhQ6TCxJ9dVbMGw1ZUVn85Thlm+zhaOSOqdmKlNS2GDX6E4rNbF+DiW7Xea44k7MSaPEhDsr/rpnJ86Ml0t9u0GWucyFW2NOMIxFd66M2bIRBy8xgpmeeHTdFHoXi6bRjNkhQ6JrlPqLwmzhXnaAfn7IUxKdqP2GrhuFV49j84Q8NMq7GoasIKwot4r+OTSytzD7/Fke4R2Ztdokn+lcN1VwlIQ0XQHfOfHGDAoyOa/j2ri6FWuGsbnbv9ewGElD0bc1JgcIerOOF5v6Wi/WmaRLmaAvoqQet0m9h3NSqrp/g4FQpEDuFuhEoCS6UscM780AV7iJpxLmNN0eRErDpBIts3ZH5e6j2EiavLTff++Gf1VMaUbJ+nPJR8mYxogO3N2CeH8RHPR0CfDLE1q9hKyrANNcPz7vsRDkTrUz1lZAynx86nSl6bXMQ8FMNXdlKBs43yc1SzIatYCxTK/Dc0rP4hNONymqoLCLJVeA+W3A3JBNC7B3hQE6EAKe7FrvkXehJGAaY5eASF"
`endif