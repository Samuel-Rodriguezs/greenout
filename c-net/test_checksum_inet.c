#include <assert.h>
#include <stdio.h>

#include "checksum_inet.h"

int main(void) {
    /* exemplo da RFC 1071 */
    const uint8_t rfc[] = {0x00, 0x01, 0xf2, 0x03, 0xf4, 0xf5, 0xf6, 0xf7};
    assert(checksum_soma(rfc, sizeof rfc, 0) == 0x2ddf0);
    assert(checksum_inet(rfc, sizeof rfc) == 0x220d);

    /* cabecalho IPv4 classico: checksum 0xb861 */
    uint8_t cab[20] = {0x45, 0x00, 0x00, 0x73, 0x00, 0x00, 0x40, 0x00, 0x40, 0x11,
                       0x00, 0x00, 0xc0, 0xa8, 0x00, 0x01, 0xc0, 0xa8, 0x00, 0xc7};
    uint16_t c = checksum_inet(cab, sizeof cab);
    assert(c == 0xb861);
    cab[10] = (uint8_t)(c >> 8);
    cab[11] = (uint8_t)c;
    assert(checksum_valido(cab, sizeof cab));
    cab[19] ^= 1;
    assert(!checksum_valido(cab, sizeof cab));

    /* tamanho impar: byte final vale como byte alto */
    const uint8_t impar[] = {0x12, 0x34, 0x56};
    assert(checksum_inet(impar, 3) == (uint16_t)~(0x1234 + 0x5600));

    /* vazio e tudo zero */
    assert(checksum_inet(NULL, 0) == 0xFFFF);

    /* encadeamento em blocos de tamanho par equivale ao total */
    uint32_t s = checksum_soma(rfc, 4, 0);
    s = checksum_soma(rfc + 4, 4, s);
    assert(checksum_finalizar(s) == checksum_inet(rfc, sizeof rfc));

    puts("ok checksum_inet");
    return 0;
}
