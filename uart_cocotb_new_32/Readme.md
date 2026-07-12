# UART Cocotb Verification (32-bit)

This project verifies a 32-bit UART (Universal Asynchronous Receiver Transmitter) using cocotb and Icarus Verilog. Both transmitter and receiver are tested with functional coverage reporting.

## Directory Structure

uart_cocotb_new_32/
├── uart.v # Verilog design (TX, RX, Top)
├── uart_test.py # Cocotb testbench
├── Makefile # Build and run instructions
├── uart_coverage.yml # Coverage data (YAML format)
├── results.xml # Test result summary
├── sim_build/ # Simulation outputs
└── pycache/ # Python cache

markdown
Copy
Edit

## Requirements

- Python 3.6+
- cocotb
- iverilog
- gtkwave (optional for waveform view)

## How to Run

```bash
make
Features Tested
32-bit UART TX and RX

Start, data, and stop bit validation

Bit-level correctness

Functional coverage collection

Output Files
uart_coverage.yml: Coverage database

results.xml: Test results (JUnit format)

sim_build/uart_top.fst: VCD/FSDB file for waveform view
