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


//-------------------------------------
// Configurable number of pipe stages
//-------------------------------------
module pipe #(parameter W=1, N=2) (
  input var logic          clk,
  input var logic [W-1:0]  dIn,

  output logic [W-1:0] dOut
);

logic [W-1:0]   pipeT[N];

always @ (posedge clk) begin
  for (int i=0; i < N; i++) begin
    pipeT[i] <= (i == 0) ? dIn : pipeT[i-1];
  end
end

assign dOut = pipeT[N-1];

endmodule

`ifdef QUESTA_INTEL_OEM
`pragma questa_oem_00 "xOB+Bc+sg/mhQgJ7QbmEX52BX0s0JL/+DuILoeS7qKyacZ/19O7Xo2PpqskCaB0EVdjDRY9K/tU/H8tM/TkO7vmjOPs7sKCBE1gYTe6jTUG+frJ8wv+wDmQ2e8v0ZfYxx51d82TLiS71sTVG9bkHxuI43v5+iZS8930qD/Bd8Kp+4qV+Am7j+3mTUUAuKzpfB9osAJbyCXPb7oPjkvcsYOaGfSE9WBAPBRwI48SUMAoO8eYkFEF6y8ar2AckjwGi+jTKA2lqCIfxJTXI2ft7u2ltCLpgpbxuNRAe/zogefXtJhdEzda0okJxLLDfYKmRvtz71+Zaz0UeQJ7cO5docsYMMqqcZiufcG0+zL0aBI07RHEO1BOCuo1yArt0/w0XH7gFzTs320Q5fy60xCSQMYSm28t2wO8MT3/Z+Q+JPqp+ePwrwX6aUIxtNrf9pEQwSokiWQgBJD8DLj5ns23wm4NtVPp521pTplhXOJLnqUKN7ITW729JTTB9llEyVVffbq0VL8x2WzP59BjnnvKuP8DBt+Lh84PP0rQA4/qb2FoL/j/3eBZecs10AkXxUExaUe23jWaF9/LdFbKM/ItKo++WdLj3xg9kQHaMQvXu2vGN5XKjAYPrBk+Vn706IvY+vfZzD+HHBqPaBq3jFC1K7Kdx+ynxOPs0kWbjLAY8rAgQpCoRApmJWsF7NeVWmeMiiYuWyjAsVf3+MG/jiaf5VIhiL2LGMKVzPYuV4YmwZNYw+FagPFB4tVqcWioViMkmceMghgVxjnDN5xY4GXvo3qadPWwT8yk+NFLMSjokHfDmAytwHjzqWfBiBi/kfLRL0xjeggT+eZkNov7Hd6mKZ3Yg74vxXPogA7j2cm7cD4FWlfqPzrUBhO9MpoWVotq0eucM4eGvSKzcGJWx4O63KYbzCxevbsIp+cYeEDsv1g0JdCBgxEfCow2fOryrv2qBYIDZcvcoi2MOYIpt3ZozVaUNojZwYuu69ffHhrRVeiwWKzwdRY2TSEajkS6bCVAr"
`endif