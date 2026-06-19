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



`default_nettype none
module decoder

    import gdr_pkt_pkg::*;
    
   (
    input  var logic clk,
    input  var logic rst,

    input var PCS_D_WRD_s  i_data,
    input var logic [1:0] i_sync,
    input var logic i_vld,

    output  var PCS_D_WRD_s dec_data,
    output  var PCS_C_WRD_s dec_ctl,
    output  var logic dec_vld
    );

    logic [15:0] rst_reg;
     // Generate arrays of reset to be used in submodule
    always_ff @(posedge clk) begin
	rst_reg <= '{default:rst};
    end

    //CODE_GRP_CTL_e code_grp;
    logic [7:0] code_grp_data, code_grp;
    

    always_comb begin
	code_grp_data  = i_data.data[7];
	code_grp = code_grp_data;
	
    end

    always_ff @(posedge clk) begin
	dec_vld <= i_vld;
	
	if (i_sync == 2'b10) begin
	    case (code_grp)
		CODE_GRP_CTL_e'(CG_8CTL): begin
		    dec_data <= PCS_8_IDLE_DATA;
		    dec_ctl  <= '1;
		end
		CODE_GRP_CTL_e'(CG_4CTL_S): begin
		    dec_data <= 
                      {PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE,
		       PCS_C_START, i_data.data[2], i_data.data[1], i_data.data[0]};
		    dec_ctl <= 
		      {1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0 };		    
		end // case: CODE_GRP_CTL_e'(CG_4CTL_S)
		CODE_GRP_CTL_e'(CG_S_D): begin
		    dec_data <=
		      {PCS_C_START, i_data.data[6], i_data.data[5], i_data.data[4],
		       i_data.data[3], i_data.data[2], i_data.data[1], i_data.data[0]};
		    dec_ctl <= 
		      {1'b1, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0 };
		end // case: CODE_GRP_CTL_e'(CG_S_D)
		CODE_GRP_CTL_e'(CG_T_C): begin
		    dec_data <=
		      {PCS_C_END, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE,
		       PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE,PCS_C_IDLE };
		    dec_ctl <= 
		      {1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_T_C)
		CODE_GRP_CTL_e'(CG_1D_T_C): begin
		    dec_data <=
		      {i_data.data[6], PCS_C_END, PCS_C_IDLE, PCS_C_IDLE, 
		       PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE };
		    dec_ctl <= 
		      {1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_1D_T_C)
		CODE_GRP_CTL_e'(CG_2D_T_C): begin
		    dec_data <=
		      {i_data.data[6], i_data.data[5], PCS_C_END, PCS_C_IDLE,  
		       PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE };
		    dec_ctl <= 
		      {1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_2D_T_C)
		CODE_GRP_CTL_e'(CG_3D_T_C): begin
		    dec_data <=
		      {i_data.data[6], i_data.data[5], i_data.data[4], PCS_C_END,  
		       PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE };
		    dec_ctl <= 
		      {1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_3D_T_C)
		CODE_GRP_CTL_e'(CG_4D_T_C): begin
		    dec_data <=
		      {i_data.data[6], i_data.data[5], i_data.data[4], i_data.data[3],   
		       PCS_C_END, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE};
		    dec_ctl <= 
		      {1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_4D_T_C)
		CODE_GRP_CTL_e'(CG_5D_T_C): begin
		    dec_data <=
		      {i_data.data[6], i_data.data[5], i_data.data[4], i_data.data[3],   
		       i_data.data[2], PCS_C_END, PCS_C_IDLE, PCS_C_IDLE};
		    dec_ctl <= 
		      {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_5D_T_C)
		CODE_GRP_CTL_e'(CG_6D_T_C): begin
		    dec_data <=
		      {i_data.data[6], i_data.data[5], i_data.data[4], i_data.data[3],   
		       i_data.data[2], i_data.data[1], PCS_C_END, PCS_C_IDLE};
		    dec_ctl <= 
		      {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_6D_T_C)
		CODE_GRP_CTL_e'(CG_7D_T_C): begin
		    dec_data <=
		      {i_data.data[6], i_data.data[5], i_data.data[4], i_data.data[3],   
		       i_data.data[2], i_data.data[1], i_data.data[0], PCS_C_END};
		    dec_ctl <= 
		      {1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b0, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_7D_T_C)
		CODE_GRP_CTL_e'(CG_O_C): begin
		    dec_data <=
		      {PCS_C_ORD, i_data.data[6], i_data.data[5], i_data.data[4],   
		       PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE};
		    dec_ctl <= 
		      {1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b1, 1'b1, 1'b1 };
		end // case: CODE_GRP_CTL_e'(CG_O_C)
		CODE_GRP_CTL_e'(CG_4CTL_O): begin
		    dec_data <=
		      {PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE, PCS_C_IDLE,
                       PCS_C_ORD, i_data.data[2], i_data.data[1], i_data.data[0]};
		    dec_ctl <= 
		      {1'b1, 1'b1, 1'b1, 1'b1, 1'b1, 1'b0, 1'b0, 1'b0 };
		end // case: CODE_GRP_CTL_e'(CG_4CTL_O)
		CODE_GRP_CTL_e'(CG_O_S): begin
		    dec_data <=
		      {PCS_C_ORD, i_data.data[6], i_data.data[5], i_data.data[4],
		       PCS_C_START, i_data.data[2], i_data.data[1], i_data.data[0]};
		    dec_ctl <= 
		      {1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0 };
		end // case: CODE_GRP_CTL_e'(CG_O_S)
		CODE_GRP_CTL_e'(CG_O_O): begin
		    dec_data <=
		      {PCS_C_ORD, i_data.data[6], i_data.data[5], i_data.data[4],
		       PCS_C_ORD, i_data.data[2], i_data.data[1], i_data.data[0]};
		    dec_ctl <= 
		      {1'b1, 1'b0, 1'b0, 1'b0, 1'b1, 1'b0, 1'b0, 1'b0 };
		end // case: CODE_GRP_CTL_e'(CG_O_O)
		default: begin
		    dec_data <= '0;
		    dec_ctl  <= '0;
		    
		end // case: default
	    endcase // case (code_grp)
	    
	end // if (i_sync == 2'b10)
	else begin
	    dec_data <= i_data;
	    dec_ctl  <= '0;
	end

    end
    
endmodule // dencoder

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAr56wsJ+qptxM+OnlzmgrDvsJTg8NWhdOTeVoXVuZr0Ae74LjqXOZdtJpeMJMpcO7edho/o3uP6olFCl2uH6wIK6CUm31rO4RI37LcxYUpdrlMkYOwGH9b+Z5dxnOnynkKxOZ+Bi7zu8rOnoet/LL3WCwLuzDKCeYhjNZsOuPXcIa7es5K9uU//KlyelPw31sNUrveegoUvW1Z4T/fodWbjblKq+JatmA/luIGPJ9UdJCJX1M38neb/x1X4QaJ7oN9OdOT+XzaVs+d/zc1jgUHguOGv0C4bpV9OJFFNesANYItgRykwxWng9S05NKCzO+7rxee28ny5NplTqo60WjP9UOld3l79D/3FVqHuuuU+7bsc48R0plZWj0D6Q14pgazXrapFAx/LHuWSpd0HOxHE9lnbW8bKE+7WOzclxb8OzwB0XpqKnzFuHobRk17+JY7DedwRiSq78a34yLwHhFEMIni5TwRjR5i4VduM/xoHiS+KG6La6vimfcX/z5d1pgSyT+/tajt7/Vd76L5rCY/Vb4bzaS4YPjBnzORT/5wVCbFkQdxpYFy7Tjr/u6VXyGO3cQpzfJ177tjv3KT8AjCGi7JICiGIHaWf7EdYXC0/VGv7zBxJZcFdJFqrEKILeyTyAUjjEf8w0uLunhzxpxFfFMht4zyxbC2WOIOnQYINq/tWibDeYdLh6pTZY2+P72XND/+nO4IM3poybtlrLOjqq2PhMJGCVIgvY9JxrouW1Bj5fCUM3vcRfSigXeytfYXiAi3qdIWTsQeJuw1pIp7X"
`endif