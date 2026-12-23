
module inverse_last_round(
    input clk,
    input  [127:0] i_Data,
    input  [127:0] i_key,
    output [127:0] o_Data
);
    wire [127:0] s1, s2;

    inverse_sub_bytes isb(.clk(clk),.i_Data(i_Data), .o_Data(s1));
    inverse_shift_rows isr(.clk(clk),.i_Data(s1), .o_Data(s2));

    assign o_Data = s2 ^ i_key;  // simple XOR with round key
endmodule

   
