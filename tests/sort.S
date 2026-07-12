#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  la x5, arr         # x5 = base address of arr
  li x6, 4           # x6 = n = 4
  li x7, 0           # x7 = i

outer:
  bge x7, x6, verify
  li x8, 0           # x8 = j

inner:
  li x9, 4
  sub x9, x9, x7     # x9 = n - i
  addi x9, x9, -1    # x9 = n - i - 1
  bge x8, x9, end_inner

  slli x10, x8, 2    # x10 = j * 4
  add x11, x5, x10   # x11 = &arr[j]
  lw x12, 0(x11)     # x12 = arr[j]
  lw x13, 4(x11)     # x13 = arr[j+1]

  ble x12, x13, skip_swap
  sw x13, 0(x11)     # swap arr[j] and arr[j+1]
  sw x12, 4(x11)

skip_swap:
  addi x8, x8, 1
  j inner

end_inner:
  addi x7, x7, 1
  j outer

verify:
  lw x6, 0(x5)
  li x10, 5
  bne x6, x10, fail

  lw x6, 4(x5)
  li x10, 10
  bne x6, x10, fail

  lw x6, 8(x5)
  li x10, 15
  bne x6, x10, fail

  lw x6, 12(x5)
  li x10, 20
  bne x6, x10, fail

  RVTEST_PASS

fail:
  RVTEST_FAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  .align 2
arr:
  .word 15, 5, 20, 10
RVTEST_DATA_END
