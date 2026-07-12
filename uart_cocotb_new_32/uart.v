`timescale 1ns/1ps

module uart_tx #(
    parameter CLK_PER_BIT = 16,
    parameter DATA_WIDTH = 32  // Changed to 32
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
    reg [DATA_WIDTH+1:0] tx_shift = {DATA_WIDTH+2{1'b1}};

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
                        tx_shift  <= {1'b1, tx_data, 1'b0}; // stop, data, start
                        busy      <= 1;
                        bit_index <= 0;
                        clk_count <= 0;
                        state     <= TRANSFER;
                        tx        <= 1'b0; // Start bit immediately
                    end
                end
                TRANSFER: begin
                    if (clk_count < CLK_PER_BIT - 1)
                        clk_count <= clk_count + 1;
                    else begin
                        clk_count <= 0;
                        bit_index <= bit_index + 1;
                        if (bit_index < DATA_WIDTH + 1) begin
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

module uart_rx #(
    parameter CLK_PER_BIT = 16,
    parameter DATA_WIDTH = 32  // Changed to 32
)(
    input                   clk,
    input                   rst,
    input                   rx,
    output  reg [DATA_WIDTH-1:0] rx_data,
    output  reg             rx_valid
);
    reg [$clog2(DATA_WIDTH+1)-1:0] bit_index = 0;
    reg [$clog2(CLK_PER_BIT+1)-1:0] clk_count = 0;
    reg [DATA_WIDTH-1:0] rx_shift = 0;
    reg                  receiving = 0;
    reg                  start_check = 0;

    // Double synchronize to avoid metastability
    reg rx_sync1 = 1, rx_sync2 = 1;
    always @(posedge clk) begin
        rx_sync1 <= rx;
        rx_sync2 <= rx_sync1;
    end

    always @(posedge clk or posedge rst) begin
        if (rst) begin
            rx_valid   <= 0;
            rx_data    <= 0;
            rx_shift   <= 0;
            receiving  <= 0;
            start_check<= 0;
            clk_count  <= 0;
            bit_index  <= 0;
        end else begin
            rx_valid <= 0; // Default

            if (!receiving) begin
                if (rx_sync2 == 1'b0) begin // Start bit detected
                    receiving   <= 1;
                    start_check <= 1;
                    clk_count   <= CLK_PER_BIT/2; // sample mid-start bit
                    bit_index   <= 0;
                end
            end
            else begin
                if (clk_count != 0) clk_count <= clk_count - 1;
                else begin
                    if (start_check) begin
                        start_check <= 0;
                        if (rx_sync2 != 1'b0)
                            receiving <= 0; // noise/glitch
                        else
                            clk_count <= CLK_PER_BIT-1;
                    end
                    else begin
                        if (bit_index < DATA_WIDTH) begin
                            rx_shift[bit_index] <= rx_sync2;
                            bit_index <= bit_index + 1;
                            clk_count <= CLK_PER_BIT-1;
                        end else begin
                            // stop bit sample; expect high
                            receiving <= 0;
                            if (rx_sync2 == 1'b1) begin
                                rx_data  <= rx_shift;
                                rx_valid <= 1;
                            end
                        end
                    end
                end
            end
        end
    end
endmodule

// UART Top Module - NO LOOPBACK
module uart_top #(
    parameter CLK_PER_BIT = 16,
    parameter DATA_WIDTH = 32  // Changed to 32
)(
    input                   clk,
    input                   rst,
    // TX Interface
    input                   tx_start,
    input      [DATA_WIDTH-1:0] tx_data,
    output                  tx,
    output                  busy,
    // RX Interface - SEPARATE INPUT
    input                   rx,
    output     [DATA_WIDTH-1:0] rx_data,
    output                  rx_valid
);
    
    uart_tx #(.CLK_PER_BIT(CLK_PER_BIT), .DATA_WIDTH(DATA_WIDTH)) txu (
        .clk(clk), .rst(rst),
        .tx_start(tx_start), .tx_data(tx_data),
        .tx(tx), .busy(busy)
    );
    
    uart_rx #(.CLK_PER_BIT(CLK_PER_BIT), .DATA_WIDTH(DATA_WIDTH)) rxu (
        .clk(clk), .rst(rst),
        .rx(rx), // SEPARATE RX INPUT - NO LOOPBACK
        .rx_data(rx_data), .rx_valid(rx_valid)
    );
endmodule
