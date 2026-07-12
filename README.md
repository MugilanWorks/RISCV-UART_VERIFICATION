# RISC-V UART Verification — SHAKTI C-Class

> **College of Engineering Guindy, Anna University, Chennai — 600025**
> Department of Electronics and Communication Engineering | Summer Internship-I — July 2025
> **Internship Partner:** Shakti Processor Program, IIT Madras × Vyoma Systems

---

## Overview

Functional verification of the **UART (Universal Asynchronous Receiver/Transmitter) peripheral** in the **SHAKTI C-Class RISC-V core** using Python-based **cocotb** testbenches and **RISC-V assembly tests**.

The project covers:
- 8-bit and 32-bit UART TX/RX verification
- Parity bit validation (even, odd, corrupt)
- Start/Stop bit protocol checking
- Edge-case data patterns (`0x00000000`, `0xFFFFFFFF`, `0xAAAAAAAA`, `0x55555555`, `0xA5A5A5A5`)
- Functional coverage collection with `cocotb-coverage`
- RISC-V assembly programs for core-level instruction testing

---

## Repository Structure

```
RISCV-UART_VERIFICATION/
│
├── tests/                        # RISC-V Assembly test programs
│   ├── add.S                     # ADD instruction — edge cases & data forwarding
│   ├── addi.S                    # ADDI — immediate addition (signed/unsigned)
│   ├── and.S                     # AND — bitwise AND
│   ├── branch.S                  # BEQ, BNE — conditional branches
│   ├── branchandjump.S           # BEQ, BNE, JAL, JALR — branch + jump
│   ├── div.S                     # DIV — division with zero handling
│   ├── factorial.S               # MUL, SUB, BEQ — factorial via loop
│   ├── fibonacci.S               # ADD, BEQ, BNE — Fibonacci series
│   ├── gcd.S                     # REM, BEQ — GCD (Euclidean algorithm)
│   ├── illegal.S                 # Invalid opcodes — trap & exception handling
│   ├── jumpandlink.S             # JAL, JALR — jump with return address
│   ├── load.S                    # LB, LH, LW, LD — memory loads
│   ├── max.S                     # BGT — max of two values
│   ├── mul.S                     # MUL — multiplication & overflow
│   ├── natural.S                 # Loop — natural number sequence
│   ├── oddeven.S                 # ANDI, BEQ, BNE — odd/even check
│   ├── or.S                      # OR — bitwise OR
│   ├── prime.S                   # DIV, REM — primality test
│   ├── reverse.S                 # LW, SW — array reversal
│   ├── sort.S                    # LW, SW, BLE — bubble sort
│   ├── store.S                   # SB, SH, SW, SD — memory stores
│   ├── sub.S                     # SUB — subtraction
│   └── xor.S                     # XOR — bitwise XOR
│
├── uart_project/                 # 8-bit UART — TX + RX + Parity testbench
│   ├── test_uart.py              # Cocotb test: no/even/odd parity (0xA5)
│   ├── uart_tx.v                 # UART Transmitter RTL
│   ├── uart_rx.v                 # UART Receiver RTL
│   ├── uart_wrapper.v            # Top-level UART wrapper
│   ├── Makefile
│   └── coverage/
│       └── coverage.py           # Custom coverage utilities
│
├── uart_project2/                # 32-bit UART — TX + RX testbench
│   ├── uart_test.py              # Cocotb test: 32-bit data patterns
│   ├── uart.v                    # 32-bit UART RTL
│   ├── uart_32bit_coverage.yml   # Coverage report output
│   └── Makefile
│
├── uart_32_parity/               # 32-bit UART — Parity verification testbench
│   ├── uart_test.py              # RX/TX with corrupt parity injection
│   ├── uart.v                    # 32-bit UART with parity RTL
│   ├── uart_coverage_parity.yml  # Coverage report output
│   └── Makefile
│
├── uart_cocotb_new_32/           # 32-bit UART — Full coverage with CoverCross
│   ├── uart_test.py              # TX + RX tests with baud & data coverpoints
│   ├── uart.v                    # UART RTL
│   ├── uart_coverage.yml         # Coverage report output
│   └── Makefile
│
├── uart_tx/                      # Standalone UART TX verification
│   ├── test_uart_tx.py           # TX-only testbench
│   ├── uart_tx.v                 # Transmitter RTL
│   ├── uart_coverage.yml
│   └── Makefile
│
├── env/                          # Python virtual environment
├── Makefile                      # Top-level build
└── README.md
```

