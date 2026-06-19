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


module eth_f_pkt_gen_ready_skid #(
    parameter WIDTH = 8
) (
    input   logic               i_clk,
    input   logic               i_ready,
    input   logic   [WIDTH-1:0] i_data,
    output  logic               o_ready,
    output  logic   [WIDTH-1:0] o_data
);
    logic   [WIDTH-1:0] temp;

    always_ff @(posedge i_clk) begin
        o_ready     <= i_ready;

        if (o_ready) begin
            temp        <= i_data;
        end else begin
            temp        <= temp;
        end

        if (i_ready) begin
            if (o_ready) begin
                o_data      <= i_data;
            end else begin
                o_data      <= temp;
            end
        end else begin
            o_data      <= o_data;
        end
    end
endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAphCopMt7HAwqgXOVoClYgOthhUaPsw9vPtclZjrVG4hTtvK3eOorqbJ0vD39nzV3FmA+XPqu4os0PglpG2/OksWaKREYMzDYVLPY4WR5m2RtSxmsEVl/okMu9YvRw5Qb8yUMolQSrUtKiM90iD8m8SgHhMaSGb26dfrSmm6ZEm8DeR9qGfI9b9yhBxWzOkpHiOjNcwHp/4YcDxVzJ6m17CKVVQAKwSxsjYyiCd99y9DUY1JS9PGo/sUIbO6onRK0aB39o0BsZi15C//9jXYLxnwloNYCXaXsp3xNI//YFsG8mEv/Eg9Ncz8dvNLzh2noHUDJeQME58Xl6eTohqjOJBR8h11Zh8JRDQzLIlUD1SXFTRGawG77LWKAWnDAsefHB939BSfqNA+NFCXp4jGyq1RSECxJz4Rx6/XQK5bUBeLyRfI/vcwZf2ms8HABU+QwWyGtYnvbVtzXlt1scf8jQAdoPhfRqCWvFPN4xOzjthhCUt3JENzBZ45kzc5lYC5tFxINOJFMzZDLr4GelPlU2CAzid2FpISfDvOPb3Wy5Xm1aq34hRVrYvoXQjkTLdrBIyUVOXHcog94mVQYx1W599zMPR0/sBAHmC3O/0PVWJq25U1jKqVB0UTl8E/79jU3CpaMGYFb08bE92VrwL12dXAp6PoSE0IlDAoNTy3KJV8yHVOG5A62PKRmLpO5w3UIl6FdVDgtpVtsPcgcGJWzQ/8r/Vci8EHOG9lKgcHEDOTmsLSOeicHml/4nv+OydbyS7WRJUqpMh5aR5/5hZ8b/z"
`endif