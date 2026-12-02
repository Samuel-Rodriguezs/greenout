#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "fletcher16.h"

int main(void) {
    assert(fletcher16_calcular(NULL, 0) == 0);
    assert(fletcher16_calcular((const uint8_t *)"abcde", 5) == 0xC8F0);
    assert(fletcher16_calcular((const uint8_t *)"abcdef", 6) == 0x2057);
    assert(fletcher16_calcular((const uint8_t *)"abcdefgh", 8) == 0x0627);

    /* bytes de verificacao zeram o checksum */
    uint8_t msg[10];
    memcpy(msg, "abcdefgh", 8);
    fletcher16_bytes_verificacao(msg, 8, msg + 8);
    assert(fletcher16_calcular(msg, 10) == 0);

    /* corrupcao e detectada */
    msg[3] ^= 0x10;
    assert(fletcher16_calcular(msg, 10) != 0);

    uint8_t outra[7];
    memcpy(outra, "redes", 5);
    fletcher16_bytes_verificacao(outra, 5, outra + 5);
    assert(fletcher16_calcular(outra, 7) == 0);

    puts("ok fletcher16");
    return 0;
}
