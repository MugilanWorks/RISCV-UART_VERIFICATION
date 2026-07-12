# addi.S — Minimal working RISC-V test file

#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  TEST_IMM_OP( 2, addi, 1, 0, 1 );
  TEST_IMM_OP( 3, addi, 5, 2, 3 );
  TEST_IMM_OP( 4, addi, -1, 0, -1 );
  TEST_IMM_OP( 5, addi, 0, -1, 1 );
  TEST_IMM_OP( 6, addi, 2047, 0, 2047 );
  TEST_IMM_OP( 7, addi, -2048, 0, -2048 );

  TEST_PASSFAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
