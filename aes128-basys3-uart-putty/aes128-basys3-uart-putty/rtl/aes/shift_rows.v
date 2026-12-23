
   
/*

module shift_rows(
    input clk,
    input  [127:0] i_Data,
    output reg [127:0] o_Data
);

    always @(posedge clk) begin
        // Row 0 (no shift)
        o_Data[127:120] <= i_Data[127:120];  // b0
        o_Data[95:88]   <= i_Data[95:88];    // b4
        o_Data[63:56]   <= i_Data[63:56];    // b8
        o_Data[31:24]   <= i_Data[31:24];    // b12

        // Row 1 (left shift by 1)
        o_Data[119:112] <= i_Data[87:80];    // b5
        o_Data[87:80]   <= i_Data[55:48];    // b9
        o_Data[55:48]   <= i_Data[23:16];    // b13
        o_Data[23:16]   <= i_Data[119:112];  // b1

        // Row 2 (left shift by 2)
        o_Data[111:104] <= i_Data[47:40];    // b10
        o_Data[79:72]   <= i_Data[15:8];     // b14
        o_Data[47:40]   <= i_Data[111:104];  // b2
        o_Data[15:8]    <= i_Data[79:72];    // b6

        // Row 3 (left shift by 3)
        o_Data[103:96]  <= i_Data[7:0];      // b15
        o_Data[71:64]   <= i_Data[103:96];   // b3
        o_Data[39:32]   <= i_Data[71:64];    // b7
        o_Data[7:0]     <= i_Data[39:32];    // b11
    end

endmodule




module shift_rows(
    input  clk,
    input  [127:0] i_Data,
    output reg [127:0] o_Data = 128'b0
);

    always @(posedge clk) begin
        // AES state arranged as:
        // [b0  b4  b8  b12]
        // [b1  b5  b9  b13]
        // [b2  b6  b10 b14]
        // [b3  b7  b11 b15]

        // Row 0 ? No shift
        o_Data[127:120] <= i_Data[127:120]; // b0
        o_Data[119:112] <= i_Data[119:112]; // b4
        o_Data[111:104] <= i_Data[111:104]; // b8
        o_Data[103:96]  <= i_Data[103:96];  // b12

        // Row 1 ? Left shift by 1 byte
        o_Data[95:88]   <= i_Data[87:80];   // b5
        o_Data[87:80]   <= i_Data[79:72];   // b9
        o_Data[79:72]   <= i_Data[71:64];   // b13
        o_Data[71:64]   <= i_Data[95:88];   // b1

        // Row 2 ? Left shift by 2 bytes
        o_Data[63:56]   <= i_Data[47:40];   // b10
        o_Data[55:48]   <= i_Data[39:32];   // b14
        o_Data[47:40]   <= i_Data[63:56];   // b2
        o_Data[39:32]   <= i_Data[55:48];   // b6

        // Row 3 ? Left shift by 3 bytes (same as right shift by 1)
        o_Data[31:24]   <= i_Data[15:8];    // b15
        o_Data[23:16]   <= i_Data[31:24];   // b3
        o_Data[15:8]    <= i_Data[23:16];   // b7
        o_Data[7:0]     <= i_Data[7:0];     // b11
    end

endmodule

*/


module shift_rows(
    input        clk,
    input  [127:0] i_Data,
    output reg [127:0] o_Data
);

    always @(posedge clk) begin
        // Row 0: no shift
        o_Data[127:120] <= i_Data[127:120];
        o_Data[95:88]   <= i_Data[95:88];
        o_Data[63:56]   <= i_Data[63:56];
        o_Data[31:24]   <= i_Data[31:24];

        // Row 1: shift left by 1 byte
        o_Data[119:112] <= i_Data[87:80];
        o_Data[87:80]   <= i_Data[55:48];
        o_Data[55:48]   <= i_Data[23:16];
        o_Data[23:16]   <= i_Data[119:112];

        // Row 2: shift left by 2 bytes
        o_Data[111:104] <= i_Data[47:40];
        o_Data[79:72]   <= i_Data[15:8];
        o_Data[47:40]   <= i_Data[111:104];
        o_Data[15:8]    <= i_Data[79:72];

        // Row 3: shift left by 3 bytes
        o_Data[103:96]  <= i_Data[7:0];
        o_Data[71:64]   <= i_Data[103:96];
        o_Data[39:32]   <= i_Data[71:64];
        o_Data[7:0]     <= i_Data[39:32];
    end
endmodule

























































































