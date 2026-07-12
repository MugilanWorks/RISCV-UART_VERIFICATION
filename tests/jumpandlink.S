#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  la t0, return_point       # t0 = address of return_point
  jal ra, target            # jump to 'target', ra = return_point
  li a0, 1
  ecall                     # if control reaches here, jal failed

target:
  bne ra, t0, fail_check    # check if return address is correct
  li a0, 0
  ecall                     # success

fail_check:
  li a0, 2
  ecall                     # ra mismatch

return_point:

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
