#include "crc32.h"

static uint32_t tabela[256];
static int pronta = 0;

static void montar_tabela(void) {
    for (uint32_t i = 0; i < 256; i++) {
        uint32_t c = i;
        for (int k = 0; k < 8; k++) c = (c & 1) ? (0xEDB88320u ^ (c >> 1)) : (c >> 1);
        tabela[i] = c;
    }
    pronta = 1;
}

uint32_t crc32_inicio(void) { return 0xFFFFFFFFu; }

uint32_t crc32_atualizar(uint32_t estado, const uint8_t *dados, size_t n) {
    if (!pronta) montar_tabela();
    for (size_t i = 0; i < n; i++)
        estado = tabela[(estado ^ dados[i]) & 0xFF] ^ (estado >> 8);
    return estado;
}

uint32_t crc32_fim(uint32_t estado) { return ~estado; }

uint32_t crc32_calcular(const uint8_t *dados, size_t n) {
    return crc32_fim(crc32_atualizar(crc32_inicio(), dados, n));
}
