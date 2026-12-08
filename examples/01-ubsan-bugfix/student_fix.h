/* 在标记区域内修复三个函数，使它们对所有 int 参数都满足 harness.c
 * 开头的规约，且没有未定义行为。 */

/* ========================================================================= */
/* === BEGIN TASK 1 FIXES ===                                                */
/* ========================================================================= */

static inline int safe_div(int x, int y) {
  if (y == 0)
    return 0;
  if (x == (-2147483647 - 1) && y == -1)
    return x;  /* 商不可表示；规约要求返回 INT_MIN。 */
  return x / y;
}

static inline int safe_mod(int x, int y) {
  if (y == 0)
    return x;
  if (y == -1)
    return 0;  /* 余数一定为 0，但 INT_MIN % -1 不能直接求值。 */
  return x % y;
}

static inline int safe_abs(int x) {
  if (x == (-2147483647 - 1))
    return 2147483647;  /* 先处理不能取负的数，再对其余负数取负。 */
  if (x < 0)
    return -x;
  return x;
}

/* === END TASK 1 FIXES ===                                                  */
/* ========================================================================= */
