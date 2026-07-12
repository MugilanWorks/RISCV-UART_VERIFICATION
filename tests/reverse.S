#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  la t0, array     # base address
  li t1, 0         # i
  li t2, 4         # j

loop:
  bge t1, t2, done

  slli t3, t1, 2
  slli t4, t2, 2

  add t5, t0, t3   # &array[i]
  add t6, t0, t4   # &array[j]

  lw a0, 0(t5)
  lw a1, 0(t6)

  sw a1, 0(t5)
  sw a0, 0(t6)

  addi t1, t1, 1
  addi t2, t2, -1
  j loop

done:
  # check array == 50, 40, 30, 20, 10
  lw t1, 0(t0)
  li a0, 50
  bne t1, a0, fail

  lw t1, 4(t0)
  li a0, 40
  bne t1, a0, fail

  lw t1, 8(t0)
  li a0, 30
  bne t1, a0, fail

  lw t1, 12(t0)
  li a0, 20
  bne t1, a0, fail

  lw t1, 16(t0)
  li a0, 10
  bne t1, a0, fail

  RVTEST_PASS

fail:
  RVTEST_FAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
array: .word 10, 20, 30, 40, 50
RVTEST_DATA_END
