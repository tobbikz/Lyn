/* F-ASM-15 — pure asm-kernel demo: wrapping mul/add/sub without Rust.
 * Prints three lines matching corpus/wrapping_ok.lyn gold for the three ops
 * with the same literals (via lyn_kernel_i64_*).
 */
#include <inttypes.h>
#include <stdio.h>
#include <stdint.h>

#include "lyn_kernels.h"

int main(void) {
  int64_t a = lyn_kernel_i64_mul(4611686018427387904LL, 4LL);
  int64_t b = lyn_kernel_i64_add(9223372036854775807LL, 1LL);
  int64_t c = lyn_kernel_i64_sub(0LL, b);
  printf("%" PRId64 "\n", a);
  printf("%" PRId64 "\n", b);
  printf("%" PRId64 "\n", c);
  return 0;
}
