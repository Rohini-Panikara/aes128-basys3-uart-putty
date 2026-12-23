//============================================================================
// uart_rx.v  -  UART receiver, 8N1
// CLKS_PER_BIT = clock_frequency / baud_rate   (100 MHz / 115200 = 868)
//============================================================================
module uart_rx #(
    parameter CLKS_PER_BIT = 868
)(
    input  wire       clk,
    input  wire       rst,
    input  wire       rx,          // serial input from PC (Basys 3 pin B18)
    output reg  [7:0] rx_data,     // received byte
    output reg        rx_valid     // 1-clock pulse when rx_data is valid
);
    localparam S_IDLE  = 2'd0,
               S_START = 2'd1,
               S_DATA  = 2'd2,
               S_STOP  = 2'd3;

    // two-flop synchronizer (rx comes from another clock domain)
    reg rx_s1, rx_s2;
    always @(posedge clk) begin
        rx_s1 <= rx;
        rx_s2 <= rx_s1;
    end

    reg [1:0]  state;
    reg [15:0] clk_cnt;
    reg [2:0]  bit_idx;
    reg [7:0]  shift;

    always @(posedge clk) begin
        if (rst) begin
            state    <= S_IDLE;
            clk_cnt  <= 16'd0;
            bit_idx  <= 3'd0;
            shift    <= 8'd0;
            rx_data  <= 8'd0;
            rx_valid <= 1'b0;
        end else begin
            rx_valid <= 1'b0;
            case (state)
                S_IDLE: begin
                    clk_cnt <= 16'd0;
                    bit_idx <= 3'd0;
                    if (rx_s2 == 1'b0)              // falling edge = start bit
                        state <= S_START;
                end
                S_START: begin                      // check middle of start bit
                    if (clk_cnt == (CLKS_PER_BIT-1)/2) begin
                        clk_cnt <= 16'd0;
                        state   <= (rx_s2 == 1'b0) ? S_DATA : S_IDLE;
                    end else
                        clk_cnt <= clk_cnt + 1'b1;
                end
                S_DATA: begin                       // sample middle of each bit
                    if (clk_cnt == CLKS_PER_BIT-1) begin
                        clk_cnt        <= 16'd0;
                        shift[bit_idx] <= rx_s2;    // LSB first
                        if (bit_idx == 3'd7)
                            state <= S_STOP;
                        else
                            bit_idx <= bit_idx + 1'b1;
                    end else
                        clk_cnt <= clk_cnt + 1'b1;
                end
                S_STOP: begin
                    if (clk_cnt == CLKS_PER_BIT-1) begin
                        clk_cnt  <= 16'd0;
                        rx_data  <= shift;
                        rx_valid <= 1'b1;
                        state    <= S_IDLE;
                    end else
                        clk_cnt <= clk_cnt + 1'b1;
                end
            endcase
        end
    end
endmodule
