#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  # F(0) = 0
  li t0, 0

  # F(1) = 1
  li t1, 1

  # Counter = 2 (starting from F(2))
  li t2, 2

  # Target = 10
  li t3, 10

loop:
  bgt t2, t3, verify  # Exit loop if counter > 10
  add t4, t0, t1      # t4 = t0 + t1
  mv t0, t1           # t0 = t1
  mv t1, t4           # t1 = t4
  addi t2, t2, 1      # counter++
  j loop

verify:
  li a0, 55           # Expected result
  bne t1, a0, fail    # Compare

  RVTEST_PASS         # If match

fail:
  RVTEST_FAIL         # If not match

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
TEST_DATA
RVTEST_DATA_END
