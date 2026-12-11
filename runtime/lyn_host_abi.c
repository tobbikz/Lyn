/* F-ASM-05/15 — Host ABI: print in C; checked i64 arith via hand-asm ovf helpers.
 * Soft-fail / print capture stay in Rust via lyn_host_* callbacks.
 */
#include <stdint.h>

extern int lyn_host_should_stop(void);
extern void lyn_host_set_err(const char *msg);
extern void lyn_host_emit_line(const char *prefix, const uint8_t *ptr);

/* F-ASM-15 — hand asm (lyn_asm_ovf_*.S) */
extern int lyn_asm_add_ovf(int64_t a, int64_t b, int64_t *out);
extern int lyn_asm_sub_ovf(int64_t a, int64_t b, int64_t *out);
extern int lyn_asm_mul_ovf(int64_t a, int64_t b, int64_t *out);

void lyn_print(const uint8_t *ptr) {
    if (lyn_host_should_stop()) {
        return;
    }
    lyn_host_emit_line("", ptr);
}

int64_t lyn_int_add(int64_t a, int64_t b) {
    if (lyn_host_should_stop()) {
        return 0;
    }
    int64_t r;
    if (lyn_asm_add_ovf(a, b, &r)) {
        lyn_host_set_err("E513: integer overflow in `add`");
        return 0;
    }
    return r;
}

int64_t lyn_int_sub(int64_t a, int64_t b) {
    if (lyn_host_should_stop()) {
        return 0;
    }
    int64_t r;
    if (lyn_asm_sub_ovf(a, b, &r)) {
        lyn_host_set_err("E513: integer overflow in `sub`");
        return 0;
    }
    return r;
}

int64_t lyn_int_mul(int64_t a, int64_t b) {
    if (lyn_host_should_stop()) {
        return 0;
    }
    int64_t r;
    if (lyn_asm_mul_ovf(a, b, &r)) {
        lyn_host_set_err("E513: integer overflow in `mul`");
        return 0;
    }
    return r;
}
