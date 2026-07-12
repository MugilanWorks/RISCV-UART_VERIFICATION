#*****************************************************************************
# branchandjump.S
#-----------------------------------------------------------------------------
# Test beq and bne instructions.
#

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  li t0, 10       # Load immediate 10 into t0
  li t1, 10       # Load immediate 10 into t1
  li t2, 20       # Load immediate 20 into t2

  # Test BEQ: t0 == t1, so it should branch to label_equal
  beq t0, t1, label_equal
  j fail_beq      # This should NOT happen

label_equal:
  # Test BNE: t0 != t2, so it should branch to label_notequal
  bne t0, t2, label_notequal
  j fail_bne      # This should NOT happen

label_notequal:
  TEST_PASSFAIL   # Reached here = test passed

fail_beq:
  li a0, 1        # Non-zero a0 = fail
  TEST_FAIL

fail_bne:
  li a0, 2        # Different fail code
  TEST_FAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
