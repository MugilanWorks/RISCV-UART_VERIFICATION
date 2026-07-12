import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge
from cocotb_coverage.coverage import coverage_db
from coverage.test_coverage import uart_coverage

@cocotb.test()
async def uart_tx_test(dut):
    clock = Clock(dut.clk, 10, units="ns")
    cocotb.start_soon(clock.start())

    dut.rst.value = 1
    await Timer(100, units="ns")
    dut.rst.value = 0

    for parity in [0, 1]:
        for baud in [9600, 19200, 38400]:
            dut._log.info(f"Testing UART with parity={parity}, baud={baud}")

            dut.tx_start.value = 0
            await Timer(100, units="ns")

            dut.tx_data.value = 0xA5
            dut.tx_start.value = 1
            await RisingEdge(dut.clk)
            dut.tx_start.value = 0

            while dut.busy.value:
                await RisingEdge(dut.clk)

            uart_coverage((parity, baud))

    coverage_db.export_to_yaml("uart_coverage.yml")
