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
module eth_f_50g_rx_pp_data_rotate_async #(
    parameter WIDTH = 8,
    parameter PREAMBLE_PASSTHROUGH = 0
) (
    input   logic                       i_clk,
    input   logic   [1:0]               i_index,
    input   wire    [0:3][WIDTH-1:0]    i_data,
    output  logic   [0:1][WIDTH-1:0]    o_data,
    output  logic        [WIDTH-1:0]    o_preamble
);

generate
if(PREAMBLE_PASSTHROUGH == 1) begin
    always_ff @(posedge i_clk) begin
        case (i_index)
            2'd0 : o_data   <= {i_data[0], i_data[1]};
            2'd1 : o_data   <= {i_data[1], i_data[2]};
            2'd2 : o_data   <= {i_data[2], i_data[3]};
            2'd3 : o_data   <= {i_data[3], i_data[0]};
        endcase
        case (i_index)
            2'd0 : o_preamble <= i_data[3];
            2'd1 : o_preamble <= i_data[0];
            2'd2 : o_preamble <= i_data[1];
            2'd3 : o_preamble <= i_data[2];
        endcase
    end
end    
else begin
    always_ff @(posedge i_clk) begin
        case (i_index[0])
            1'd0 : o_data <= {i_data[0], i_data[1]};
            1'd1 : o_data <= {i_data[1], i_data[0]};
        endcase
    end
	 assign o_preamble = 64'b0;
end    
endgenerate 

endmodule
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "5Ix/Uu6RzDYV01Rq3Y4QF2UPdIUVqGgfrN2QIkNJOfosOSF7+LMNMt5F0KDDcyx/vzVIasqve2M5KV1HGQgOIHc/1IzeUY+HHA8tApoRcoaok9Et2MxRTPXSq+7QZAfuMSklSrlEkJkxta0OszU/VIvpu9/JeF3F+EeYpv86J62x8/kAfRd5FbcKy6kgQVuXzLgGwtAu6SqOg7V5JAdvmRA0K7p60UU3HiYT12jK+fkziImq3tVkv+4WSj1idLufprGSHUKWt1cjB7VDOnJZnhDYpXb/oEksCHk9LFD0+Ok85vvyliJbiMcj20tro23PPCUXsh4zJsG3sZu9hAtdR/xPIcXG5HqiJzb4RYFQfhFcOiIdOZ0v1Gyt5MijigMOyFCHmxuf66vbpLlhf2v0JG86hALT6oFpTli3XQw9ayhMhcimeAOanglhHw4Y0Z/A4LBG/AEHY2eeaG/F0mnvfDU8YyvUUlB+hDwuNeVn1n1YaGdKJsDGr0mNu7rDoEa1rhon6FB+KvBfyBwtNYcVutaFoz4IG03Vf0hEf1gsfHTZli5SxIHchUNvwKEpVofdJcCE/xkCADUmrW2QeqmPwLMqAigjS4DJSGE88AMQP+hqmRDk+j0U7LzZaKgUF8jHYwRNnpwHF5ZjPbuqM74GqNvz6NCsWmLHRtMNoisAhWp8SBC4JVfDwVCKOLUnlYkE+QR9Z39O/eRKT3AfpC10cI51xcw2HaluPD1luzdzvlqOy3L/y9JHfL5wsLJsuQB50zg8ofeLhGVEfd0UEI2W8X+Ltl4V88YvUjHChffM/cpt6vkhBKKdgrPdrS92DRVi7CzF7tF6EzxEWboxKZsyvLs82tcLiZUKqwpq12gS4BKp1EFLhy3I9i/B3KAnwpjM0oRcMoxIE1ozm9I+MsXqsT6a/AyQNtDbV1laS6YQ4Vsr27KHz2sAPEgWtaBc2/dEwCxk8fKkQgk6MQA5N0jMqlZBHVvAO0PjIL6du5PTfwPhjhzkRMy5FYadjjJWg1Hh"
`endif