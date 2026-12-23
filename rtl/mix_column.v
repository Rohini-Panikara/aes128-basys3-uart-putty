
module mix_column(
 clk,
   i_Data,
   o_Data
   );


   input clk;
   input [127:0] i_Data;

   output reg [127:0] o_Data;

    // --------------------------
    // GF(2^8) Multiplications
    // --------------------------
    function [7:0] xtime;
        input [7:0] b;
        xtime = (b[7]) ? ((b << 1) ^ 8'h1b) : (b << 1);
    endfunction

    function [7:0] mul3;
        input [7:0] b;
        mul3 = xtime(b) ^ b;
    endfunction

    // --------------------------
    // Split input into 16 bytes
    // --------------------------
    wire [7:0] s0  = i_Data[127:120];
    wire [7:0] s1  = i_Data[119:112];
    wire [7:0] s2  = i_Data[111:104];
    wire [7:0] s3  = i_Data[103:96];

    wire [7:0] s4  = i_Data[95:88];
    wire [7:0] s5  = i_Data[87:80];
    wire [7:0] s6  = i_Data[79:72];
    wire [7:0] s7  = i_Data[71:64];

    wire [7:0] s8  = i_Data[63:56];
    wire [7:0] s9  = i_Data[55:48];
    wire [7:0] s10 = i_Data[47:40];
    wire [7:0] s11 = i_Data[39:32];

    wire [7:0] s12 = i_Data[31:24];
    wire [7:0] s13 = i_Data[23:16];
    wire [7:0] s14 = i_Data[15:8];
    wire [7:0] s15 = i_Data[7:0];

    // --------------------------
    // MixColumns transformation
    // --------------------------
    reg [7:0] m0, m1, m2, m3;
    reg [7:0] m4, m5, m6, m7;
    reg [7:0] m8, m9, m10, m11;
    reg [7:0] m12, m13, m14, m15;

    always @(posedge clk) begin
        // Column 0
        m0  <= xtime(s0)  ^ mul3(s1) ^ s2 ^ s3;
        m1  <= s0 ^ xtime(s1) ^ mul3(s2) ^ s3;
        m2  <= s0 ^ s1 ^ xtime(s2) ^ mul3(s3);
        m3  <= mul3(s0) ^ s1 ^ s2 ^ xtime(s3);

        // Column 1
        m4  <= xtime(s4)  ^ mul3(s5) ^ s6 ^ s7;
        m5  <= s4 ^ xtime(s5) ^ mul3(s6) ^ s7;
        m6  <= s4 ^ s5 ^ xtime(s6) ^ mul3(s7);
        m7  <= mul3(s4) ^ s5 ^ s6 ^ xtime(s7);

        // Column 2
        m8  <= xtime(s8)  ^ mul3(s9) ^ s10 ^ s11;
        m9  <= s8 ^ xtime(s9) ^ mul3(s10) ^ s11;
        m10 <= s8 ^ s9 ^ xtime(s10) ^ mul3(s11);
        m11 <= mul3(s8) ^ s9 ^ s10 ^ xtime(s11);

        // Column 3
        m12 <= xtime(s12) ^ mul3(s13) ^ s14 ^ s15;
        m13 <= s12 ^ xtime(s13) ^ mul3(s14) ^ s15;
        m14 <= s12 ^ s13 ^ xtime(s14) ^ mul3(s15);
        m15 <= mul3(s12) ^ s13 ^ s14 ^ xtime(s15);

        // Combine into output
        o_Data <= {m0, m1, m2, m3, m4, m5, m6, m7,
                   m8, m9, m10, m11, m12, m13, m14, m15};
    end

endmodule



