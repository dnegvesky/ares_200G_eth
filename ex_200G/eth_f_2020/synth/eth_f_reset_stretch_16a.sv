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
module eth_f_reset_stretch_16a #(
	parameter EHIP_RATE             = "100G",
	parameter COUNT_VAR       = (EHIP_RATE == "100G") ? 1'd1 : 4'd1
) (
    input   logic   i_reset,
    input   logic   i_clk,
    output  logic   o_reset
);
    logic   [3:0]   timer;

    always_ff @(posedge i_clk) begin
        if (i_reset) begin
            timer   <= 4'hF;
            o_reset <= 1'b1;
        end else begin
            if (timer == 4'd0) begin
                timer   <= timer;
                o_reset <= 1'b0;
            end else begin
                timer   <= timer - COUNT_VAR;
                o_reset <= 1'b1;
            end
        end
    end
endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "G5LSFfDtTOcWDhzVgKUQI/LZDGMtm1ADfTR0f6twomJCB/Va2OAD/PjvPNCPHOaETdJN7C/xLuvVF+RCUrKQ7+lRwOP/3Casl50GvCOl9KlEsFd+dxH3jZfKVFZN+JMsvLq9gYeCtbVQ+p82lFaAeHt9Jdj8iOol6g6PPB4+Are8AVHkwSKVEORdkY5ZOqTrs4BMnBjj7xhWAUGzZBkMljl3290UFFLNlsyHvroIPHDvp+fYLKA6BtCAqQLyCyh2OYkdf399Lvj4WGcFZKbv8wNFoUBkWmgMsOBh6KALYIqUi/jf8Bh2qfwvdiiJv5N1mfR26y+pLo8zNin/yYyNPRsVpIa/Cvoj0q4zQmZl2SGLpFH1vmEHQuPCUWKlE+L/nnvqbFlbLeIzss7OmvhMY3NyYZCMhV3tvoaRXlm7l5MnUJGRz6Cp0eJaUecryy8sH0W5kgRcUjjJILv2QXy8mrnXrGxr66x2dGx1TGXZvWhsTkUZYg9Y79yJ+dXP+o8W7OpgFflRUDBCuvkva3q34J9kMc5U6SfZJsobUP0wcZl3kDA/+EUtogAf7Vl+lSlU4uuwzDpedmD9csxfXgSw6HgkvpbhXV7ERh+iZfP0Gl7UygPelUxLNMv9GodUqESx4lFKI3qZiB2CC4o1cIJr9Bw25B8juCUqj3rSj5JmIw1SxuIQeca01PYMODRR67rfYW+PSB2eWzWD5FHDBYnF8Sv4zlk4hW6fmxbkzQJO6MIyGomBSOtUamkF/TgGftlu2ZroDdChwbr4CRrFj0z8/FNQeaPlBjIie+FRBQASJOVFHhvFibVgEE/tgNOAg64M30zCmNgVawaddF6OEAHX2QnEGcsP4UOGYQZKaETP4v0gENbp9mmYYzTljV3vzv2UYMnHxAkutjvuUDT21BAxtnSzuFLKQg8DQzxFOu42R0ZS4HQlu4k/Xy2lyjc+ir26a1SDavxXU/fxWq4BrWqtjfQgljP0CEgSfKuwkJxZ8Mu+Olyh1TOEsYSuemt+MeVI"
`endif