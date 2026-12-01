/* 02-symbolic-branch (Task 2)
 *
 * Reads two 32-bit signed integers (x, y) from stdin.
 * Precondition: y > 0 && x != 0  (inputs violating this exit with status 2).
 * Body:         z = (x < 0) ? y : x;
 * Postcondition: ASSERT(z > 0);
 */
#define ASSERT(c)                                                              \
  do {                                                                         \
    if (!(c))                                                                  \
      __builtin_trap();                                                        \
  } while (0)
#define OPAQUE(x) __asm__ volatile("" : "+r"(x))

static inline long sys_read(long fd, void *buf, long len) {
  register long a0 __asm__("a0") = fd;
  register long a1 __asm__("a1") = (long)buf;
  register long a2 __asm__("a2") = len;
  register long a7 __asm__("a7") = 63; /* __NR_read */
  __asm__ volatile("ecall" : "+r"(a0) : "r"(a1), "r"(a2), "r"(a7) : "memory");
  return a0;
}

__attribute__((noreturn)) static inline void sys_exit(long code) {
  register long a0 __asm__("a0") = code;
  register long a7 __asm__("a7") = 94; /* __NR_exit_group */
  __asm__ volatile("ecall" ::"r"(a0), "r"(a7));
  __builtin_unreachable();
}

__attribute__((noreturn)) void _start(void) {
  int buf[2];
  if (sys_read(0, buf, (long)sizeof(buf)) != (long)sizeof(buf))
    sys_exit(2);

  int x = buf[0];
  int y = buf[1];

  /* Precondition: requires y > 0 && x != 0 */
  if (y <= 0 || x == 0)
    sys_exit(2);

  /* Hide precondition facts from -Os so branch & ASSERT stay in the binary */
  OPAQUE(x);
  OPAQUE(y);

  int z;
  if (x < 0) {
    z = y;
  } else {
    z = x;
  }
  OPAQUE(z);

  /* Postcondition: ensures z > 0 */
  ASSERT(z > 0);
  sys_exit(0);
}
