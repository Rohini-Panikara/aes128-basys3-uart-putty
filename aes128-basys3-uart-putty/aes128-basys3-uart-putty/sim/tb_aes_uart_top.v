//============================================================================
// tb_aes_uart_top.v  -  Simulates PuTTY talking to the board (with AES_TOP).
// Sends KEY + PT as hex characters over UART, captures what the FPGA sends
// back, and checks ciphertext (FIPS-197) and decrypted text (= plaintext).
// A fast baud (CLKS_PER_BIT = 16) is used only to keep simulation short.
//============================================================================
`timescale 1ns/1ps
module tb_aes_uart_top;
    localparam CLK_FREQ = 100_000_000;
    localparam BAUD     = CLK_FREQ / 16;     // 16 clocks per bit in sim
    localparam BIT_T    = 16 * 10;           // ns per bit (10 ns clock)

    reg  clk = 0, btnC = 1, RsRx = 1;
    wire RsTx;
    wire [15:0] led;

    always #5 clk = ~clk;

    aes_uart_top #(.CLK_FREQ(CLK_FREQ), .BAUD(BAUD)) dut (
        .clk(clk), .btnC(btnC), .RsRx(RsRx), .RsTx(RsTx), .led(led)
    );

    // ---- "PuTTY" sending a character ----
    task send_byte(input [7:0] b);
        integer i;
        begin
            RsRx = 0; #(BIT_T);                       // start bit
            for (i = 0; i < 8; i = i + 1) begin
                RsRx = b[i]; #(BIT_T);
            end
            RsRx = 1; #(BIT_T);                       // stop bit
        end
    endtask

    task send_string(input [8*40-1:0] s, input integer n);
        integer k;
        for (k = n-1; k >= 0; k = k - 1) send_byte(s[8*k +: 8]);
    endtask

    // ---- "PuTTY screen": capture everything the FPGA transmits ----
    reg [8*400-1:0] screen = 0;
    integer         nchars = 0;
    reg [7:0]       rxb;
    reg [8*32-1:0]  ct_cap = 0, dec_cap = 0;
    integer         cap_cnt = 0;
    reg             cap_dec = 0;
    reg             ct_ready = 0;
    integer         j;
    always begin
        @(negedge RsTx);
        #(BIT_T/2);                                    // middle of start bit
        for (j = 0; j < 8; j = j + 1) begin
            #(BIT_T); rxb[j] = RsTx;
        end
        #(BIT_T);
        screen = {screen[8*399-1:0], rxb};
        nchars = nchars + 1;
        // capture the 32 characters printed after "CT : " and "DEC: "
        if (cap_cnt > 0) begin
            if (cap_dec) dec_cap = {dec_cap[8*31-1:0], rxb};
            else         ct_cap  = {ct_cap[8*31-1:0], rxb};
            cap_cnt = cap_cnt - 1;
            if (cap_cnt == 0 && cap_dec) ct_ready = 1;
        end else if (screen[8*5-1:0] == "CT : ") begin
            cap_cnt = 32; cap_dec = 0;
        end else if (screen[8*5-1:0] == "DEC: ") begin
            cap_cnt = 32; cap_dec = 1;
        end
        if (rxb == 8'h0d) ;                            // ignore CR
        else if (rxb == 8'h0a) $write("\n");
        else $write("%c", rxb);
    end

    // ---- test ----
    reg [8*32-1:0] ct_text;
    integer        errors = 0;

    function [8*32-1:0] to_lower(input [8*32-1:0] s);   // DEC is printed in lower case
        integer q;
        begin
            to_lower = s;
            for (q = 0; q < 32; q = q + 1)
                if (s[8*q +: 8] >= "A" && s[8*q +: 8] <= "F")
                    to_lower[8*q +: 8] = s[8*q +: 8] + 8'd32;
        end
    endfunction

    task run_vector(input [8*32-1:0] key_hex, input [8*32-1:0] pt_hex,
                    input [8*32-1:0] exp_hex);
        begin
            ct_ready = 0;
            send_string(key_hex, 32);           // pasted at full speed
            send_byte(" ");                     // ignored character
            send_byte(8'h0d);                   // Enter (ignored)
            send_string(pt_hex, 32);
            wait (ct_ready);
            wait (dut.state == 3'd1);           // back to waiting for key
            ct_text = ct_cap;
            if (ct_text === exp_hex)
                $display("\n   >> PASS: ciphertext = %s", ct_text);
            else begin
                $display("\n   >> FAIL: CT got %s expected %s", ct_text, exp_hex);
                errors = errors + 1;
            end
            if (dec_cap === to_lower(pt_hex))
                $display("   >> PASS: decrypted  = %s", dec_cap);
            else begin
                $display("   >> FAIL: DEC got %s expected %s", dec_cap, pt_hex);
                errors = errors + 1;
            end
        end
    endtask

    initial begin
        #200 btnC = 0;
        wait (dut.state == 3'd1);                   // waiting for key
        // FIPS-197 Appendix C.1
        run_vector("000102030405060708090a0b0c0d0e0f",
                   "00112233445566778899aabbccddeeff",
                   "69c4e0d86a7b0430d8cdb78070b4c55a");
        // FIPS-197 Appendix B (typed in upper case to test the parser)
        run_vector("2B7E151628AED2A6ABF7158809CF4F3C",
                   "3243F6A8885A308D313198A2E0370734",
                   "3925841d02dc09fbdc118597196a0b32");
        $display("\n==== %0s (%0d errors) ====", errors ? "TEST FAILED" : "ALL TESTS PASSED", errors);
        $finish;
    end

    initial begin
        #50_000_000;
        $display("TIMEOUT");
        $finish;
    end
endmodule
