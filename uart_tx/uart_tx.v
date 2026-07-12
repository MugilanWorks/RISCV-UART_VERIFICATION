module uart_tx (
    input       clk,
    input       rst,
    input       tx_start,
    input [7:0] tx_data,
    output reg  tx,
    output reg  busy
);

    parameter CLK_PER_BIT = 16;
    reg [3:0] bit_index = 0;
    reg [7:0] data = 0;
    reg [7:0] clk_count = 0;
    reg [9:0] tx_shift = 10'b1111111111;

    typedef enum {IDLE, START, DATA, STOP} state_t;
    state_t state = IDLE;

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
                        state <= START;
                        data <= tx_data;
                        busy <= 1;
                        clk_count <= 0;
                        tx_shift <= {1'b1, data, 1'b0}; // stop, data, start
                        bit_index <= 0;
                    end
                end
                START, DATA, STOP: begin
                    if (clk_count < CLK_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        tx <= tx_shift[bit_index];
                        bit_index <= bit_index + 1;
                        if (bit_index == 9)
                            state <= IDLE;
                    end
                end
            endcase
        end
    end
endmodule
