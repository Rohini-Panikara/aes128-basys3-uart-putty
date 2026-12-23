module inverse_round(
input clk,
input  [127:0] i_Data,
    input  [127:0] i_key,
    output [127:0] o_Data
);
    wire [127:0] s1, s2,s3,s4;

        // 1. Inverse ShiftRows
        inverse_shift_rows U1 (
            .clk(clk),
            .i_Data(i_Data),
            .o_Data(s1)
        );
    
        // 2. Inverse SubBytes
        inverse_sub_bytes U2 (
            .clk(clk),
            .i_Data(s1),
            .o_Data(s2)
        );
    
        // 3. AddRoundKey
        assign s3 = s2 ^ i_key;
    
        // 4. Inverse MixColumns
        inverse_mix_columns U3 (
            .clk(clk),
            .i_Data(s3),
            .o_Data(s4)
        );
    
        // Final output
        assign o_Data = s4;
    
    endmodule

