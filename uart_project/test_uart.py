import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge

@cocotb.test()
async def uart_parity_test(dut):
    """Test UART TX + RX with no, even, and odd parity"""

    clock = Clock(dut.clk, 10, units="ns")  # 100 MHz
    cocotb.start_soon(clock.start())

    dut.rst.value = 1
    await Timer(100, units="ns")
    dut.rst.value = 0

    test_data = 0xA5  # 10100101
    parity_modes = {
        0: "No Parity",
        1: "Even Parity",
        2: "Odd Parity"
    }

    for mode in parity_modes:
        dut._log.info(f"Testing {parity_modes[mode]} with data 0x{test_data:02X}")

        dut.tx_data.value = test_data
        dut.parity_mode.value = mode
        dut.tx_start.value = 1
        await RisingEdge(dut.clk)
        dut.tx_start.value = 0

        # Wait for data_valid
        while not dut.data_valid.value:
            await RisingEdge(dut.clk)

        received = dut.rx_data.value.integer
        error = dut.parity_error.value.integer

        assert received == test_data, f"Mismatch! Sent {test_data:02X}, Received {received:02X}"
        assert (error == 0), f"Unexpected parity error in mode {parity_modes[mode]}"

        dut._log.info(f"PASS: Mode={parity_modes[mode]}, Received=0x{received:02X}, ParityError={error}")
        await Timer(1000, units="ns")  # idle gap between tests
