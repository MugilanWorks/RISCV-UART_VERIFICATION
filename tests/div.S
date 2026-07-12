#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  # Basic division tests
  TEST_RR_OP( 1, div, 0, 0, 1 )              # 0 / 1 = 0
  TEST_RR_OP( 2, div, 3, 6, 2 )              # 6 / 2 = 3
  TEST_RR_OP( 3, div, -3, -6, 2 )            # -6 / 2 = -3
  TEST_RR_OP( 4, div, -3, 6, -2 )            # 6 / -2 = -3
  TEST_RR_OP( 5, div, 3, -6, -2 )            # -6 / -2 = 3

  # Division by zero (should give -1)
  TEST_RR_OP( 6, div, -1, 5, 0 )             # 5 / 0 = -1 (per RISC-V spec)

  # Dividing INT_MIN by -1 (overflow, result is INT_MIN)
  TEST_RR_OP( 7, div, 0x8000000000000000, 0x8000000000000000, 1 )
  TEST_RR_OP( 8, div, 0x8000000000000000, 0x8000000000000000, -1 )

  # Source/dest overlap tests
  TEST_RR_SRC1_EQ_DEST(9, div, 2, 6, 3 )
  TEST_RR_SRC2_EQ_DEST(10, div, 3, 9, 3 )
  TEST_RR_SRC12_EQ_DEST(11, div, 1, 7 )

  # Zero operand tests
  TEST_RR_ZEROSRC1(12, div, 0, 5 )
  TEST_RR_ZEROSRC2(13, div, -1, 5 )           # div by zero returns -1
  TEST_RR_ZEROSRC12(14, div, -1 )

  TEST_PASSFAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
TEST_DATA
RVTEST_DATA_END
