import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge, FallingEdge
from cocotb_coverage.coverage import coverage_db, CoverPoint, CoverCross
import random

DATA_WIDTH = 32
CLK_PER_BIT = 16
BAUDS = [16]

@CoverPoint("uart_tx.data", vname="data", bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
def tx_data_cover(data):
    return data

@CoverPoint("uart_tx.baud", vname="baud", bins=BAUDS)
def tx_baud_cover(baud):
    return baud

@CoverPoint("uart_rx.data", vname="data", bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
def rx_data_cover(data):
    return data

@CoverPoint("uart_rx.baud", vname="baud", bins=BAUDS)
def rx_baud_cover(baud):
    return baud

async def uart_bit_generator(dut, data_word, clk_per_bit=16):
    dut.rx.value = 0
    for _ in range(clk_per_bit):
        await RisingEdge(dut.clk)
    for i in range(DATA_WIDTH):
        bit_val = (data_word >> i) & 1
        dut.rx.value = bit_val
        for _ in range(clk_per_bit):
            await RisingEdge(dut.clk)
    dut.rx.value = 1
    for _ in range(clk_per_bit):
        await RisingEdge(dut.clk)

@cocotb.test()
async def uart_tx_test(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rst.value = 1
    dut.rx.value = 1
    await Timer(100, units="ns")
    dut.rst.value = 0
    test_vals = [
        0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555,
        0xA5A5A5A5, 0x5A5A5A5A, 0x12345678, 0xDEADBEEF,
        0xCAFEBABE, 0xFEEDFACE
    ] + random.sample(range(0, 2**32), 10)
    random.shuffle(test_vals)
    dut._log.info("=== Testing UART Transmitter (32-bit) ===")
    tx_covered = set()
    for data in test_vals:
        dut._log.info(f"TX Test: Sending 0x{data:08X}")
        dut.tx_data.value = data
        dut.tx_start.value = 1
        await RisingEdge(dut.clk)
        dut.tx_start.value = 0
        await FallingEdge(dut.tx)
        tx_bits = []
        await Timer(CLK_PER_BIT * 5, units="ns")
        start_bit = int(dut.tx.value)
        tx_bits.append(start_bit)
        for i in range(DATA_WIDTH):
            await Timer(CLK_PER_BIT * 10, units="ns")
            bit_val = int(dut.tx.value)
            tx_bits.append(bit_val)
        await Timer(CLK_PER_BIT * 10, units="ns")
        stop_bit = int(dut.tx.value)
        tx_bits.append(stop_bit)
        expected_bits = [0] + [(data >> i) & 1 for i in range(DATA_WIDTH)] + [1]
        dut._log.info(f"Expected bits: {expected_bits[:10]}...{expected_bits[-10:]}")
        dut._log.info(f"Actual bits:   {tx_bits[:10]}...{tx_bits[-10:]}")
        assert tx_bits == expected_bits, f"TX bit mismatch for 0x{data:08X}"
        while dut.busy.value:
            await RisingEdge(dut.clk)
        tx_data_cover(data)
        tx_baud_cover(CLK_PER_BIT)
        tx_covered.add(data)
    dut._log.info(f"TX Coverage: {len(tx_covered)} values tested")

@cocotb.test()
async def uart_rx_test(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rst.value = 1
    dut.rx.value = 1
    await Timer(100, units="ns")
    dut.rst.value = 0
    test_vals = [
        0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555,
        0xA5A5A5A5, 0x5A5A5A5A, 0x12345678, 0xDEADBEEF,
        0xCAFEBABE, 0xFEEDFACE
    ] + random.sample(range(0, 2**32), 10)
    random.shuffle(test_vals)
    dut._log.info("=== Testing UART Receiver (32-bit) ===")
    rx_covered = set()
    for data in test_vals:
        dut._log.info(f"RX Test: Expecting 0x{data:08X}")
        uart_gen_task = cocotb.start_soon(uart_bit_generator(dut, data, CLK_PER_BIT))
        timeout = 40 * CLK_PER_BIT
        for _ in range(timeout):
            await RisingEdge(dut.clk)
            if dut.rx_valid.value:
                received = int(dut.rx_data.value)
                dut._log.info(f"RX received: 0x{received:08X}")
                assert received == data, f"RX mismatch: expected 0x{data:08X}, got 0x{received:08X}"
                rx_data_cover(data)
                rx_baud_cover(CLK_PER_BIT)
                rx_covered.add(data)
                break
        else:
            raise cocotb.result.TestFailure(f"RX timeout for 0x{data:08X}")
        await uart_gen_task
        await Timer(200, units="ns")
    dut._log.info(f"RX Coverage: {len(rx_covered)} values tested")

@cocotb.test()
async def uart_combined_coverage_report(dut):
    await Timer(100, units="ns")
    coverage_db.export_to_yaml("uart_coverage.yml")
    dut._log.info("=== FINAL COVERAGE REPORT ===")
    dut._log.info("Coverage data exported to uart_coverage.yml")
    dut._log.info("32-bit UART Testing completed successfully!")
    try:
        dut._log.info("Coverage database contents:")
        for key in coverage_db.keys():
            dut._log.info(f"  {key}: {coverage_db[key]}")
    except Exception as e:
        dut._log.info(f"Coverage reporting info: {e}")

