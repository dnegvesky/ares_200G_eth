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


`timescale 1ps/1ps

module eth_f_counter_based_cadence_gen 
#(
	parameter num = 32,
	parameter denom = 33
)
( 
	input wire i_clk, 
	input wire i_rst_n,
	output wire o_cadence
);

logic [7:0] accum, accum1;
logic custom_cadence;

assign accum1 = (accum >= denom)? accum-denom : accum;
assign o_cadence = custom_cadence;


always @ (posedge i_clk) begin
   if(!i_rst_n) begin
    accum <= 8'h00;
    custom_cadence <= 1'b0;
   end
   else begin
    accum <= accum1 + num;

    if(accum >= denom)
        custom_cadence <= 1'b1;
        else 
        custom_cadence <= 1'b0;
   end
end

endmodule 
`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "K8GKddhxiK6cM0w3TyMOel1wJnGbgFraLLVUus4+OR4vUEdp2Fhq5vNwvX+OmHL9oxdNP+7xqbxBNfVqvi9oIk65u0sJFF5xGWUegWZfixjDd+/eISNj8dSYnEHfpe3nPN/xZk7LT8VIgZeENYKak2sGMthVw8BUD7blolnfyoB/o+Ce9ZPpdXyMuWrKKcx844QiriZ6vjU5HW7B1RlN1bl5DgZjn4Ni5c5rF+VjGOLflK0aQ0PF4UbeP/8t+uT3KPAbZ79sWfFXRN5OccSw681+iWRY0rRvMrTKcZpNwkQnmxNoom+PMRedFvploBJTLf9/sKwWIa3Yzq6US4+PoYhYQI6I8Oj6GvTfg7l8GZwhBtblAQYMtSMu4/9hE+KM+M5HXpUwkFtBlg5ahX8GLfKHyVVYDluqUdZVS/Q63w2Kk6dGtCzrxLgyBDWTaDRUbJJkAdTh+CvSM+qeJXVjWi4pF72n1KpuPtoitLgdOesL9EnQbV/8JjDsS0oZiVORgbstFzAsJQHwbg5JWK17v81p8IhdCN8i5AIcUygB0+Ak5juj0YXyl4cLZN6A6KanyQksmJxu1ShKn3mzxitR889WGkhpfSj3QzczRzsPFid+tMG1bXpoWOGXt3tQ5faWtXyOKPnzItsRjlqNZUOqoztqyaa93/kGvrajowERdaorX1qeba+I00k/xQTeGczN+aYOMCPHdsYYpKrIPMPbQlc/tHHc40MqPH6oLgbY+99bho+5h90YA+TEOeJxAWF+kVTci5dIq+NH69t5yKH9PHOk1P7FifHiipqOKmUZsgUeIJLmOMAH5zZYI8VE0XdCN1VbWjbJFdF7t9V0p7BNbSd2pSxz2RiNJkLo4tvUzXLolCna6h4hafm0lPyB1qnf6JXuKNhl3yN9WneCKxowYZC3sBC4nAD9LeB2mjTTzC1p+kRfkh6n3f34rbqMSvTn8BSPl099qp/fqg4HXRFTbF11lbeJE93kpCE4MhGIPOgNTYCQikcSunc8rv8s0PCx"
`endif