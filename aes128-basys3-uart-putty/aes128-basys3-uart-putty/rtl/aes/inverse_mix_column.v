module inverse_mix_columns(clk, i_Data, o_Data);
    input clk;
    input [127:0] i_Data;
    output reg [127:0] o_Data;

    // --- Internal signals (4 columns of 4 bytes each)
    reg [7:0] s0c0, s1c0, s2c0, s3c0;
    reg [7:0] s0c1, s1c1, s2c1, s3c1;
    reg [7:0] s0c2, s1c2, s2c2, s3c2;
    reg [7:0] s0c3, s1c3, s2c3, s3c3;

    // --- Output bytes
    reg [7:0] o0c0, o1c0, o2c0, o3c0;
    reg [7:0] o0c1, o1c1, o2c1, o3c1;
    reg [7:0] o0c2, o1c2, o2c2, o3c2;
    reg [7:0] o0c3, o1c3, o2c3, o3c3;

    // --- GF(2^8) multiplication functions

    function [7:0] xtime;
        input [7:0] b;
        begin
            xtime = (b[7] == 1'b1) ? ((b << 1) ^ 8'h1B) : (b << 1);
        end
    endfunction

    function [7:0] mul_by_2; input [7:0] b; begin mul_by_2 = xtime(b); end endfunction
    function [7:0] mul_by_3; input [7:0] b; begin mul_by_3 = mul_by_2(b) ^ b; end endfunction
    function [7:0] mul_by_9;
        input [7:0] b;
        begin
            mul_by_9 = mul_by_2(mul_by_2(mul_by_2(b))) ^ b;
        end
    endfunction
    function [7:0] mul_by_11;
        input [7:0] b;
        begin
            mul_by_11 = mul_by_2(mul_by_2(mul_by_2(b)) ^ b) ^ b;
        end
    endfunction
    function [7:0] mul_by_13;
        input [7:0] b;
        begin
            mul_by_13 = mul_by_2(mul_by_2(mul_by_2(b) ^ b)) ^ b;
        end
    endfunction
    function [7:0] mul_by_14;
        input [7:0] b;
        begin
            mul_by_14 = mul_by_2(mul_by_2(mul_by_2(b) ^ b) ^ b);
        end
    endfunction

    // --- Main combinational logic
    always @(*) begin
        // Split input into 4 columns (AES is column-major)
        {s0c0, s1c0, s2c0, s3c0,
         s0c1, s1c1, s2c1, s3c1,
         s0c2, s1c2, s2c2, s3c2,
         s0c3, s1c3, s2c3, s3c3} = i_Data;

        // ---- Column 0 ----
        o0c0 = mul_by_14(s0c0) ^ mul_by_11(s1c0) ^ mul_by_13(s2c0) ^ mul_by_9(s3c0);
        o1c0 = mul_by_9(s0c0) ^ mul_by_14(s1c0) ^ mul_by_11(s2c0) ^ mul_by_13(s3c0);
        o2c0 = mul_by_13(s0c0) ^ mul_by_9(s1c0) ^ mul_by_14(s2c0) ^ mul_by_11(s3c0);
        o3c0 = mul_by_11(s0c0) ^ mul_by_13(s1c0) ^ mul_by_9(s2c0) ^ mul_by_14(s3c0);

        // ---- Column 1 ----
        o0c1 = mul_by_14(s0c1) ^ mul_by_11(s1c1) ^ mul_by_13(s2c1) ^ mul_by_9(s3c1);
        o1c1 = mul_by_9(s0c1) ^ mul_by_14(s1c1) ^ mul_by_11(s2c1) ^ mul_by_13(s3c1);
        o2c1 = mul_by_13(s0c1) ^ mul_by_9(s1c1) ^ mul_by_14(s2c1) ^ mul_by_11(s3c1);
        o3c1 = mul_by_11(s0c1) ^ mul_by_13(s1c1) ^ mul_by_9(s2c1) ^ mul_by_14(s3c1);

        // ---- Column 2 ----
        o0c2 = mul_by_14(s0c2) ^ mul_by_11(s1c2) ^ mul_by_13(s2c2) ^ mul_by_9(s3c2);
        o1c2 = mul_by_9(s0c2) ^ mul_by_14(s1c2) ^ mul_by_11(s2c2) ^ mul_by_13(s3c2);
        o2c2 = mul_by_13(s0c2) ^ mul_by_9(s1c2) ^ mul_by_14(s2c2) ^ mul_by_11(s3c2);
        o3c2 = mul_by_11(s0c2) ^ mul_by_13(s1c2) ^ mul_by_9(s2c2) ^ mul_by_14(s3c2);

        // ---- Column 3 ----
        o0c3 = mul_by_14(s0c3) ^ mul_by_11(s1c3) ^ mul_by_13(s2c3) ^ mul_by_9(s3c3);
        o1c3 = mul_by_9(s0c3) ^ mul_by_14(s1c3) ^ mul_by_11(s2c3) ^ mul_by_13(s3c3);
        o2c3 = mul_by_13(s0c3) ^ mul_by_9(s1c3) ^ mul_by_14(s2c3) ^ mul_by_11(s3c3);
        o3c3 = mul_by_11(s0c3) ^ mul_by_13(s1c3) ^ mul_by_9(s2c3) ^ mul_by_14(s3c3);

        // Recombine all outputs back into 128-bit
        o_Data = {o0c0, o1c0, o2c0, o3c0,
                  o0c1, o1c1, o2c1, o3c1,
                  o0c2, o1c2, o2c2, o3c2,
                  o0c3, o1c3, o2c3, o3c3};
    end

endmodule

   