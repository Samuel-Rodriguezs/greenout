#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "hexcodec.h"

int main(void) {
    const uint8_t d[] = {0x00, 0x1f, 0xAB, 0xff};
    char h[16];
    assert(hex_codificar(d, 4, h, sizeof h) == 8);
    assert(strcmp(h, "001fabff") == 0);
    assert(hex_codificar(d, 4, h, 8) == -1);
    assert(hex_codificar(NULL, 0, h, sizeof h) == 0 && h[0] == '\0');

    uint8_t b[8];
    assert(hex_decodificar("001FaBfF", 8, b, sizeof b) == 4);
    assert(memcmp(b, d, 4) == 0);
    assert(hex_decodificar("abc", 3, b, sizeof b) == -1);
    assert(hex_decodificar("zz", 2, b, sizeof b) == -1);
    assert(hex_decodificar("0g", 2, b, sizeof b) == -1);
    assert(hex_decodificar("aabbcc", 6, b, 2) == -1);
    assert(hex_decodificar("", 0, b, sizeof b) == 0);

    /* dump completo */
    const uint8_t txt[16] = "Hello, hexdump!";
    char linha[128];
    long n = hex_linha_dump(0, txt, 16, linha, sizeof linha);
    assert(n > 0);
    assert(strcmp(linha,
                  "00000000  48 65 6c 6c 6f 2c 20 68  65 78 64 75 6d 70 21 00"
                  "  |Hello, hexdump!.|\n") == 0);

    /* linha parcial e nao imprimiveis */
    const uint8_t curto[3] = {'A', 0x01, 'z'};
    n = hex_linha_dump(0x20, curto, 3, linha, sizeof linha);
    assert(strncmp(linha, "00000020  41 01 7a ", 18) == 0);
    assert(strstr(linha, "|A.z|\n") != NULL);
    assert(hex_linha_dump(0, txt, 17, linha, sizeof linha) == -1);
    assert(hex_linha_dump(0, txt, 16, linha, 10) == -1);

    puts("ok hexcodec");
    return 0;
}
