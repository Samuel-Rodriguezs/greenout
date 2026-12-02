#include <assert.h>
#include <stdio.h>

#include "varint.h"

int main(void) {
    uint8_t b[VARINT_MAX_BYTES];
    uint64_t v;

    assert(varint_escrever(b, sizeof b, 0) == 1 && b[0] == 0);
    assert(varint_escrever(b, sizeof b, 127) == 1 && b[0] == 0x7F);
    assert(varint_escrever(b, sizeof b, 128) == 2 && b[0] == 0x80 && b[1] == 0x01);
    assert(varint_escrever(b, sizeof b, 300) == 2 && b[0] == 0xAC && b[1] == 0x02);
    assert(varint_ler(b, 2, &v) == 2 && v == 300);

    uint64_t casos[] = {0, 1, 127, 128, 16383, 16384, 1u << 31, 0xFFFFFFFFull,
                        0x123456789ABCDEFull, UINT64_MAX};
    for (unsigned i = 0; i < sizeof casos / sizeof *casos; i++) {
        int n = varint_escrever(b, sizeof b, casos[i]);
        assert(n == varint_tamanho(casos[i]));
        assert(varint_ler(b, (size_t)n, &v) == n && v == casos[i]);
    }
    assert(varint_escrever(b, sizeof b, UINT64_MAX) == 10);

    /* truncado, sem terminador e overflow */
    assert(varint_ler(b, 9, &v) == -1);
    assert(varint_ler(b, 0, &v) == -1);
    const uint8_t longo[11] = {0x80, 0x80, 0x80, 0x80, 0x80, 0x80,
                               0x80, 0x80, 0x80, 0x80, 0x01};
    assert(varint_ler(longo, sizeof longo, &v) == -1);
    const uint8_t estoura[10] = {0xFF, 0xFF, 0xFF, 0xFF, 0xFF,
                                 0xFF, 0xFF, 0xFF, 0xFF, 0x02};
    assert(varint_ler(estoura, sizeof estoura, &v) == -1);

    /* buffer pequeno */
    assert(varint_escrever(b, 1, 300) == -1);

    /* zigzag */
    assert(zigzag_codificar(0) == 0 && zigzag_codificar(-1) == 1);
    assert(zigzag_codificar(1) == 2 && zigzag_codificar(-2) == 3);
    int64_t ss[] = {0, 1, -1, 63, -64, INT64_MAX, INT64_MIN};
    for (unsigned i = 0; i < sizeof ss / sizeof *ss; i++)
        assert(zigzag_decodificar(zigzag_codificar(ss[i])) == ss[i]);

    puts("ok varint");
    return 0;
}
