from cocotb_coverage.coverage import CoverPoint, CoverCross, coverage_db

covered_values = set()

@CoverPoint("uart_tx.parity_mode", xf=lambda args: args[0], bins=[0, 1], at_least=1)
@CoverPoint("uart_tx.baud_rate", xf=lambda args: args[1], bins=[9600, 19200, 38400], at_least=1)
@CoverCross("uart_tx.cross.parity_baud", items=["uart_tx.parity_mode", "uart_tx.baud_rate"])
def uart_coverage(args):
    parity, baud = args
    covered_values.add((parity, baud))
