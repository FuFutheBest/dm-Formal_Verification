/* harness.c (IMMUTABLE - pinned by SHA256SUMS).
 * Tests the three functions of student_fix.h. Edit only student_fix.h and
 * proof/Proof.v.
 *
 * Specification (for all int x, y; no undefined behavior is allowed):
 *   safe_div(x, y) = 0        if y == 0
 *                    INT_MIN  if x == INT_MIN and y == -1
 *                    x / y    otherwise
 *   safe_mod(x, y) = x        if y == 0
 *                    0        if y == -1
 *                    x % y    otherwise
 *   safe_abs(x)    = INT_MAX  if x == INT_MIN
 *                    |x|      otherwise
 */
#define ASSERT(c)                                                              \
  do {                                                                         \
    if (!(c))                                                                  \
      __builtin_trap();                                                        \
  } while (0)
#define OPAQUE(x) __asm__ volatile("" : "+r"(x))

#include "student_fix.h"

static inline __attribute__((noreturn)) void sys_exit(long code) {
  register long a0 __asm__("a0") = code;
  register long a7 __asm__("a7") = 94;
  __asm__ volatile("ecall" ::"r"(a0), "r"(a7));
  __builtin_unreachable();
}

#define CHECK2(f, x, y, want)                                                  \
  do {                                                                         \
    int a_ = (x), b_ = (y);                                                    \
    OPAQUE(a_);                                                                \
    OPAQUE(b_);                                                                \
    int r_ = f(a_, b_);                                                        \
    OPAQUE(r_);                                                                \
    ASSERT(r_ == (want));                                                      \
  } while (0)
#define CHECK1(f, x, want)                                                     \
  do {                                                                         \
    int a_ = (x);                                                              \
    OPAQUE(a_);                                                                \
    int r_ = f(a_);                                                            \
    OPAQUE(r_);                                                                \
    ASSERT(r_ == (want));                                                      \
  } while (0)

__attribute__((noreturn)) void _start(void) {
  CHECK2(safe_div, 36, 2, 18);
  CHECK2(safe_div, -45, 3, -15);
  CHECK2(safe_div, 10, 0, 0);
  CHECK2(safe_div, -2147483647 - 1, -1, -2147483647 - 1);

  CHECK2(safe_mod, 17, 5, 2);
  CHECK2(safe_mod, -17, 5, -2);
  CHECK2(safe_mod, 9, 0, 9);
  CHECK2(safe_mod, -2147483647 - 1, -1, 0);

  CHECK1(safe_abs, -7, 7);
  CHECK1(safe_abs, 2147483647, 2147483647);
  CHECK1(safe_abs, -2147483647 - 1, 2147483647);

  sys_exit(0);
}
