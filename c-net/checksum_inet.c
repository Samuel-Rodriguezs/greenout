#include "checksum_inet.h"

uint32_t checksum_soma(const uint8_t *dados, size_t n, uint32_t inicial) {
    uint32_t soma = inicial;
    size_t i = 0;
    for (; i + 1 < n; i += 2) soma += (uint32_t)((dados[i] << 8) | dados[i + 1]);
    if (i < n) soma += (uint32_t)(dados[i] << 8);
    return soma;
}

uint16_t checksum_finalizar(uint32_t soma) {
    while (soma >> 16) soma = (soma & 0xFFFFu) + (soma >> 16);
    return (uint16_t)~soma;
}

uint16_t checksum_inet(const uint8_t *dados, size_t n) {
    return checksum_finalizar(checksum_soma(dados, n, 0));
}

int checksum_valido(const uint8_t *dados, size_t n) {
    return checksum_inet(dados, n) == 0;
}
