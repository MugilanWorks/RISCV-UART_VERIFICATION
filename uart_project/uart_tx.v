module uart_tx (
    input        clk,
    input        rst,
    input        tx_start,
    input [7:0]  tx_data,
    input [1:0]  parity_mode, // 00: none, 01: even, 10: odd
    output reg   tx,
    output reg   busy
);
    parameter CLK_PER_BIT = 16;

    reg [3:0] bit_index = 0;
    reg [10:0] tx_shift = 11'b11111111111; // max 11 bits: start + 8 data + parity + stop
    reg [7:0] clk_count = 0;

    typedef enum {IDLE, TRANSFER} state_t;
    state_t state = IDLE;

    reg parity_bit;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx <= 1'b1;
            busy <= 0;
            clk_count <= 0;
            bit_index <= 0;
            state <= IDLE;
        end else begin
            case (state)
                IDLE: begin
                    tx <= 1;
                    busy <= 0;
                    if (tx_start) begin
                        busy <= 1;

                        // Compute parity
                        case (parity_mode)
                            2'b01: parity_bit = ~(^tx_data); // even
                            2'b10: parity_bit = ^tx_data;    // odd
                            default: parity_bit = 1'b0;
                        endcase

                        // Construct tx_shift
                        case (parity_mode)
                            2'b01, 2'b10: // With parity
                                tx_shift <= {1'b1, parity_bit, tx_data, 1'b0}; // stop, parity, data, start
                            default:      // No parity
                                tx_shift <= {1'b1, tx_data, 1'b0}; // stop, data, start
                        endcase

                        bit_index <= 0;
                        clk_count <= 0;
                        state <= TRANSFER;
                    end
                end

                TRANSFER: begin
                    if (clk_count < CLK_PER_BIT - 1) begin
                        clk_count <= clk_count + 1;
                    end else begin
                        clk_count <= 0;
                        tx <= tx_shift[bit_index];
                        bit_index <= bit_index + 1;

                        if (((parity_mode == 2'b00) && (bit_index == 9)) || // 10 bits
                            ((parity_mode != 2'b00) && (bit_index == 10))) begin // 11 bits
                            state <= IDLE;
                            busy <= 0;
                        end
                    end
                end
            endcase
        end
    end
endmodule
