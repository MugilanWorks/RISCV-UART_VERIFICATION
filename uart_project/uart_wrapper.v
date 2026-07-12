module uart_wrapper (
    input         clk,
    input         rst,
    input         tx_start,
    input  [7:0]  tx_data,
    input  [1:0]  parity_mode,
    output [7:0]  rx_data,
    output        data_valid,
    output        parity_error
);

    wire tx_line;
    wire busy;

    uart_tx tx_inst (
        .clk(clk),
        .rst(rst),
        .tx_start(tx_start),
        .tx_data(tx_data),
        .parity_mode(parity_mode),
        .tx(tx_line),
        .busy(busy)
    );

    uart_rx rx_inst (
        .clk(clk),
        .rst(rst),
        .rx(tx_line),
        .parity_mode(parity_mode),
        .rx_data(rx_data),
        .data_valid(data_valid),
        .parity_error(parity_error)
    );

endmodule
