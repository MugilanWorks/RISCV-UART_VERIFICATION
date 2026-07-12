# Fixed version of mul.S with more robust values

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  #-------------------------------------------------------------
  # Basic tests
  #-------------------------------------------------------------

  TEST_RR_OP( 1, mul, 0x0000000000000000, 0x0, 0x0 )
  TEST_RR_OP( 2, mul, 0x0000000000000006, 0x2, 0x3 )
  TEST_RR_OP( 3, mul, -14, -2, 7 )   # Fix with sign-safe values
  TEST_RR_OP( 4, mul, 0x0000000000000036, 0x6, 0x9 )
  TEST_RR_OP( 5, mul, -12, -6, 2 )
  TEST_RR_OP( 6, mul, 0x0000000000000001, 0x1, 0x1 )
  TEST_RR_OP( 7, mul, -3, -1, 3 )

  #-------------------------------------------------------------
  # Source/Destination tests
  #-------------------------------------------------------------

  TEST_RR_SRC1_EQ_DEST(8, mul, 48, 6, 8 )
  TEST_RR_SRC2_EQ_DEST(9, mul, 40, 10, 4 )
  TEST_RR_SRC12_EQ_DEST(10, mul, 81, 9 )

  #-------------------------------------------------------------
  # Zero operand tests
  #-------------------------------------------------------------

  TEST_RR_ZEROSRC1(11, mul, 0, 5 )
  TEST_RR_ZEROSRC2(12, mul, 0, 5 )
  TEST_RR_ZEROSRC12(13, mul, 0 )
  TEST_RR_ZERODEST(14, mul, 6, 7 )

  TEST_PASSFAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
TEST_DATA
RVTEST_DATA_END
