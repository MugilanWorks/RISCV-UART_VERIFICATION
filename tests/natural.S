#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  li t0, 0         # sum = 0
  li t1, 1         # i = 1
  li t2, 10        # N = 10

loop:
  bgt t1, t2, verify   # if i > N, go to verify
  add t0, t0, t1       # sum += i
  addi t1, t1, 1       # i++
  j loop

verify:
  li a0, 55            # expected sum = 1+2+...+10 = 55
  bne t0, a0, fail     # if result != 55, fail

  RVTEST_PASS

fail:
  RVTEST_FAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
