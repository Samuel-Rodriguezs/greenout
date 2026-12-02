#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "crc32.h"

int main(void) {
    const char *s = "123456789";
    assert(crc32_calcular((const uint8_t *)s, 9) == 0xCBF43926u);
    assert(crc32_calcular(NULL, 0) == 0);
    const char *fox = "The quick brown fox jumps over the lazy dog";
    assert(crc32_calcular((const uint8_t *)fox, strlen(fox)) == 0x414FA339u);
    assert(crc32_calcular((const uint8_t *)"a", 1) == 0xE8B7BE43u);

    /* incremental == de uma vez */
    uint32_t st = crc32_inicio();
    st = crc32_atualizar(st, (const uint8_t *)fox, 10);
    st = crc32_atualizar(st, (const uint8_t *)fox + 10, strlen(fox) - 10);
    assert(crc32_fim(st) == 0x414FA339u);

    /* propriedade: anexar o CRC (little-endian) ao quadro da residuo fixo */
    uint8_t quadro[13];
    memcpy(quadro, s, 9);
    uint32_t c = crc32_calcular(quadro, 9);
    for (int i = 0; i < 4; i++) quadro[9 + i] = (uint8_t)(c >> (8 * i));
    assert(crc32_calcular(quadro, 13) == 0x2144DF1Cu);

    puts("ok crc32");
    return 0;
}
