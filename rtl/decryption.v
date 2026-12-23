/*
module decryption(
  clk,
i_key,
i_Plain_Text,
o_Cipher_Text
);

   input clk;
 output reg [128:0] i_Plain_Text;
 input [128:0] i_key;
 
 input [128:0] o_Cipher_Text;
 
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
    
      assign r0 = o_Cipher_Text ^ round_key10;
      
      inverse_round ir0(.clk(clk), .i_Data(r0), .i_key(round_key9), .o_Data(r1));
      inverse_round ir1(.clk(clk), .i_Data(r1), .i_key(round_key8), .o_Data(r2));
      inverse_round ir2(.clk(clk), .i_Data(r2), .i_key(round_key7), .o_Data(r3));
      inverse_round ir3(.clk(clk), .i_Data(r3), .i_key(round_key6), .o_Data(r4));
      inverse_round ir4(.clk(clk), .i_Data(r4), .i_key(round_key5), .o_Data(r5));
      inverse_round ir5(.clk(clk), .i_Data(r5), .i_key(round_key4), .o_Data(r6));
      inverse_round ir6(.clk(clk), .i_Data(r6), .i_key(round_key3), .o_Data(r7));
      inverse_round ir7(.clk(clk), .i_Data(r7), .i_key(round_key2), .o_Data(r8));
      inverse_round ir8(.clk(clk), .i_Data(r8), .i_key(round_key1), .o_Data(r9));
   
        // --------------------------------------------------
         inverse_last_round  ilr(.clk(clk), .i_Data(r9), .i_key(round_key0), .o_Data(r10));
 
  always @(posedge clk)
   i_Plain_Text       <= r0;
 
 endmodule
 

*/


module decryption(                                                                                           
    input clk,                                                                                                       
    input  [127:0] i_key,                                                                                        
    input  [127:0] i_Cipher_Text,     // CipherText input
    output reg [127:0] o_Plain_Text   // Decrypted plaintext output
);                                                                                                           
                                                                                                             
    // --------------------------------------------------                                                    
    // Round keys from key expansion                                                                         
    // --------------------------------------------------                                                    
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
    // AES Inverse Rounds (Decryption)                                                                      
    // --------------------------------------------------                                                    
                                                                                                             
    assign r0 = i_Cipher_Text ^ round_key10;  // Initial AddRoundKey
                                                                                                             
    inverse_round ir0(.clk(clk), .i_Data(r0), .i_key(round_key9), .o_Data(r1));                             
    inverse_round ir1(.clk(clk), .i_Data(r1), .i_key(round_key8), .o_Data(r2));                             
    inverse_round ir2(.clk(clk), .i_Data(r2), .i_key(round_key7), .o_Data(r3));                             
    inverse_round ir3(.clk(clk), .i_Data(r3), .i_key(round_key6), .o_Data(r4));                             
    inverse_round ir4(.clk(clk), .i_Data(r4), .i_key(round_key5), .o_Data(r5));                             
    inverse_round ir5(.clk(clk), .i_Data(r5), .i_key(round_key4), .o_Data(r6));                             
    inverse_round ir6(.clk(clk), .i_Data(r6), .i_key(round_key3), .o_Data(r7));                             
    inverse_round ir7(.clk(clk), .i_Data(r7), .i_key(round_key2), .o_Data(r8));                             
    inverse_round ir8(.clk(clk), .i_Data(r8), .i_key(round_key1), .o_Data(r9));                             
                                                                                                             
    // --------------------------------------------------                                                    
    // Final Inverse Round (without MixColumns)                                                              
    // --------------------------------------------------                                                    
    inverse_last_round ilr(
        .clk(clk), 
        .i_Data(r9), 
        .i_key(round_key0), 
        .o_Data(r10)
    );                                                                                                       
                                                                                                             
    // --------------------------------------------------                                                    
    // Output Decrypted Plaintext                                                                            
    // --------------------------------------------------                                                    
    always @(posedge clk)                                                                                    
        o_Plain_Text <= r10;                                                                                 
                                                                                                             
endmodule






















































































































































