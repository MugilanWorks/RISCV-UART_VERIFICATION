# UART Verification Test Plan (32-bit)

## Design Under Test (DUT)

- Module: `uart_top`
- Submodules: `uart_tx`, `uart_rx`
- Parameters:
  - `DATA_WIDTH = 32`
  - `CLK_PER_BIT = 16`

---

## Verification Objectives

| Feature                | Description                                  | Coverage Type |
|------------------------|----------------------------------------------|----------------|
| TX start bit           | Check start bit (logic 0) is sent first      | Functional     |
| TX data bits           | Check 32-bit data is transmitted LSB-first   | Functional     |
| TX stop bit            | Ensure stop bit (logic 1) is sent            | Functional     |
| TX busy signal         | Asserted during transmission                 | Observational  |
| RX start bit detection | Detect logic 0 falling edge                  | Functional     |
| RX data reception      | Correct bit sampling and reconstruction      | Functional     |
| RX stop bit validation | Logic 1 after data                           | Functional     |
| RX valid signal        | Asserted only for valid frame                | Functional     |
| Baud rate parameter    | CLK_PER_BIT = 16 is tested                   | Parameterized  |

---

## Test Cases

### TX Test: `uart_tx_test`
- Sends various 32-bit patterns
- Samples and verifies output serial bitstream
- Checks start, data, and stop bits
- Asserts correctness and updates coverage

### RX Test: `uart_rx_test`
- Simulates serial input bitstream
- Samples input using mid-bit sampling
- Validates received data and stop bit
- Checks `rx_valid` and coverage points

### Combined Coverage: `uart_combined_coverage_report`
- Merges TX and RX coverage
- Exports `uart_coverage.yml`
- Prints coverage statistics to console

---

## Test Data Patterns

| Pattern        | Description            |
|----------------|------------------------|
| 0x00000000     | All zeros              |
| 0xFFFFFFFF     | All ones               |
| 0xAAAAAAAA     | Alternating 1010...    |
| 0x55555555     | Alternating 0101...    |
| 0xA5A5A5A5     | Mixed edge pattern     |
| Random values  | 10 randomly generated  |

---

## Pass/Fail Criteria

- **Pass**: TX and RX behave as expected, all assertions pass
- **Fail**: Any mismatch in bits, timeout, or missing valid signal

---

## Coverage Goals

- Cover 100% of the defined data patterns
- Cover baud rate usage (`CLK_PER_BIT = 16`)

---

## Future Scope

- Add parity bit checking
- Support variable `CLK_PER_BIT`
- Test multiple stop bits
- Add noise/error injection
