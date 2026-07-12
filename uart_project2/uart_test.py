import cocotb
from cocotb.clock import Clock
from cocotb.triggers import Timer, RisingEdge, FallingEdge
from cocotb_coverage.coverage import coverage_db, CoverPoint
import random

DATA_WIDTH = 32
CLK_PER_BIT = 16
BAUDS = [16]

@CoverPoint("uart_tx.data", vname="data", bins=range(2**8))  # Covering only LSB 8-bits for simplicity
def tx_data_cover(data):
    return data & 0xFF

@CoverPoint("uart_tx.baud", vname="baud", bins=BAUDS)
def tx_baud_cover(baud):
    return baud

@CoverPoint("uart_rx.data", vname="data", bins=range(2**8))  # Covering only LSB 8-bits for simplicity
def rx_data_cover(data):
    return data & 0xFF

@CoverPoint("uart_rx.baud", vname="baud", bins=BAUDS)
def rx_baud_cover(baud):
    return baud

def bits_from_word(word, width):
    return [(word >> i) & 1 for i in range(width)]

async def uart_bit_generator(dut, data_word, clk_per_bit=16):
    """Generate UART serial bits for 32-bit data."""
    bits = [0] + bits_from_word(data_word, DATA_WIDTH) + [1]  # start + data + stop
    for bit in bits:
        dut.rx.value = bit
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
        0xA5A5A5A5, 0x5A5A5A5A
    ] + [random.getrandbits(32) for _ in range(20)]
    random.shuffle(test_vals)

    for data in test_vals:
        dut.tx_data.value = data
        dut.tx_start.value = 1
        await RisingEdge(dut.clk)
        dut.tx_start.value = 0

        tx_bits = []
        for i in range(DATA_WIDTH + 2):  # start + 32 data + stop
            await Timer(CLK_PER_BIT * 10, units="ns")
            tx_bits.append(int(dut.tx.value))

        expected_bits = [0] + bits_from_word(data, DATA_WIDTH) + [1]

        dut._log.info(f"TX Data Sent: 0x{data:08X}")
        dut._log.info(f"Expected bits ({len(expected_bits)}): {expected_bits}")
        dut._log.info(f"Actual bits   ({len(tx_bits)}): {tx_bits}")

        assert tx_bits == expected_bits, f"TX bit mismatch for 0x{data:08X}"

        while dut.busy.value:
            await RisingEdge(dut.clk)

        tx_data_cover(data)
        tx_baud_cover(CLK_PER_BIT)

@cocotb.test()
async def uart_rx_test(dut):
    cocotb.start_soon(Clock(dut.clk, 10, units="ns").start())
    dut.rst.value = 1
    dut.rx.value = 1
    await Timer(100, units="ns")
    dut.rst.value = 0

    test_vals = [
        0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555,
        0xA5A5A5A5, 0x5A5A5A5A
    ] + [random.getrandbits(32) for _ in range(20)]
    random.shuffle(test_vals)

    for data in test_vals:
        cocotb.start_soon(uart_bit_generator(dut, data, CLK_PER_BIT))

        timeout = 50 * CLK_PER_BIT
        for _ in range(timeout):
            await RisingEdge(dut.clk)
            if dut.rx_valid.value:
                received = int(dut.rx_data.value)
                dut._log.info(f"RX Data Received: 0x{received:08X}")
                assert received == data, f"Mismatch: expected 0x{data:08X}, got 0x{received:08X}"
                rx_data_cover(received)
                rx_baud_cover(CLK_PER_BIT)
                break
        else:
            raise cocotb.result.TestFailure(f"RX timeout for 0x{data:08X}")

        await Timer(100, units="ns")

@cocotb.test()
async def uart_coverage_summary(dut):
    await Timer(100, units="ns")
    coverage_db.export_to_yaml("uart_32bit_coverage.yml")
    dut._log.info("UART 32-bit coverage exported.")

