# Test sub instruction.

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  TEST_RR_OP(1, sub, 0,    5, 5)
  TEST_RR_OP(2, sub, 3,    8, 5)
  TEST_RR_OP(3, sub, -2,   3, 5)
  TEST_RR_OP(4, sub, -0x8000000000000000, 0, 0x8000000000000000)

  TEST_RR_SRC1_EQ_DEST(5, sub, 2, 5, 3)
  TEST_RR_SRC2_EQ_DEST(6, sub, 1, 4, 3)
  TEST_RR_SRC12_EQ_DEST(7, sub, 0, 6)

  TEST_PASSFAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
TEST_DATA
RVTEST_DATA_END
