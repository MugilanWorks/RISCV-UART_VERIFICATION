# RISC-V UART Peripheral Verification

**Institution:** College of Engineering Guindy, Anna University, Chennai — 600025  
**Department:** Electronics and Communication Engineering  
**Programme:** Summer Internship-I — June/July 2025  
**Internship Partner:** [Shakti Processor Program, IIT Madras](https://shakti.org.in/) × [Vyoma Systems](https://vyomasystems.com/)

---

## Table of Contents

1. [Project Overview](#1-project-overview)
2. [What is UART?](#2-what-is-uart)
3. [Repository Structure](#3-repository-structure)
4. [Module 1 — uart_project (8-bit UART + Parity)](#4-module-1--uart_project-8-bit-uart--parity)
5. [Module 2 — uart_project2 (32-bit UART)](#5-module-2--uart_project2-32-bit-uart)
6. [Module 3 — uart_32_parity (32-bit + Parity + Bug Detection)](#6-module-3--uart_32_parity-32-bit--parity--bug-detection)
7. [Module 4 — uart_cocotb_new_32 (Full Coverage)](#7-module-4--uart_cocotb_new_32-full-coverage)
8. [Module 5 — uart_tx (Standalone TX)](#8-module-5--uart_tx-standalone-tx)
9. [RISC-V Assembly Tests](#9-risc-v-assembly-tests)
10. [Bug Reports](#10-bug-reports)
11. [Coverage Results](#11-coverage-results)
12. [Tools & Setup](#12-tools--setup)
13. [How to Run](#13-how-to-run)

---

## 1. Project Overview

This project performs **functional verification** of the **UART peripheral** inside the **SHAKTI C-Class RISC-V processor** — an open-source processor developed at IIT Madras.

UART (Universal Asynchronous Receiver/Transmitter) is one of the most critical interfaces in embedded systems. It is used for:
- **Debugging** — printing log messages from the processor
- **Serial communication** — exchanging data with external devices
- **Host interfacing** — connecting the processor to a PC/terminal

Because UART is asynchronous (no shared clock), it must strictly follow a **timing protocol** to avoid data corruption. Even small bugs in the implementation can cause failures in real-world embedded applications.

**What this project does:**
- Builds automated **cocotb testbenches** in Python to simulate UART hardware
- Tests **8-bit and 32-bit** data transmission and reception
- Validates **parity bit logic** (even, odd, and corrupt injection)
- Measures **start bit, stop bit, and baud rate** compliance
- Collects **100% functional coverage** using `cocotb-coverage`
- Writes **RISC-V assembly programs** to test the processor core's instruction set
- Identifies and fixes **two intentionally injected bugs**

---

## 2. What is UART?

UART sends data **one bit at a time** over a single wire, with no clock signal — both sides must agree on the **baud rate** (bits per second) in advance.

### Frame Format

```
         ┌──── 1 START bit (always LOW)
         │     ┌──── 8 or 32 DATA bits (LSB first)
         │     │                       ┌──── Optional PARITY bit
         │     │                       │     ┌──── 1 STOP bit (always HIGH)
         ▼     ▼                       ▼     ▼
IDLE  ───┐  ┌─┬─┬─┬─┬─┬─┬─┬─┬─┐  ┌─┐  ┌───  IDLE
   HIGH  │  │D│D│D│D│D│D│D│D│P│  │ │  │
         └──┘0│1│2│3│4│5│6│7│ └──┘S└──┘
         START └───────────────┘ PAR STOP
```

| Bit | Value | Purpose |
|-----|-------|---------|
| **Start** | `0` (LOW) | Signals the receiver to start sampling |
| **D0–D7** | Data | Actual payload, sent LSB first |
| **Parity** | `0` or `1` | Error detection bit (optional) |
| **Stop** | `1` (HIGH) | Marks end of frame, line returns to idle |

### Key Signals

| Signal | Direction | Description |
|--------|-----------|-------------|
| `clk` | Input | System clock (100 MHz = 10 ns period) |
| `rst` | Input | Synchronous reset (active HIGH) |
| `tx_data` | Input | Parallel data to transmit |
| `tx_start` | Input | Pulse HIGH to start transmission |
| `tx` | Output | Serial transmit line |
| `rx` | Input | Serial receive line |
| `rx_data` | Output | Parallel data captured from RX line |
| `rx_valid` / `data_valid` | Output | HIGH when full frame received correctly |
| `parity_mode` | Input | `0`=None, `1`=Even, `2`=Odd |
| `parity_error` | Output | HIGH when received parity doesn't match |
| `busy` | Output | HIGH while transmitter is active |
| `CLK_PER_BIT` | Parameter | Clock cycles per bit period (default: 16) |

---

## 3. Repository Structure

```
RISCV-UART_VERIFICATION/
│
├── 📂 uart_project/              ← Module 1: 8-bit UART with parity modes
│   ├── uart_tx.v                 # RTL: UART Transmitter (8-bit)
│   ├── uart_rx.v                 # RTL: UART Receiver (8-bit)
│   ├── uart_wrapper.v            # RTL: Top-level wrapper connecting TX + RX
│   ├── test_uart.py              # Testbench: tests no/even/odd parity
│   ├── Makefile                  # Run: cd uart_project && make
│   └── coverage/
│       ├── coverage.py           # CoverPoint + CoverCross definitions
│       ├── coverage_output.json  # Coverage results (generated)
│       └── __init__.py
│
├── 📂 uart_project2/             ← Module 2: 32-bit UART (no parity)
│   ├── uart.v                    # RTL: 32-bit UART (TX + RX + top)
│   ├── uart_test.py              # Testbench: 32-bit TX and RX data patterns
│   ├── uart_32bit_coverage.yml   # Coverage report (generated)
│   └── Makefile                  # Run: cd uart_project2 && make
│
├── 📂 uart_32_parity/            ← Module 3: 32-bit UART + parity + bug injection
│   ├── uart.v                    # RTL: 32-bit UART with parity support
│   ├── uart_test.py              # Testbench: corrupt parity injection (~20%)
│   ├── uart_coverage_parity.yml  # Coverage report (generated)
│   ├── Testplan.md               # Verification test plan document
│   ├── Readme.md                 # Module-level description
│   └── Makefile                  # Run: cd uart_32_parity && make
│
├── 📂 uart_cocotb_new_32/        ← Module 4: Full coverage (CoverPoint + CoverCross)
│   ├── uart.v                    # RTL: 32-bit UART
│   ├── uart_test.py              # Testbench: TX bit-stream + RX + baud coverage
│   ├── uart_coverage.yml         # Coverage report (generated)
│   ├── Testplan.md               # Verification test plan document
│   ├── Readme.md                 # Module-level description
│   └── Makefile                  # Run: cd uart_cocotb_new_32 && make
│
├── 📂 uart_tx/                   ← Module 5: Standalone TX verification
│   ├── uart_tx.v                 # RTL: UART Transmitter only
│   ├── test_uart_tx.py           # Testbench: TX-only tests
│   ├── uart_coverage.yml         # Coverage report (generated)
│   ├── Makefile                  # Run: cd uart_tx && make
│   └── coverage/
│       └── test_coverage.py      # Coverage utility for TX module
│
├── 📂 tests/                     ← RISC-V Assembly instruction tests (23 programs)
│   ├── add.S                     # ADD — arithmetic addition
│   ├── addi.S                    # ADDI — immediate addition
│   ├── and.S                     # AND — bitwise AND
│   ├── branch.S                  # BEQ, BNE — conditional branches
│   ├── branchandjump.S           # JAL, JALR — jump and branch combined
│   ├── div.S                     # DIV — division
│   ├── factorial.S               # MUL, SUB, BEQ — factorial via loop
│   ├── fibonacci.S               # ADD, BEQ, BNE — Fibonacci series
│   ├── gcd.S                     # REM — GCD (Euclidean algorithm)
│   ├── illegal.S                 # Illegal opcodes — trap/exception handling
│   ├── jumpandlink.S             # JAL, JALR — jump and link
│   ├── load.S                    # LB, LH, LW, LD — memory loads
│   ├── max.S                     # BGT — maximum of two values
│   ├── mul.S                     # MUL — multiplication
│   ├── natural.S                 # Loop — natural number sequence
│   ├── oddeven.S                 # ANDI — odd/even detection
│   ├── or.S                      # OR — bitwise OR
│   ├── prime.S                   # DIV, REM — primality test
│   ├── reverse.S                 # LW, SW — array reversal
│   ├── sort.S                    # Bubble sort using LW/SW/BLE
│   ├── store.S                   # SB, SH, SW, SD — memory stores
│   ├── sub.S                     # SUB — subtraction
│   └── xor.S                     # XOR — bitwise XOR
│
├── 📂 docs/
│   └── RISCV_REPORT.pdf          # Full internship project report
│
├── 📂 env/                       # Linker scripts and startup env for assembly tests
├── Makefile                      # Top-level: runs RISC-V assembly tests via Spike
├── .gitignore
└── README.md
```

---

## 4. Module 1 — `uart_project` (8-bit UART + Parity)

### What it verifies
Basic 8-bit UART communication across **three parity modes** using a loopback setup (TX feeds directly to RX).

### RTL Design
| File | Module | Purpose |
|------|--------|---------|
| `uart_tx.v` | `uart_tx` | Serialises 8-bit parallel data → serial TX line |
| `uart_rx.v` | `uart_rx` | Deserialises RX line → 8-bit parallel data |
| `uart_wrapper.v` | `uart_wrapper` | Connects TX output to RX input (loopback) |

### Testbench — `test_uart.py`

Sends `0xA5` (`10100101` in binary — a good test pattern as it alternates bits) through all three parity modes:

```
Mode 0: No Parity   → frame = START + 8 data bits + STOP
Mode 1: Even Parity → frame = START + 8 data bits + EVEN parity bit + STOP
Mode 2: Odd Parity  → frame = START + 8 data bits + ODD parity bit  + STOP
```

**Assertions checked:**
- `received_data == 0xA5` — data integrity preserved
- `parity_error == 0` — no false parity errors triggered

### Coverage (`coverage/coverage.py`)

```python
@CoverPoint("uart_tx.parity_mode", bins=[0, 1, 2])           # all 3 modes
@CoverPoint("uart_tx.tx_data",     bins=[0x00, 0xA5, 0xFF])  # data extremes + test value
@CoverCross("uart_tx.cross.parity_data",
            items=["uart_tx.parity_mode", "uart_tx.tx_data"]) # all 9 combinations
```

---

## 5. Module 2 — `uart_project2` (32-bit UART)

### What it verifies
Extends the basic UART to **32-bit data width**. Verifies that the transmitter and receiver correctly handle wider data words without parity.

### RTL Design
`uart.v` contains three modules:
- `uart_tx` — 32-bit serialiser
- `uart_rx` — 32-bit deserialiser with mid-bit sampling
- `uart_top` — Connects TX and RX; exposes all control ports

### Testbench — `uart_test.py`

Tests a **randomised set of 20 patterns** per run:

```python
test_vals = [
    0x00000000,  # All zeros — stresses RX idle detection
    0xFFFFFFFF,  # All ones  — tests no false stop bit
    0xAAAAAAAA,  # 1010...   — worst-case ISI (Inter-Symbol Interference)
    0x55555555,  # 0101...   — opposite alternating pattern
    0xA5A5A5A5,  # Mixed     — common test vector
    0x5A5A5A5A,
    0x12345678,  # Ascending bytes
    0xDEADBEEF,  # Well-known debug pattern
    0xCAFEBABE,
    0xFEEDFACE,
] + random.sample(range(0, 2**32), 10)   # 10 random 32-bit values
```

**How TX verification works:** The testbench captures the raw serial bit-stream from `tx` and reconstructs it bit by bit:
```python
expected_bits = [0]  +  [(data >> i) & 1 for i in range(32)]  +  [1]
#               START    32 data bits (LSB first)                STOP
```
Then asserts `actual_bits == expected_bits` — validating start bit, every data bit, and stop bit position.

---

## 6. Module 3 — `uart_32_parity` (32-bit + Parity + Bug Detection)

### What it verifies
32-bit UART with parity enabled — specifically designed to **detect the parity misalignment bug**.

### Configuration
| Parameter | Value |
|-----------|-------|
| `DATA_WIDTH` | 32 bits |
| `CLK_PER_BIT` | 16 cycles |
| `PARITY_EN` | Enabled |
| `PARITY_TYPE` | `0` = Even parity |

### Bug Injection Strategy

Every **5th transaction** deliberately sends a **corrupt (flipped) parity bit**:
```python
corrupt = (i % 5 == 0)   # ~20% of transactions are corrupted

if corrupt_parity:
    parity_bit ^= 1       # Flip the parity bit
```

**Assertions:**
```python
if corrupt:
    assert parity_err == 1   # Expect error detection
else:
    assert parity_err == 0   # Expect clean reception
```

### Parity Calculation
```python
def calc_parity(data, parity_type=0):
    ones = bin(data).count("1")
    return (ones % 2) ^ parity_type
    # parity_type=0 → Even: result bit makes total 1s even
    # parity_type=1 → Odd:  result bit makes total 1s odd
```

### Coverage Points
```python
@CoverPoint("uart_tx.data",
    bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])

@CoverPoint("uart_rx.data",
    bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])

@CoverPoint("uart_rx.parity_error",
    bins=[0, 1])   # Must see both: clean frames AND error frames
```

---

## 7. Module 4 — `uart_cocotb_new_32` (Full Coverage)

### What it verifies
The most comprehensive testbench — tests **TX bit-stream integrity**, **RX data reconstruction**, and collects **cross-coverage** between data patterns and baud rates.

### TX Bit-Stream Validation
Rather than checking the parallel output, this module **monitors the serial TX wire** directly:

```
Step 1: Assert tx_start — begins transmission
Step 2: Wait for FallingEdge(tx) — detects START bit (LOW)
Step 3: Sample each of the 32 data bits at mid-bit timing
Step 4: Sample STOP bit — must be HIGH
Step 5: Compare against expected bit array
```

This is the strictest form of verification — any timing offset or bit-flip is caught at the **protocol level**.

### Coverage Points with Baud Rate
```python
@CoverPoint("uart_tx.data", bins=[0x00000000, 0xFFFFFFFF, 0xAAAAAAAA, 0x55555555, 0xA5A5A5A5])
@CoverPoint("uart_tx.baud", bins=[16])       # CLK_PER_BIT = 16
@CoverPoint("uart_rx.data", bins=[...])
@CoverPoint("uart_rx.baud", bins=[16])
```

Coverage is exported to `uart_coverage.yml` and printed to console after each run.

---

## 8. Module 5 — `uart_tx` (Standalone TX)

### What it verifies
Isolates and verifies **only the transmitter module** independently, before integrating with the full RX loopback.

This is important because it validates:
- Correct serialisation of all 32 data bits
- Correct start bit timing
- Correct stop bit timing
- `busy` signal behaviour during transmission

---

## 9. RISC-V Assembly Tests

These programs test the **SHAKTI C-Class core's instruction set** using the **Spike ISA simulator**. They are compiled with `riscv64-unknown-elf-gcc` and run on Spike with commit logging enabled.

### How the Makefile works

```
make run TEST=tests/add.S
         │
         ├─ 1. Compile → riscv64-unknown-elf-gcc  →  .elf
         ├─ 2. Disassemble → riscv64-unknown-elf-objdump  →  .disass
         └─ 3. Simulate → spike --log-commits  →  .dump (commit log)
```

The `.dump` file contains a log of every instruction committed by the core — this is used to verify correct execution and detect the core-level ALU bug.

### Assembly Test Programs

| # | File | Instructions Tested | Purpose |
|---|------|--------------------|-----------------------------|
| 1 | `add.S` | `ADD` | Addition edge cases, data forwarding |
| 2 | `addi.S` | `ADDI` | Immediate addition, signed/unsigned |
| 3 | `and.S` | `AND` | Bitwise AND |
| 4 | `branch.S` | `BEQ`, `BNE` | Conditional branches |
| 5 | `branchandjump.S` | `BEQ`, `BNE`, `JAL`, `JALR` | Branch + jump combined |
| 6 | `div.S` | `DIV` | Division, zero handling |
| 7 | `factorial.S` | `MUL`, `SUB`, `BEQ` | Factorial using loop |
| 8 | `fibonacci.S` | `ADD`, `BEQ`, `BNE` | Fibonacci series |
| 9 | `gcd.S` | `REM`, `BEQ`, `MV` | Greatest Common Divisor |
| 10 | `illegal.S` | Invalid opcodes, CSR | Trap and exception handling |
| 11 | `jumpandlink.S` | `JAL`, `JALR` | Return address handling |
| 12 | `load.S` | `LB`, `LH`, `LW`, `LD` | Memory loads, sign extension |
| 13 | `max.S` | `BGT`, `ADD`, `MV` | Maximum of two values |
| 14 | `mul.S` | `MUL` | Multiplication, overflow |
| 15 | `natural.S` | Loop, Compare | Natural number sequence |
| 16 | `oddeven.S` | `ANDI`, `BEQ`, `BNE` | Odd/even detection |
| 17 | `or.S` | `OR` | Bitwise OR |
| 18 | `prime.S` | `DIV`, `REM`, `BEQ`, `BNE` | Primality test |
| 19 | `reverse.S` | `LW`, `SW`, loops | Array reversal |
| 20 | `sort.S` | `LW`, `SW`, `BLE` | Bubble sort |
| 21 | `store.S` | `SB`, `SH`, `SW`, `SD` | Memory stores, all widths |
| 22 | `sub.S` | `SUB` | Subtraction |
| 23 | `xor.S` | `XOR` | Bitwise XOR |

---

## 10. Bug Reports

### Bug 1 — Core-Level ALU Bug

| Field | Details |
|-------|---------|
| **Location** | SHAKTI C-Class core — ALU (Arithmetic Logic Unit) |
| **Trigger** | Running `add.S` with specific operand values |
| **Symptom** | `ADD` instruction produced wrong result for certain inputs |
| **Detection method** | Compared Spike commit log (`.dump`) against expected register values |
| **Root cause** | Incorrect implementation in the ALU path |
| **Fix** | Identified and reported to the upstream SHAKTI repository |

### Bug 2 — UART Protocol Bug (Parity Misalignment in 32-bit Mode)

| Field | Details |
|-------|---------|
| **Location** | `uart.v` — parity generation logic |
| **Trigger** | Enabling parity in 32-bit UART mode |
| **Symptom** | `parity_error` asserted even on valid frames; TX/RX mismatch |
| **Detection method** | `uart_32_parity/uart_test.py` monitor failure + GTKWave waveform inspection |
| **Root cause** | Parity bit was computed over fewer than 32 bits — misaligned with data width |
| **Fix** | Corrected parity generation logic in `uart.v` to span all 32 data bits; added `CoverPoint("uart_rx.parity_error", bins=[0,1])` to catch regressions |

---

## 11. Coverage Results

All coverage bins were hit — **100% functional coverage** achieved across all modules.

| Coverage Metric | % | What was verified |
|-----------------|---|-------------------|
| **Overall Functional** | **100%** | All coverpoints and covergroups fully exercised |
| **TX Data Patterns** | **100%** | `0x00000000` `0x55555555` `0xA5A5A5A5` `0xAAAAAAAA` `0xFFFFFFFF` |
| **RX Data Patterns** | **100%** | Same 5 patterns validated at receiver output |
| **Parity Error** | **100%** | Both states: Parity OK (24 hits) · Parity Error (6 hits) |
| **Start Bit** | **100%** | Correct LOW level, timing, and duration |
| **Stop Bit** | **100%** | Correct HIGH level, timing, and duration |
| **Register-Level** | **100%** | Baud rate, parity type, parity enable all verified |
| **Parity Modes (8-bit)** | **100%** | None / Even / Odd — all three modes exercised |
| **CoverCross (8-bit)** | **100%** | All 9 parity_mode × tx_data combinations hit |

---

## 12. Tools & Setup

| Tool | Version | Purpose |
|------|---------|---------|
| **Python** | 3.6+ | Testbench language |
| **cocotb** | ≥ 1.8 | Hardware simulation framework (coroutine-based) |
| **cocotb-coverage** | ≥ 2.0 | Functional coverage collection |
| **Icarus Verilog** (`iverilog`) | ≥ 11 | Verilog RTL simulation engine |
| **GTKWave** | — | Waveform viewer for `.vcd` files |
| **riscv64-unknown-elf-gcc** | — | RISC-V cross-compiler for assembly tests |
| **Spike** | — | RISC-V ISA simulator (runs `.elf` files) |

### Install Dependencies

```bash
# Python packages
pip install cocotb cocotb-coverage

# Icarus Verilog (Linux)
sudo apt install iverilog

# GTKWave (optional, for waveform viewing)
sudo apt install gtkwave
```

---

## 13. How to Run

### UART Testbenches

Each module has its own `Makefile`. Navigate into the folder and run `make`:

```bash
# Module 1 — 8-bit UART with parity modes
cd uart_project
make

# Module 2 — 32-bit UART basic TX + RX
cd uart_project2
make

# Module 3 — 32-bit UART with parity + bug injection
cd uart_32_parity
make

# Module 4 — Full coverage: CoverPoint + CoverCross + baud
cd uart_cocotb_new_32
make

# Module 5 — Standalone TX only
cd uart_tx
make
```

Each run generates:
- `results.xml` — pass/fail for each test case
- `*.yml` — functional coverage report
- `*.vcd` — waveform dump (open with GTKWave)

### Viewing Waveforms

```bash
gtkwave sim_build/uart_sim.vcd
```

Look for `io_uart_txd` and `io_uart_rxd` signals to observe start bit, data bits, parity bit, and stop bit transitions.

### RISC-V Assembly Tests

Compile and run any assembly program on Spike:

```bash
# Run a single test
make run TEST=tests/add.S

# Run another
make run TEST=tests/fibonacci.S

# Clean build artifacts for a test
make clean TEST=tests/add.S
```

**Output files** (in `work/<testname>/`):
| File | Content |
|------|---------|
| `<name>.elf` | Compiled RISC-V binary |
| `<name>.disass` | Human-readable disassembly |
| `<name>.dump` | Spike commit log (every instruction executed) |

---

## References

- [SHAKTI Processor — IIT Madras](https://shakti.org.in/)
- [Vyoma Systems](https://vyomasystems.com/)
- [Cocotb Documentation](https://docs.cocotb.org/)
- [cocotb-coverage](https://cocotb-coverage.readthedocs.io/)
- [Icarus Verilog](https://steveicarus.github.io/iverilog/)
- [RISC-V ISA Specification](https://riscv.org/technical/specifications/)
- [Spike RISC-V Simulator](https://github.com/riscv-software-src/riscv-isa-sim)
