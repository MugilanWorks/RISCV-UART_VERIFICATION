#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  # Compute GCD of a = 48 and b = 18
  li t0, 48      # a
  li t1, 18      # b

loop:
  beq t1, zero, done
  rem t2, t0, t1
  mv t0, t1
  mv t1, t2
  j loop

done:
  li a0, 6       # expected GCD
  bne t0, a0, fail

  RVTEST_PASS

fail:
  RVTEST_FAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
RVTEST_DATA_END
