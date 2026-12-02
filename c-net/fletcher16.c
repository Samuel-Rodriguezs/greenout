#include "fletcher16.h"

uint16_t fletcher16_calcular(const uint8_t *dados, size_t n) {
    uint16_t s1 = 0, s2 = 0;
    for (size_t i = 0; i < n; i++) {
        s1 = (uint16_t)((s1 + dados[i]) % 255);
        s2 = (uint16_t)((s2 + s1) % 255);
    }
    return (uint16_t)((s2 << 8) | s1);
}

void fletcher16_bytes_verificacao(const uint8_t *dados, size_t n, uint8_t out[2]) {
    uint16_t f = fletcher16_calcular(dados, n);
    uint16_t s1 = f & 0xFF, s2 = f >> 8;
    out[0] = (uint8_t)(255 - ((s1 + s2) % 255));
    out[1] = (uint8_t)(255 - ((s1 + out[0]) % 255));
}
