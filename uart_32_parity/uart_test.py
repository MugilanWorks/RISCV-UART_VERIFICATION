import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge
from cocotb_coverage.coverage import coverage_db, CoverPoint
import random

DATA_WIDTH = 32
CLK_PER_BIT = 16
PARITY_EN = True
PARITY_TYPE = 0

@CoverPoint("uart_tx.data", vname="data", bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
def tx_data_cover(data):
    return data

@CoverPoint("uart_rx.data", vname="data", bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
def rx_data_cover(data):
    return data

@CoverPoint("uart_rx.parity_error", vname="parity_error", bins=[0, 1])
def rx_parity_cover(parity_error):
    return parity_error

def calc_parity(data, parity_type=0):
    ones = bin(data).count("1")
    return (ones % 2) ^ parity_type

async def uart_bit_generator(dut, data_word, clk_per_bit=16, parity_en=True, parity_type=0, corrupt_parity=False):
    dut.rx.value = 0
    for _ in range(clk_per_bit):
        await RisingEdge(dut.clk)

    for i in range(DATA_WIDTH):
        dut.rx.value = (data_word >> i) & 1
        for _ in range(clk_per_bit):
            await RisingEdge(dut.clk)

    if parity_en:
        parity_bit = calc_parity(data_word, parity_type)
        if corrupt_parity:
            parity_bit ^= 1
        dut.rx.value = parity_bit
        for _ in range(clk_per_bit):
            await RisingEdge(dut.clk)

    dut.rx.value = 1
    for _ in range(clk_per_bit):
        await RisingEdge(dut.clk)

@cocotb.test()
async def uart_rx_test_with_parity(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rst.value = 1
    dut.rx.value = 1
    await Timer(100, units="ns")
    dut.rst.value = 0

    test_vals = [
        0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555,
        0xA5A5A5A5, 0x5A5A5A5A, 0x12345678, 0xDEADBEEF,
        0xCAFEBABE, 0xFEEDFACE
    ] + random.sample(range(0, 2**32), 5)

    random.shuffle(test_vals)

    for i, data in enumerate(test_vals):
        corrupt = (i % 5 == 0)
        gen_task = cocotb.start_soon(uart_bit_generator(
            dut, data, CLK_PER_BIT, PARITY_EN, PARITY_TYPE, corrupt_parity=corrupt
        ))

        timeout = 50 * CLK_PER_BIT
        for _ in range(timeout):
            await RisingEdge(dut.clk)
            if dut.rx_valid.value:
                received = int(dut.rx_data.value)
                parity_err = int(dut.parity_error.value)

                assert received == data, f"Data mismatch: expected 0x{data:08X}, got 0x{received:08X}"
                if corrupt:
                    assert parity_err == 1, "Expected parity error but none occurred"
                else:
                    assert parity_err == 0, "Unexpected parity error"

                rx_data_cover(data)
                rx_parity_cover(parity_err)
                break
        else:
            raise cocotb.result.TestFailure(f"RX timeout for 0x{data:08X}")

        await gen_task
        await Timer(200, units="ns")

@cocotb.test()
async def uart_tx_test_with_parity(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rst.value = 1
    dut.tx_start.value = 0
    await Timer(100, units="ns")
    dut.rst.value = 0

    test_vals = [0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5]

    for data in test_vals:
        dut.tx_data.value = data
        dut.tx_start.value = 1
        await RisingEdge(dut.clk)
        dut.tx_start.value = 0

        tx_data_cover(data)

        await Timer(200, units="ns")

async def monitor_tx(dut):
    while True:
        await RisingEdge(dut.clk)
        if hasattr(dut, "tx_valid") and dut.tx_valid.value:
            data = int(dut.tx_data.value)
            tx_data_cover(data)

@cocotb.test()
async def uart_combined_coverage_report(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rst.value = 1
    await Timer(100, units="ns")
    dut.rst.value = 0

    await uart_rx_test_with_parity(dut)
    await uart_tx_test_with_parity(dut)

    coverage_db.export_to_yaml("uart_coverage_parity.yml")

