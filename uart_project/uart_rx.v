module uart_rx (
    input        clk,
    input        rst,
    input        rx,
    input [1:0]  parity_mode, // 00: none, 01: even, 10: odd
    output reg   data_valid,
    output reg [7:0] rx_data,
    output reg   parity_error
);
    parameter CLK_PER_BIT = 16;

    reg [7:0] clk_count = 0;
    reg [3:0] bit_index = 0;
    reg [9:0] data = 0;
    reg       rx_d1 = 1, rx_d2 = 1;
    reg       parity_bit;
    reg       parity_check;

    typedef enum {IDLE, START, DATA, PARITY, STOP} state_t;
    state_t state = IDLE;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            state <= IDLE;
            data_valid <= 0;
            parity_error <= 0;
            clk_count <= 0;
            bit_index <= 0;
            data <= 0;
            rx_d1 <= 1;
            rx_d2 <= 1;
        end else begin
            rx_d1 <= rx;
            rx_d2 <= rx_d1;

            case (state)
                IDLE: begin
                    data_valid <= 0;
                    parity_error <= 0;
                    if (rx_d2 == 0) begin
                        state <= START;
                        clk_count <= 0;
                    end
                end

                START: begin
                    if (clk_count == (CLK_PER_BIT/2)) begin
                        if (rx_d2 == 0) begin
                            clk_count <= 0;
                            bit_index <= 0;
                            state <= DATA;
                        end else begin
                            state <= IDLE;
                        end
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end

                DATA: begin
                    if (clk_count == CLK_PER_BIT - 1) begin
                        clk_count <= 0;
                        data[bit_index] <= rx_d2;
                        if (bit_index == 7) begin
                            if (parity_mode == 2'b00)
                                state <= STOP;
                            else
                                state <= PARITY;
                        end else begin
                            bit_index <= bit_index + 1;
                        end
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end

                PARITY: begin
                    if (clk_count == CLK_PER_BIT - 1) begin
                        clk_count <= 0;
                        parity_bit <= rx_d2;
                        rx_data <= data[7:0];

                        case (parity_mode)
                            2'b01: parity_check <= ~(^data[7:0]); // even
                            2'b10: parity_check <= ^data[7:0];   // odd
                            default: parity_check <= 1'b0;
                        endcase

                        state <= STOP;
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end

                STOP: begin
                    if (clk_count == CLK_PER_BIT - 1) begin
                        clk_count <= 0;
                        if (parity_mode != 2'b00) begin
                            parity_error <= (parity_bit != parity_check);
                        end
                        data_valid <= 1;
                        rx_data <= data[7:0];
                        state <= IDLE;
                    end else begin
                        clk_count <= clk_count + 1;
                    end
                end
            endcase
        end
    end
endmodule
