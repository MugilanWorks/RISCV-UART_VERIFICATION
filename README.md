# RISC-V Assembly Test Programs

This repository contains a set of RISC-V assembly test programs designed to validate various instruction types, control flow, privilege levels, traps, and exception handling mechanisms.

| S.No | File Name           | Instruction(s) Tested               | Description                                                                 |
|------|---------------------|-------------------------------------|-----------------------------------------------------------------------------|
| 1    | `add.S`             | `ADD`                               | Tests arithmetic addition including edge cases and data forwarding         |
| 2    | `addi.S`            | `ADDI`                              | Tests immediate addition with signed and unsigned values                   |
| 3    | `and.S`             | `AND`                               | Tests bitwise AND operation between various register combinations          |
| 4    | `branch.S`          | `BEQ`, `BNE`                        | Tests basic conditional branching instructions                             |
| 5    | `branchandjump.S`   | `BEQ`, `BNE`, `JAL`, `JALR`         | Tests both conditional branching and jump instructions                     |
| 6    | `div.S`             | `DIV`                               | Tests division with different signed inputs and zero handling              |
| 7    | `factorial.S`       | `MUL`, `SUB`, `BEQ`                 | Computes factorial using loop, tests arithmetic and control flow           |
| 8    | `fibonacci.S`       | `ADD`, `BEQ`, `BNE`                 | Computes Fibonacci series to test loops and conditional branches           |
| 9    | `gcd.S`             | `REM`, `BEQ`, `MV`                  | Computes GCD using Euclidean algorithm via modulo and loop                 |
| 10   | `illegal.S`         | Invalid opcodes, CSR instructions   | Triggers exceptions to test trap and interrupt handling                    |
| 11   | `jumpandlink.S`     | `JAL`, `JALR`                       | Tests jump and link behavior with return address handling                  |
| 12   | `load.S`            | `LB`, `LH`, `LW`, `LD`              | Tests memory load operations with alignment and sign-extension checks      |
| 13   | `max.S`             | `BGT`, `ADD`, `MV`                  | Finds maximum of two values using conditional branches                     |
| 14   | `mul.S`             | `MUL`                               | Tests register-based multiplication and overflow behavior                  |
| 15   | `natural.S`         | Looping, Comparison                 | Generates a sequence of natural numbers using loops                        |
| 16   | `oddeven.S`         | `ANDI`, `BEQ`, `BNE`                | Checks whether a number is odd or even                                     |
| 17   | `or.S`              | `OR`                                | Tests bitwise OR between registers                                         |
| 18   | `prime.S`           | `DIV`, `REM`, `BEQ`, `BNE`          | Checks whether a number is prime using trial division                      |
| 19   | `reverse.S`         | `LW`, `SW`, loop instructions        | Reverses an array using register-based memory access                       |
| 20   | `sort.S`            | `LW`, `SW`, `BLE`, loop instructions| Sorts an array using bubble sort                                           |
| 21   | `store.S`           | `SB`, `SH`, `SW`, `SD`              | Tests memory store operations with various data sizes                      |
| 22   | `sub.S`             | `SUB`                               | Tests subtraction with different operand ranges                            |
| 23   | `xor.S`             | `XOR`                               | Tests bitwise XOR between registers                                        |

---

## How to Run

To compile and run a specific test:
```bash
make run TEST=tests/<filename>.S
