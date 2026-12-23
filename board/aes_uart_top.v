//============================================================================
// aes_uart_top.v  -  Basys 3 top level for AES_TOP (encryption + decryption)
//                    controlled from PuTTY over the USB-UART.
//
// PuTTY (115200 baud, 8N1, flow control None):
//
//     AES-128 ON BASYS 3
//     KEY: 000102030405060708090a0b0c0d0e0f     <- you type / paste 32 hex
//     PT : 00112233445566778899aabbccddeeff     <- you type / paste 32 hex
//     CT : 69c4e0d86a7b0430d8cdb78070b4c55a     <- encryption output
//     DEC: 00112233445566778899aabbccddeeff     <- decryption output
//     KEY:                                      <- ready for next input
//
// - Only 0-9 a-f A-F are accepted; spaces / Enter / other keys are ignored.
// - Typed hex characters are echoed back to PuTTY.
// - btnC = reset.
// - LEDs: LD0 = waiting for key, LD1 = waiting for plaintext,
//         LD2 = AES running,     LD3 = result printed,
//         LD4 = decryption check OK (DEC == PT),
//         LD8-LD15 = last byte of ciphertext.
//
// AES_TOP has no start/done signals and is a pipeline (CT valid 41 clocks,
// DEC valid 52 clocks after the inputs settle).  So this wrapper holds the
// key and plaintext constant, waits WAIT_CYCLES clocks, then samples both
// outputs.  WAIT_CYCLES = 1024 (about 10 us) is far more than needed.
//============================================================================
module aes_uart_top #(
    parameter CLK_FREQ    = 100_000_000,
    parameter BAUD        = 115_200,
    parameter WAIT_CYCLES = 1024
)(
    input  wire        clk,      // 100 MHz, pin W5
    input  wire        btnC,     // reset,   pin U18
    input  wire        RsRx,     // UART from PC, pin B18
    output wire        RsTx,     // UART to PC,   pin A18
    output wire [15:0] led
);
    localparam CLKS_PER_BIT = CLK_FREQ / BAUD;

    //------------------------------------------------------------------------
    // Reset synchronizer
    //------------------------------------------------------------------------
    reg [1:0] rst_sync;
    always @(posedge clk) rst_sync <= {rst_sync[0], btnC};
    wire rst = rst_sync[1];

    //------------------------------------------------------------------------
    // UART
    //------------------------------------------------------------------------
    wire [7:0] rx_data;
    wire       rx_valid;
    reg  [7:0] tx_data;
    reg        tx_go;
    wire       tx_busy;

    uart_rx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_rx (
        .clk(clk), .rst(rst), .rx(RsRx),
        .rx_data(rx_data), .rx_valid(rx_valid)
    );

    uart_tx #(.CLKS_PER_BIT(CLKS_PER_BIT)) u_tx (
        .clk(clk), .rst(rst), .tx_start(tx_go), .tx_data(tx_data),
        .tx(RsTx), .tx_busy(tx_busy)
    );

    // tx_busy rises one clock after tx_go, so block one extra cycle
    wire can_send = !tx_busy && !tx_go;

    //------------------------------------------------------------------------
    // 64-byte receive FIFO (keeps characters that arrive while the board is
    // printing - needed when you paste a key into PuTTY)
    //------------------------------------------------------------------------
    reg  [7:0] fifo_mem [0:63];
    reg  [5:0] wr_ptr, rd_ptr;
    reg  [6:0] fifo_cnt;
    wire       fifo_empty = (fifo_cnt == 7'd0);
    wire       fifo_full  = (fifo_cnt == 7'd64);
    wire [7:0] fifo_dout  = fifo_mem[rd_ptr];
    wire       fifo_rd;                               // driven by FSM below

    always @(posedge clk) begin
        if (rst) begin
            wr_ptr   <= 6'd0;
            rd_ptr   <= 6'd0;
            fifo_cnt <= 7'd0;
        end else begin
            if (rx_valid && !fifo_full) begin
                fifo_mem[wr_ptr] <= rx_data;
                wr_ptr <= wr_ptr + 1'b1;
            end
            if (fifo_rd && !fifo_empty)
                rd_ptr <= rd_ptr + 1'b1;
            case ({rx_valid && !fifo_full, fifo_rd && !fifo_empty})
                2'b10:   fifo_cnt <= fifo_cnt + 1'b1;
                2'b01:   fifo_cnt <= fifo_cnt - 1'b1;
                default: fifo_cnt <= fifo_cnt;
            endcase
        end
    end

    //------------------------------------------------------------------------
    // YOUR AES DESIGN
    //------------------------------------------------------------------------
    reg  [127:0] key_reg, pt_reg;
    wire [127:0] ct_out, dec_out;

    AES_TOP u_aes (
        .clk                   (clk),
        .i_key                 (key_reg),
        .i_Plain_Text          (pt_reg),
        .o_Cipher_Text         (ct_out),
        .o_Recovered_Plain_Text(dec_out)
    );

    //------------------------------------------------------------------------
    // Helper functions
    //------------------------------------------------------------------------
    function is_hex;
        input [7:0] c;
        is_hex = (c >= "0" && c <= "9") || (c >= "a" && c <= "f") ||
                 (c >= "A" && c <= "F");
    endfunction

    function [3:0] hex2nib;
        input [7:0] c;
        if (c >= "0" && c <= "9")      hex2nib = c - "0";
        else if (c >= "a" && c <= "f") hex2nib = c - "a" + 4'd10;
        else                           hex2nib = c - "A" + 4'd10;
    endfunction

    function [7:0] nib2hex;
        input [3:0] n;
        nib2hex = (n < 4'd10) ? ("0" + n) : ("a" + n - 4'd10);
    endfunction

    // Prompt strings (8'h0d = carriage return, 8'h0a = line feed)
    localparam M_BANNER = 3'd0, M_KEY = 3'd1, M_PT = 3'd2, M_CT = 3'd3,
               M_DEC = 3'd4;
    localparam [8*22-1:0] STR_BANNER = {8'h0d,8'h0a,8'h0d,8'h0a,"AES-128 ON BASYS 3"};
    localparam [8*7-1:0]  STR_KEY    = {8'h0d,8'h0a,"KEY: "};
    localparam [8*7-1:0]  STR_PT     = {8'h0d,8'h0a,"PT : "};
    localparam [8*7-1:0]  STR_CT     = {8'h0d,8'h0a,"CT : "};
    localparam [8*7-1:0]  STR_DEC    = {8'h0d,8'h0a,"DEC: "};

    function [7:0] msg_char;                  // returns 0 at end of string
        input [2:0] id;
        input [4:0] idx;
        begin
            msg_char = 8'h00;
            case (id)
                M_BANNER: if (idx < 22) msg_char = STR_BANNER[8*(21-idx) +: 8];
                M_KEY:    if (idx < 7)  msg_char = STR_KEY[8*(6-idx) +: 8];
                M_PT:     if (idx < 7)  msg_char = STR_PT[8*(6-idx) +: 8];
                M_CT:     if (idx < 7)  msg_char = STR_CT[8*(6-idx) +: 8];
                default:  if (idx < 7)  msg_char = STR_DEC[8*(6-idx) +: 8];
            endcase
        end
    endfunction

    //------------------------------------------------------------------------
    // Main FSM
    //------------------------------------------------------------------------
    localparam S_PRINT  = 3'd0,   // send a prompt string
               S_GETKEY = 3'd1,   // collect 32 hex chars of key
               S_GETPT  = 3'd2,   // collect 32 hex chars of plaintext
               S_WAIT   = 3'd3,   // let AES_TOP pipeline settle
               S_SENDHX = 3'd4;   // send 32 hex chars of hex_reg

    reg [2:0]   state, ret_state;
    reg [2:0]   msg_id;
    reg [4:0]   msg_idx;
    reg [5:0]   nib_cnt;
    reg [15:0]  wait_cnt;
    reg [127:0] ct_reg, dec_reg, hex_reg;
    reg         sending_dec;      // 0 = printing CT, 1 = printing DEC
    reg         echo_pend;
    reg [7:0]   echo_char;
    reg         result_shown;
    reg         dec_ok;

    wire [7:0] cur_msg_char = msg_char(msg_id, msg_idx);

    assign fifo_rd = (state == S_GETKEY || state == S_GETPT) &&
                     !fifo_empty && !echo_pend;

    always @(posedge clk) begin
        if (rst) begin
            state        <= S_PRINT;
            ret_state    <= S_GETKEY;     // banner -> KEY prompt -> get key
            msg_id       <= M_BANNER;
            msg_idx      <= 5'd0;
            nib_cnt      <= 6'd0;
            wait_cnt     <= 16'd0;
            key_reg      <= 128'd0;
            pt_reg       <= 128'd0;
            ct_reg       <= 128'd0;
            dec_reg      <= 128'd0;
            hex_reg      <= 128'd0;
            sending_dec  <= 1'b0;
            tx_go        <= 1'b0;
            tx_data      <= 8'd0;
            echo_pend    <= 1'b0;
            echo_char    <= 8'd0;
            result_shown <= 1'b0;
            dec_ok       <= 1'b0;
        end else begin
            tx_go <= 1'b0;

            // echo typed hex characters (S_PRINT waits for this to clear)
            if (echo_pend && can_send) begin
                tx_data   <= echo_char;
                tx_go     <= 1'b1;
                echo_pend <= 1'b0;
            end

            case (state)
            //----------------------------------------------------------------
            S_PRINT: begin
                if (!echo_pend && can_send) begin
                    if (cur_msg_char == 8'h00) begin
                        msg_idx <= 5'd0;
                        nib_cnt <= 6'd0;
                        if (msg_id == M_BANNER)
                            msg_id <= M_KEY;              // banner -> KEY:
                        else
                            state <= ret_state;
                    end else begin
                        tx_data <= cur_msg_char;
                        tx_go   <= 1'b1;
                        msg_idx <= msg_idx + 1'b1;
                    end
                end
            end
            //----------------------------------------------------------------
            S_GETKEY: begin
                if (fifo_rd && is_hex(fifo_dout)) begin
                    key_reg      <= {key_reg[123:0], hex2nib(fifo_dout)};
                    echo_char    <= fifo_dout;
                    echo_pend    <= 1'b1;
                    result_shown <= 1'b0;
                    if (nib_cnt == 6'd31) begin
                        msg_id    <= M_PT;
                        msg_idx   <= 5'd0;
                        ret_state <= S_GETPT;
                        state     <= S_PRINT;
                    end else
                        nib_cnt <= nib_cnt + 1'b1;
                end
            end
            //----------------------------------------------------------------
            S_GETPT: begin
                if (fifo_rd && is_hex(fifo_dout)) begin
                    pt_reg    <= {pt_reg[123:0], hex2nib(fifo_dout)};
                    echo_char <= fifo_dout;
                    echo_pend <= 1'b1;
                    if (nib_cnt == 6'd31) begin
                        wait_cnt <= 16'd0;
                        state    <= S_WAIT;
                    end else
                        nib_cnt <= nib_cnt + 1'b1;
                end
            end
            //----------------------------------------------------------------
            S_WAIT: begin                 // key_reg / pt_reg held constant
                if (wait_cnt == WAIT_CYCLES - 1) begin
                    ct_reg      <= ct_out;
                    dec_reg     <= dec_out;
                    hex_reg     <= ct_out;
                    dec_ok      <= (dec_out == pt_reg);
                    sending_dec <= 1'b0;
                    msg_id      <= M_CT;
                    msg_idx     <= 5'd0;
                    ret_state   <= S_SENDHX;
                    state       <= S_PRINT;
                end else
                    wait_cnt <= wait_cnt + 1'b1;
            end
            //----------------------------------------------------------------
            S_SENDHX: begin
                if (can_send) begin
                    if (nib_cnt == 6'd32) begin
                        nib_cnt <= 6'd0;
                        msg_idx <= 5'd0;
                        state   <= S_PRINT;
                        if (!sending_dec) begin   // CT done -> print DEC
                            sending_dec <= 1'b1;
                            hex_reg     <= dec_reg;
                            msg_id      <= M_DEC;
                            ret_state   <= S_SENDHX;
                        end else begin            // DEC done -> next KEY
                            result_shown <= 1'b1;
                            msg_id       <= M_KEY;
                            ret_state    <= S_GETKEY;
                        end
                    end else begin
                        tx_data <= nib2hex(hex_reg[127:124]);
                        tx_go   <= 1'b1;
                        hex_reg <= {hex_reg[123:0], 4'h0};
                        nib_cnt <= nib_cnt + 1'b1;
                    end
                end
            end
            default: state <= S_PRINT;
            endcase
        end
    end

    //------------------------------------------------------------------------
    // LEDs
    //------------------------------------------------------------------------
    assign led[0]    = (state == S_GETKEY);
    assign led[1]    = (state == S_GETPT);
    assign led[2]    = (state == S_WAIT);
    assign led[3]    = result_shown;
    assign led[4]    = result_shown & dec_ok;
    assign led[7:5]  = 3'b000;
    assign led[15:8] = ct_reg[7:0];

endmodule
