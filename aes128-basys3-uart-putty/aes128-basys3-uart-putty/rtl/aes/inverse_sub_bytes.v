module inverse_sub_bytes(
    input clk,
    input [127:0] i_Data,
    output [127:0] o_Data
);
    wire [7:0] tmp[15:0];

    inverse_sbox Inv_S_Box_0  (.i_Data(i_Data[127:120]), .o_Data(tmp[0]));
    inverse_sbox Inv_S_Box_1  (.i_Data(i_Data[119:112]), .o_Data(tmp[1]));
    inverse_sbox Inv_S_Box_2  (.i_Data(i_Data[111:104]), .o_Data(tmp[2]));
    inverse_sbox Inv_S_Box_3  (.i_Data(i_Data[103:96]),  .o_Data(tmp[3]));
    inverse_sbox Inv_S_Box_4  (.i_Data(i_Data[95:88]),   .o_Data(tmp[4]));
    inverse_sbox Inv_S_Box_5  (.i_Data(i_Data[87:80]),   .o_Data(tmp[5]));
    inverse_sbox Inv_S_Box_6  (.i_Data(i_Data[79:72]),   .o_Data(tmp[6]));
    inverse_sbox Inv_S_Box_7  (.i_Data(i_Data[71:64]),   .o_Data(tmp[7]));
    inverse_sbox Inv_S_Box_8  (.i_Data(i_Data[63:56]),   .o_Data(tmp[8]));
    inverse_sbox Inv_S_Box_9  (.i_Data(i_Data[55:48]),   .o_Data(tmp[9]));
    inverse_sbox Inv_S_Box_10 (.i_Data(i_Data[47:40]),   .o_Data(tmp[10]));
    inverse_sbox Inv_S_Box_11 (.i_Data(i_Data[39:32]),   .o_Data(tmp[11]));
    inverse_sbox Inv_S_Box_12 (.i_Data(i_Data[31:24]),   .o_Data(tmp[12]));
    inverse_sbox Inv_S_Box_13 (.i_Data(i_Data[23:16]),   .o_Data(tmp[13]));
    inverse_sbox Inv_S_Box_14 (.i_Data(i_Data[15:8]),    .o_Data(tmp[14]));
    inverse_sbox Inv_S_Box_15 (.i_Data(i_Data[7:0]),     .o_Data(tmp[15]));

    assign o_Data = {tmp[0], tmp[1], tmp[2], tmp[3],
                     tmp[4], tmp[5], tmp[6], tmp[7],
                     tmp[8], tmp[9], tmp[10], tmp[11],
                     tmp[12], tmp[13], tmp[14], tmp[15]};
endmodule


    

