# UART with 32-bit Data and Parity Support

## Overview

This project implements a 32-bit UART (Universal Asynchronous Receiver Transmitter) with **optional parity** support. It includes a fully functional **Cocotb-based testbench** for verifying both the transmitter and receiver modules. The testbench also captures **functional coverage** metrics using `cocotb_coverage`.

---

## Repository Structure

uart_32_parity/
├── uart.v # RTL: UART transmitter, receiver, and top module
├── uart_test.py # Cocotb testbench with parity validation and coverage
├── uart_coverage_parity.yml # Functional coverage report (generated)
├── Makefile # Build and simulation script
├── results.xml # Test results (generated)
└── sim_build/ # Simulation build artifacts

yaml
Copy
Edit

---

## Features

- Parameterized 32-bit UART design
- Configurable clock-per-bit and parity control
- RTL modules: `uart_tx`, `uart_rx`, and `uart_top`
- Full testbench using Cocotb with:
  - Data transmission and reception
  - Parity checking and error injection
  - Functional coverage collection

---

## Configuration Parameters

| Parameter      | Description                             | Default |
|----------------|-----------------------------------------|---------|
| `DATA_WIDTH`   | Width of data to transmit/receive       | 32      |
| `CLK_PER_BIT`  | Clock cycles per UART bit               | 16      |
| `PARITY_EN`    | Enable parity checking (1 = Yes, 0 = No)| 1       |
| `PARITY_TYPE`  | 0 = Even parity, 1 = Odd parity         | 0       |

---

## Running the Simulation

### Prerequisites

Ensure the following are installed:
- Python (3.6+)
- [Cocotb](https://docs.cocotb.org/)
- `iverilog`
- `cocotb-coverage` (for functional coverage)

### Command

To run the testbench:

```bash
make
Artifacts generated:

results.xml — Test results

uart_coverage_parity.yml — Coverage report

Functional Coverage
The testbench uses CoverPoint decorators to monitor:

Coverage Point	Description
uart_tx.data	Transmitted data pattern
uart_rx.data	Received data pattern
uart_rx.parity_error	Detected parity error status

Data coverage bins include:

0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5

Parity error bins:

0 (no error), 1 (error injected)
