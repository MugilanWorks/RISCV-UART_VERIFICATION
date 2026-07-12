#include "riscv_test.h"
#include "test_macros.h"

RVTEST_RV64U
RVTEST_CODE_BEGIN

  li t0, 7         # N = 7
  li t1, 2         # divisor = 2
  li t2, 0         # flag = 0 (0 = prime)

check_loop:
  mul t3, t1, t1
  bgt t3, t0, verify    # if divisor^2 > N, done
  rem t4, t0, t1        # t4 = N % divisor
  beqz t4, not_prime    # if remainder is 0 => not prime
  addi t1, t1, 1
  j check_loop

verify:
  li a0, 0         # expected flag = 0 (prime)
  bne t2, a0, fail
  RVTEST_PASS

not_prime:
  li t2, 1         # flag = 1 (not prime)
  j verify

fail:
  RVTEST_FAIL

RVTEST_CODE_END

.data
RVTEST_DATA_BEGIN
  TEST_DATA
RVTEST_DATA_END
