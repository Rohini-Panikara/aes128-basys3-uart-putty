/*odule inverse_shift_rows(
    input clk,
    input [127:0] i_Data, 
    output reg [127:0] o_Data = 128'd0
);
    always @(posedge clk) begin
        // Row 0: No shift
        o_Data[127:120] <= i_Data[127:120]; // s0
        o_Data[119:112] <= i_Data[95:88];   // s4
        o_Data[111:104] <= i_Data[63:56];   // s8
        o_Data[103:96]  <= i_Data[31:24];   // s12

        // Row 1: Shift RIGHT by 1
        o_Data[95:88]   <= i_Data[119:112]; // s1
        o_Data[87:80]   <= i_Data[87:80];   // s5
        o_Data[79:72]   <= i_Data[55:48];   // s9
        o_Data[71:64]   <= i_Data[23:16];   // s13

        // Row 2: Shift RIGHT by 2
        o_Data[63:56]   <= i_Data[111:104]; // s2
        o_Data[55:48]   <= i_Data[79:72];   // s6
        o_Data[47:40]   <= i_Data[47:40];   // s10
        o_Data[39:32]   <= i_Data[15:8];    // s14

        // Row 3: Shift RIGHT by 3
        o_Data[31:24]   <= i_Data[103:96];  // s3
        o_Data[23:16]   <= i_Data[71:64];   // s7
        o_Data[15:8]    <= i_Data[39:32];   // s11
        o_Data[7:0]     <= i_Data[7:0];     // s15
    end
endmodule
*/


module inverse_shift_rows(
    input clk,
    input  [127:0] i_Data,
    output reg [127:0] o_Data
);

   
    always @(posedge clk) begin
        // AES State matrix (column-major order)
        // [127:120] [95:88]  [63:56]  [31:24]
        // [119:112] [87:80]  [55:48]  [23:16]
        // [111:104] [79:72]  [47:40]  [15:8]
        // [103:96]  [71:64]  [39:32]  [7:0]

        // Row 0: no shift
        o_Data[127:120] <= i_Data[127:120];
        o_Data[95:88]   <= i_Data[95:88];
        o_Data[63:56]   <= i_Data[63:56];
        o_Data[31:24]   <= i_Data[31:24];

        // Row 1: shift RIGHT by 1 (or LEFT by 3)
        o_Data[119:112] <= i_Data[23:16];
        o_Data[87:80]   <= i_Data[119:112];
        o_Data[55:48]   <= i_Data[87:80];
        o_Data[23:16]   <= i_Data[55:48];

        // Row 2: shift RIGHT by 2
        o_Data[111:104] <= i_Data[47:40];
        o_Data[79:72]   <= i_Data[15:8];
        o_Data[47:40]   <= i_Data[111:104];
        o_Data[15:8]    <= i_Data[79:72];

        // Row 3: shift RIGHT by 3 (or LEFT by 1)
        o_Data[103:96]  <= i_Data[71:64];
        o_Data[71:64]   <= i_Data[39:32];
        o_Data[39:32]   <= i_Data[7:0];
        o_Data[7:0]     <= i_Data[103:96];
    end

endmodule






