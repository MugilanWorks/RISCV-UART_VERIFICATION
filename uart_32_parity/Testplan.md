# Verification Test Plan: UART with 32-bit Data and Parity Support

---

## Design Under Test (DUT)

**Module:** `uart_top`  
**Components:** `uart_tx`, `uart_rx`  
**Functionality:** UART transmission and reception of 32-bit data with parity control

---

## Configuration Parameters

| Parameter      | Description                             | Value   |
|----------------|-----------------------------------------|---------|
| `DATA_WIDTH`   | Width of transmitted/received data      | 32 bits |
| `CLK_PER_BIT`  | Clock cycles per UART bit               | 16      |
| `PARITY_EN`    | Enable parity bit                       | Enabled |
| `PARITY_TYPE`  | Parity type                             | Even    |

---

## Verification Objectives

| Objective ID | Feature                                  | Verification Method |
|--------------|-------------------------------------------|---------------------|
| VTX01        | Correct UART transmission                 | Directed            |
| VRX01        | Correct UART reception                    | Directed            |
| VPAR01       | Even parity generation and checking       | Directed + Coverage |
| VPAR02       | Detection of parity errors (injected)     | Directed            |
| VCOV01       | Functional coverage of known patterns     | Coverage            |

---

## Testcases

| Testcase                        | Description                                                  |
|--------------------------------|--------------------------------------------------------------|
| `uart_tx_test_with_parity`     | Transmit selected 32-bit patterns with parity enabled        |
| `uart_rx_test_with_parity`     | Receive data and validate correctness and parity behavior    |
| `uart_combined_coverage_report`| Aggregate functional coverage for all bins                   |

---

## Test Inputs

| Category         | Description                                 | Values Used                                      |
|------------------|---------------------------------------------|--------------------------------------------------|
| Data Patterns    | Known test patterns                         | `0x00000000`, `0xFFFFFFFF`, `0xAAAAAAAA`, etc.   |
| Random Patterns  | Additional randomized values                | 5 values sampled from `0` to `2^32 - 1`          |
| Parity Injection | Parity bit inverted every 5th test pattern  | Introduced using `corrupt_parity=True` flag      |

---

## Coverage Metrics

### Functional Coverage

| CoverPoint             | Bins                                                        |
|------------------------|-------------------------------------------------------------|
| `uart_tx.data`         | Five known patterns                                          |
| `uart_rx.data`         | Same five patterns as tx                                     |
| `uart_rx.parity_error` | `[0]` — No error, `[1]` — Error due to corrupted parity bit  |

---

## Tools and Methodology

- **Verification Language**: Python with Cocotb
- **Simulation Tool**: Icarus Verilog (`iverilog`)
- **Coverage Tool**: `cocotb-coverage`
- **Automation**: `Makefile`

---

## Exit Criteria

- All testcases pass without assertion failures.
- Coverage bins hit 100% for all defined functional points.
- Parity error detection verified with injected errors.
