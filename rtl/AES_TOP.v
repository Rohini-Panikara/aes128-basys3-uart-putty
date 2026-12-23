

module AES_TOP(

    input  clk,
    input  [127:0] i_key,
    input  [127:0] i_Plain_Text,
    output [127:0] o_Cipher_Text,
    output [127:0] o_Recovered_Plain_Text
);

    // --------------------------------------------------
    // Encryption Output
    // --------------------------------------------------
    wire [127:0] cipher_text;

    encryption enc_inst (
        .clk(clk),
        .i_key(i_key),
        .i_Plain_Text(i_Plain_Text),
        .o_Cipher_Text(cipher_text)
    );

    assign o_Cipher_Text = cipher_text;

    // --------------------------------------------------
    // Decryption Output
    // --------------------------------------------------
    wire [127:0] plain_text_recovered;

    decryption dec_inst (
        .clk(clk),
        .i_key(i_key),
        .i_Cipher_Text(cipher_text),
        .o_Plain_Text(plain_text_recovered)
    );

    assign o_Recovered_Plain_Text = plain_text_recovered;

endmodule


