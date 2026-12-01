/* 在标记区域内修复三个函数，使它们对所有 int 参数都满足 harness.c
 * 开头的规约，且没有未定义行为。 */

/* ========================================================================= */
/* === BEGIN TASK 1 FIXES ===                                                */
/* ========================================================================= */

static inline int safe_div(int x, int y) {
  /* TODO 1：按除法规约处理商超出 int 范围的情况。 */
  if (y == 0)
    return 0;
  return x / y;
}

static inline int safe_mod(int x, int y) {
  /* TODO 2：按取余规约处理不能直接计算 x % y 的情况。 */
  if (y == 0)
    return x;
  return x % y;
}

static inline int safe_abs(int x) {
  /* TODO 3：按绝对值规约处理结果无法用 int 表示的情况。 */
  if (x < 0)
    return -x;
  return x;
}

/* === END TASK 1 FIXES ===                                                  */
/* ========================================================================= */
