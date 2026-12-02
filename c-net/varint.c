#include "varint.h"

int varint_tamanho(uint64_t v) {
    int n = 1;
    while (v >= 0x80) {
        v >>= 7;
        n++;
    }
    return n;
}

int varint_escrever(uint8_t *buf, size_t cap, uint64_t v) {
    int n = varint_tamanho(v);
    if (cap < (size_t)n) return -1;
    for (int i = 0; i < n; i++) {
        uint8_t b = v & 0x7F;
        v >>= 7;
        buf[i] = (uint8_t)(b | (i + 1 < n ? 0x80 : 0));
    }
    return n;
}

int varint_ler(const uint8_t *buf, size_t n, uint64_t *v) {
    uint64_t r = 0;
    for (size_t i = 0; i < n && i < VARINT_MAX_BYTES; i++) {
        uint64_t b = buf[i] & 0x7F;
        if (i == 9 && b > 1) return -1; /* estouraria 64 bits */
        r |= b << (7 * i);
        if (!(buf[i] & 0x80)) {
            *v = r;
            return (int)i + 1;
        }
    }
    return -1;
}

uint64_t zigzag_codificar(int64_t v) { return ((uint64_t)v << 1) ^ (uint64_t)(v >> 63); }

int64_t zigzag_decodificar(uint64_t v) { return (int64_t)(v >> 1) ^ -(int64_t)(v & 1); }
