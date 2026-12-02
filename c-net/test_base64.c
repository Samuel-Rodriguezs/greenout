#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "base64.h"

static void ida_e_volta(const char *txt, const char *esperado) {
    char enc[64];
    long n = base64_codificar((const uint8_t *)txt, strlen(txt), enc, sizeof enc);
    assert(n == (long)strlen(esperado));
    assert(strcmp(enc, esperado) == 0);
    uint8_t dec[64];
    long m = base64_decodificar(enc, (size_t)n, dec, sizeof dec);
    assert(m == (long)strlen(txt) && memcmp(dec, txt, (size_t)m) == 0);
}

int main(void) {
    /* vetores da RFC 4648 */
    ida_e_volta("", "");
    ida_e_volta("f", "Zg==");
    ida_e_volta("fo", "Zm8=");
    ida_e_volta("foo", "Zm9v");
    ida_e_volta("foob", "Zm9vYg==");
    ida_e_volta("fooba", "Zm9vYmE=");
    ida_e_volta("foobar", "Zm9vYmFy");

    /* bytes binarios usam + e / */
    const uint8_t bin[] = {0xFB, 0xFF, 0xBF};
    char enc[16];
    assert(base64_codificar(bin, 3, enc, sizeof enc) == 4);
    assert(strcmp(enc, "+/+/") == 0);

    assert(base64_tam_codificado(0) == 0 && base64_tam_codificado(4) == 8);
    char pequeno[4];
    assert(base64_codificar(bin, 3, pequeno, sizeof pequeno) == -1);

    uint8_t dec[8];
    assert(base64_decodificar("Zm9", 3, dec, sizeof dec) == -1);      /* tamanho */
    assert(base64_decodificar("Zm9!", 4, dec, sizeof dec) == -1);     /* simbolo */
    assert(base64_decodificar("Z===", 4, dec, sizeof dec) == -1);     /* pad demais */
    assert(base64_decodificar("Zg==Zg==", 8, dec, sizeof dec) == -1); /* pad no meio */
    assert(base64_decodificar("Zm=v", 4, dec, sizeof dec) == -1);
    assert(base64_decodificar("Zm9vYmFy", 8, dec, 4) == -1);          /* saida curta */

    puts("ok base64");
    return 0;
}
