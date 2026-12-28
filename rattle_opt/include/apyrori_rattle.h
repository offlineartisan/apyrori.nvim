#ifndef APYRORI_RATTLE_H
#define APYRORI_RATTLE_H

#include <stddef.h>
#include <stdint.h>

#ifdef __cplusplus
extern "C" {
#endif

/*
 * Extract the 4th non-empty `sep`-delimited byte span [out_span[0], out_span[1]) from `s`.
 * Returns 1 if found, 0 if fewer than 4 non-empty runs exist.
 *
 * Preconditions:
 *   - s_ptr valid for s_len bytes
 *   - out_span_ptr valid for at least 2 size_t elements (out_span_len >= 2)
 */
uint32_t apyrori_rattle_field4_base(
    const uint8_t *s_ptr, size_t s_len, uint8_t sep, size_t *out_span_ptr, size_t out_span_len);
uint32_t apyrori_rattle_field4_opt(
    const uint8_t *s_ptr, size_t s_len, uint8_t sep, size_t *out_span_ptr, size_t out_span_len);

#ifdef __cplusplus
}
#endif

#endif /* APYRORI_RATTLE_H */
