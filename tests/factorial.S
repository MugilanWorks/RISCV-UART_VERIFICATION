#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  # Compute factorial of 5
  li t0, 1         # t0 = result = 1
  li t1, 1         # t1 = counter = 1
  li t2, 5         # t2 = N = 5

loop:
  bgt t1, t2, verify  # if counter > N, go to verify
  mul t0, t0, t1      # result *= counter
  addi t1, t1, 1      # counter++
  j loop

verify:
  li a0, 120          # Expected result = 5! = 120
  bne t0, a0, fail    # if result != expected, fail

  RVTEST_PASS         # Success

fail:
  RVTEST_FAIL         # Failure

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
