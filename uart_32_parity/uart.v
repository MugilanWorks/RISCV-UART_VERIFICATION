// uart_tx.v
module uart_tx #(
    parameter CLK_PER_BIT = 16,
    parameter DATA_WIDTH = 32,
    parameter PARITY_EN = 1,
    parameter PARITY_TYPE = 0  // 0 = Even, 1 = Odd
)(
    input                   clk,
    input                   rst,
    input                   tx_start,
    input      [DATA_WIDTH-1:0] tx_data,
    output  reg             tx,
    output  reg             busy
);
    reg [$clog2(DATA_WIDTH+3)-1:0] bit_index = 0;
    reg [DATA_WIDTH-1:0] data = 0;
    reg [$clog2(CLK_PER_BIT+1)-1:0] clk_count = 0;
    reg [DATA_WIDTH+2:0] tx_shift = {DATA_WIDTH+3{1'b1}};
    reg parity_bit;

    typedef enum {IDLE, TRANSFER} state_t;
    state_t state = IDLE;

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            tx        <= 1'b1;
            busy      <= 0;
            clk_count <= 0;
            bit_index <= 0;
            state     <= IDLE;
        end else begin
            case (state)
                IDLE: begin
                    tx   <= 1;
                    busy <= 0;
                    if (tx_start) begin
                        parity_bit <= ^tx_data ^ PARITY_TYPE;
                        tx_shift   <= {1'b1, (PARITY_EN ? parity_bit : 1'b0), tx_data, 1'b0};
                        busy      <= 1;
                        bit_index <= 0;
                        clk_count <= 0;
                        state     <= TRANSFER;
                        tx        <= 1'b0; // Start bit
                    end
                end
                TRANSFER: begin
                    if (clk_count < CLK_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        bit_index <= bit_index + 1;
                        if (bit_index < DATA_WIDTH + (PARITY_EN ? 2 : 1)) begin
                            tx <= tx_shift[bit_index + 1];
                        end else begin
                            state <= IDLE;
                        end
                    end
                end
            endcase
        end
    end
endmodule


// uart_rx.v
module uart_rx #(
    parameter CLK_PER_BIT = 16,
    parameter DATA_WIDTH = 32,
    parameter PARITY_EN = 1,
    parameter PARITY_TYPE = 0
)(
    input                   clk,
    input                   rst,
    input                   rx,
    output  reg [DATA_WIDTH-1:0] rx_data,
    output  reg             rx_valid,
    output  reg             parity_error
);
    reg [$clog2(DATA_WIDTH+2)-1:0] bit_index = 0;
    reg [$clog2(CLK_PER_BIT+1)-1:0] clk_count = 0;
    reg [DATA_WIDTH-1:0] rx_shift = 0;
    reg                  receiving = 0;
    reg                  start_check = 0;
    reg                  parity_bit = 0;

    // Double synchronize RX input
    reg rx_sync1 = 1, rx_sync2 = 1;
    always @(posedge clk) begin
        rx_sync1 <= rx;
        rx_sync2 <= rx_sync1;
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_valid      <= 0;
            rx_data       <= 0;
            rx_shift      <= 0;
            receiving     <= 0;
            start_check   <= 0;
            clk_count     <= 0;
            bit_index     <= 0;
            parity_bit    <= 0;
            parity_error  <= 0;
        end else begin
            rx_valid <= 0;

            if (!receiving) begin
                if (rx_sync2 == 1'b0) begin
                    receiving   <= 1;
                    start_check <= 1;
                    clk_count   <= CLK_PER_BIT / 2;
                    bit_index   <= 0;
                end
            end else begin
                if (clk_count != 0) clk_count <= clk_count - 1;
                else begin
                    if (start_check) begin
                        start_check <= 0;
                        if (rx_sync2 != 1'b0)
                            receiving <= 0;
                        else
                            clk_count <= CLK_PER_BIT - 1;
                    end else begin
                        if (bit_index < DATA_WIDTH) begin
                            rx_shift[bit_index] <= rx_sync2;
                            bit_index <= bit_index + 1;
                            clk_count <= CLK_PER_BIT - 1;
                        end else if (bit_index == DATA_WIDTH && PARITY_EN) begin
                            parity_bit <= rx_sync2;
                            bit_index <= bit_index + 1;
                            clk_count <= CLK_PER_BIT - 1;
                        end else begin
                            receiving <= 0;
                            if (rx_sync2 == 1'b1) begin
                                rx_data  <= rx_shift;
                                rx_valid <= 1;
                                if (PARITY_EN)
                                    parity_error <= (^rx_shift ^ PARITY_TYPE) != parity_bit;
                                else
                                    parity_error <= 0;
                            end
                        end
                    end
                end
            end
        end
    end
endmodule


// uart_top.v
module uart_top #(
    parameter CLK_PER_BIT = 16,
    parameter DATA_WIDTH = 32,
    parameter PARITY_EN = 1,
    parameter PARITY_TYPE = 0
)(
    input                   clk,
    input                   rst,
    input                   tx_start,
    input      [DATA_WIDTH-1:0] tx_data,
    output                  tx,
    output                  busy,
    input                   rx,
    output     [DATA_WIDTH-1:0] rx_data,
    output                  rx_valid,
    output                  parity_error
);
    uart_tx #(
        .CLK_PER_BIT(CLK_PER_BIT),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_EN(PARITY_EN),
        .PARITY_TYPE(PARITY_TYPE)
    ) txu (
        .clk(clk), .rst(rst),
        .tx_start(tx_start), .tx_data(tx_data),
        .tx(tx), .busy(busy)
    );

    uart_rx #(
        .CLK_PER_BIT(CLK_PER_BIT),
        .DATA_WIDTH(DATA_WIDTH),
        .PARITY_EN(PARITY_EN),
        .PARITY_TYPE(PARITY_TYPE)
    ) rxu (
        .clk(clk), .rst(rst),
        .rx(rx),
        .rx_data(rx_data), .rx_valid(rx_valid),
        .parity_error(parity_error)
    );
endmodule
