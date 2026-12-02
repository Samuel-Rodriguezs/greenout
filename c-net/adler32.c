#include "adler32.h"

#define MOD 65521u

uint32_t adler32_atualizar(uint32_t adler, const uint8_t *dados, size_t n) {
    uint32_t a = adler & 0xFFFFu;
    uint32_t b = adler >> 16;
    for (size_t i = 0; i < n; i++) {
        a = (a + dados[i]) % MOD;
        b = (b + a) % MOD;
    }
    return (b << 16) | a;
}

uint32_t adler32_calcular(const uint8_t *dados, size_t n) {
    return adler32_atualizar(1, dados, n);
}
