

module last_round(
  clk,
  i_Data,
  i_key,
  o_Data
  );


  input clk;
  input [127:0] i_Data;
  input [127:0] i_key;
  
  output reg [127:0] o_Data;

  wire [127:0] w_Sub_Data_Out;
  wire [127:0] w_Shift_Data_Out;

    // ----------------------------
    // 1. SubBytes stage
    // ----------------------------
    sub_bytes u_sub_bytes (
        .clk(clk),
        .i_Data(i_Data),
        .o_Data(w_Sub_Data_Out)
    );

    // ----------------------------
    // 2. ShiftRows stage
    // ----------------------------
    shift_rows u_shift_rows (
        .clk(clk),
        .i_Data(w_Sub_Data_Out),
        .o_Data(w_Shift_Data_Out)
    );

    // ----------------------------
    // 3. AddRoundKey (direct XOR)
    // ----------------------------
    always @(posedge clk) begin
        o_Data <= w_Shift_Data_Out ^ i_key;
    end

endmodule
