module cocotb_iverilog_dump();
initial begin
    $dumpfile("sim_build/uart_top.fst");
    $dumpvars(0, uart_top);
end
endmodule
