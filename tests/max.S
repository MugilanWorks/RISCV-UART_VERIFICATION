#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  li t0, 21       # a
  li t1, 30       # b

  bge t0, t1, use_t0
  mv t2, t1       # max = b
  j verify

use_t0:
  mv t2, t0       # max = a

verify:
  li a0, 30
  bne t2, a0, fail
  RVTEST_PASS

fail:
  RVTEST_FAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
