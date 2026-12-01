/* demo.c: three statements and one assertion, no library at all.
 * The empty asm "hides" each value from the optimiser, so -Os cannot fold the
 * assertion away: the check really is in the binary. */
#define ASSERT(c)                                                              \
  do {                                                                         \
    if (!(c))                                                                  \
      __builtin_trap();                                                        \
  } while (0)
#define OPAQUE(x) __asm__ volatile("" : "+r"(x))

__attribute__((noreturn)) void _start(void) {
  long a = 2;
  OPAQUE(a); /* statement 1 */
  long b = a + 3;
  OPAQUE(b); /* statement 2 */
  long c = a * b;
  OPAQUE(c);       /* statement 3 */
  ASSERT(c == 10); /* the assertion */

  /* exit_group(0) by a raw system call (no libc) */
  register long a0 __asm__("a0") = 0;
  register long a7 __asm__("a7") = 94;
  __asm__ volatile("ecall" ::"r"(a0), "r"(a7));
  __builtin_unreachable();
}