---

## UART Protocol — Frame Format

```
IDLE  START    D0   D1   D2   D3   D4   D5   D6   D7   PAR  STOP  IDLE
HIGH ──┐    ┌────┬────┬────┬────┬────┬────┬────┬────┬────┬────┐ HIGH
       │    │    │    │    │    │    │    │    │    │    │    │
       └────┘    └────┴────┴────┴────┴────┴────┴────┴────┴────┘
       LOW   START                  8 DATA BITS              PAR STOP
```

| Signal | Description |
|--------|-------------|
| `rx` / `tx` | Serial data line |
| `clk` | System clock (100 MHz — 10 ns period) |
| `rst` | Active-high synchronous reset |
| `tx_data` | Parallel data to transmit |
| `tx_start` | Pulse to begin transmission |
| `rx_data` | Parallel data received |
| `rx_valid` / `data_valid` | Asserted when RX capture is complete |
| `parity_mode` | `0` = None, `1` = Even, `2` = Odd |
| `parity_error` | Asserted when received parity doesn't match |
| `busy` | Transmitter is active |

---

## Testbench Modules

### 1. `uart_project/` — 8-bit UART (TX + RX + Parity)
Tests data `0xA5` (`10100101`) across all three parity modes:

```python
parity_modes = {0: "No Parity", 1: "Even Parity", 2: "Odd Parity"}
# Clock: 100 MHz | Reset: 100 ns | Idle gap: 1000 ns between tests
```

**Asserts:**
- `received == tx_data` — data integrity
- `parity_error == 0` — no spurious errors in valid modes

---

### 2. `uart_project2/` — 32-bit UART (TX + RX)
Tests a randomised set of 32-bit patterns including:

| Pattern | Value |
|---------|-------|
| All zeros | `0x00000000` |
| All ones | `0xFFFFFFFF` |
| Alternating A | `0xAAAAAAAA` |
| Alternating 5 | `0x55555555` |
| Mixed | `0xA5A5A5A5`, `0x5A5A5A5A` |
| Known | `0x12345678`, `0xDEADBEEF`, `0xCAFEBABE`, `0xFEEDFACE` |
| Random | 10 random 32-bit values |

---

### 3. `uart_32_parity/` — 32-bit UART with Parity + Bug Detection
Injects **corrupt parity** every 5th transaction to trigger and detect parity errors:

```python
corrupt = (i % 5 == 0)   # ~20% corrupt rate
# Expects parity_error == 1 on corrupt, 0 on valid
```

**Coverage Points (`cocotb-coverage`):**

```python
@CoverPoint("uart_tx.data", bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
@CoverPoint("uart_rx.data", bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
@CoverPoint("uart_rx.parity_error", bins=[0, 1])   # Both OK and ERROR states hit
```

---

### 4. `uart_cocotb_new_32/` — Full Coverage with `CoverCross`
Most comprehensive testbench with baud-rate and data cross-coverage:

```python
@CoverPoint("uart_tx.data",  bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
@CoverPoint("uart_tx.baud",  bins=[16])   # CLK_PER_BIT
@CoverPoint("uart_rx.data",  bins=[...])
@CoverPoint("uart_rx.baud",  bins=[16])
```

TX bit-stream is reconstructed and compared against expected:
```python
expected_bits = [0] + [(data >> i) & 1 for i in range(32)] + [1]
# [START] + [D0..D31] + [STOP]
```

---

## RISC-V Assembly Tests

