from cocotb_coverage.coverage import CoverPoint, CoverCross, coverage_db

covered = set()

@CoverPoint("uart_tx.parity_mode", xf=lambda args: args[0], bins=[0, 1, 2], at_least=1)
@CoverPoint("uart_tx.tx_data", xf=lambda args: args[1], bins=[0x00, 0xA5, 0xFF], at_least=1)
@CoverCross("uart_tx.cross.parity_data", items=["uart_tx.parity_mode", "uart_tx.tx_data"])
def uart_coverage(args):
    covered.add(args)
