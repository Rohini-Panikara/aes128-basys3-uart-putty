
module encryption(
   clk,
 i_key,
 i_Plain_Text,
 o_Cipher_Text
 );




 input clk;
 input [127:0] i_Plain_Text;
 input [127:0] i_key;
 
 output reg [127:0] o_Cipher_Text;

     wire [127:0] round_key0, round_key1, round_key2, round_key3, round_key4;
     wire [127:0] round_key5, round_key6, round_key7, round_key8, round_key9, round_key10;
     wire [127:0] r0, r1, r2, r3, r4, r5, r6, r7, r8, r9, r10;
 
     // --------------------------------------------------
     // Key Expansion
     // --------------------------------------------------
     key_expasion u_key_exp (
         .clk(clk),
         .i_key(i_key),
         .o_key_s0(round_key0),
         .o_key_s1(round_key1),
         .o_key_s2(round_key2),
         .o_key_s3(round_key3),
         .o_key_s4(round_key4),
         .o_key_s5(round_key5),
         .o_key_s6(round_key6),
         .o_key_s7(round_key7),
         .o_key_s8(round_key8),
         .o_key_s9(round_key9),
         .o_key_s10(round_key10)
     );
 
     // --------------------------------------------------
     // Initial AddRoundKey
     // --------------------------------------------------
     assign r0 = i_Plain_Text ^ round_key0;
 
     // --------------------------------------------------
     // 9 Standard Rounds (Each Round = SubBytes + ShiftRows + MixColumns + AddRoundKey)
     // --------------------------------------------------
      round rr0(.clk(clk), .i_Data(r0), .i_key(round_key1), .o_Data(r1));
      round rr1(.clk(clk), .i_Data(r1), .i_key(round_key2), .o_Data(r2));
      round rr2(.clk(clk), .i_Data(r2), .i_key(round_key3), .o_Data(r3));
      round rr3(.clk(clk), .i_Data(r3), .i_key(round_key4), .o_Data(r4));
      round rr4(.clk(clk), .i_Data(r4), .i_key(round_key5), .o_Data(r5));
      round rr5(.clk(clk), .i_Data(r5), .i_key(round_key6), .o_Data(r6));
      round rr6(.clk(clk), .i_Data(r6), .i_key(round_key7), .o_Data(r7));
      round rr7(.clk(clk), .i_Data(r7), .i_key(round_key8), .o_Data(r8));
      round rr8(.clk(clk), .i_Data(r8), .i_key(round_key9), .o_Data(r9));
 
     // --------------------------------------------------
     // Final Round (No MixColumns)
     // --------------------------------------------------
      last_round  lr(.clk(clk), .i_Data(r9), .i_key(round_key10), .o_Data(r10));
 
     // --------------------------------------------------
     // Cipher Output
     // --------------------------------------------------
     always @(posedge clk)
         o_Cipher_Text <= r10;
 
 endmodule
 
 