| # | File | Instructions | Purpose |
|---|------|-------------|---------|
| 1 | `add.S` | `ADD` | Edge cases, data forwarding |
| 2 | `addi.S` | `ADDI` | Signed/unsigned immediate |
| 3 | `and.S` | `AND` | Bitwise AND |
| 4 | `branch.S` | `BEQ`, `BNE` | Conditional branches |
| 5 | `branchandjump.S` | `BEQ`, `BNE`, `JAL`, `JALR` | Branch + Jump |
| 6 | `div.S` | `DIV` | Division, zero handling |
| 7 | `factorial.S` | `MUL`, `SUB`, `BEQ` | Loop-based factorial |
| 8 | `fibonacci.S` | `ADD`, `BEQ`, `BNE` | Fibonacci series |
| 9 | `gcd.S` | `REM`, `BEQ`, `MV` | GCD (Euclidean) |
| 10 | `illegal.S` | Invalid opcodes, CSR | Trap & exception handling |
| 11 | `jumpandlink.S` | `JAL`, `JALR` | Return address handling |
| 12 | `load.S` | `LB`, `LH`, `LW`, `LD` | Memory loads, sign extension |
| 13 | `max.S` | `BGT`, `ADD`, `MV` | Max of two values |
| 14 | `mul.S` | `MUL` | Multiplication, overflow |
| 15 | `natural.S` | Loop | Natural number sequence |
| 16 | `oddeven.S` | `ANDI`, `BEQ`, `BNE` | Odd/even detection |
| 17 | `or.S` | `OR` | Bitwise OR |
| 18 | `prime.S` | `DIV`, `REM`, `BEQ`, `BNE` | Primality test |
| 19 | `reverse.S` | `LW`, `SW` | Array reversal |
| 20 | `sort.S` | `LW`, `SW`, `BLE` | Bubble sort |
| 21 | `store.S` | `SB`, `SH`, `SW`, `SD` | Memory stores |
| 22 | `sub.S` | `SUB` | Subtraction |
| 23 | `xor.S` | `XOR` | Bitwise XOR |

---

## Bug Identification

### Bug 1 — Core-Level ALU Bug (`add.S`)
| | |
|--|--|
| **Issue** | `ADD` instruction incorrect for specific operand values |
| **Detection** | Spike ISA simulator dumps vs RTL signal comparison |
| **Fix** | Reported to upstream SHAKTI repository |

### Bug 2 — UART Protocol Bug (32-bit Parity Misalignment)
| | |
|--|--|
| **Issue** | Parity bit misaligned with transmitted data in 32-bit mode |
| **Symptom** | TX/RX mismatch when parity enabled (`parity_error` raised unexpectedly) |
| **Detection** | `uart_32_parity/uart_test.py` monitor failure logs + GTKWave waveform |
| **Fix** | Corrected parity generation logic in `uart.v`; added `CoverPoint("uart_rx.parity_error")` |

---

## Coverage Results — 100% Achieved

| Metric | Coverage | Details |
|--------|----------|---------|
| **Functional Coverage** | **100%** | All bins across all covergroups hit |
| **RX Data** | **100%** | `0x00000000` `0x55555555` `0xA5A5A5A5` `0xAAAAAAAA` `0xFFFFFFFF` |
| **TX Data** | **100%** | Same pattern set validated at output |
| **Parity Error** | **100%** | Parity OK (24 hits) · Parity Error (6 hits) |
| **Start/Stop Bit** | **100%** | Correct polarity, alignment, duration |
| **Register-Level** | **100%** | Baud rate, parity, delay all exercised |

---

## How to Run

### Prerequisites
```bash
pip install cocotb cocotb-coverage
sudo apt install iverilog    # Icarus Verilog
```

### Run 8-bit UART Test
```bash
cd uart_project
make
```

### Run 32-bit UART Test
```bash
cd uart_project2
make
```

### Run 32-bit Parity Test (with bug detection)
```bash
cd uart_32_parity
make
```

### Run Full Coverage Test
```bash
cd uart_cocotb_new_32
make
```

### Run RISC-V Assembly Tests
```bash
make run TEST=tests/<filename>.S
```

---

## Tools & Environment

| Tool | Version | Purpose |
|------|---------|---------|
| **cocotb** | ≥ 1.8 | Python coroutine testbench framework |
| **cocotb-coverage** | ≥ 2.0 | Functional coverage collection |
| **Icarus Verilog** | ≥ 11 | RTL simulation |
| **GTKWave** | — | Waveform analysis |
| **Spike** | — | RISC-V ISA simulator (bug tracing) |

---

## References

- [SHAKTI Processor Program — IIT Madras](https://shakti.org.in/)
- [Vyoma Systems](https://vyomasystems.com/)
- [Cocotb Documentation](https://docs.cocotb.org/)
- [RISC-V International](https://riscv.org/)
