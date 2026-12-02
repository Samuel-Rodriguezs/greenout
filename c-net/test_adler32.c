#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "adler32.h"

int main(void) {
    assert(adler32_calcular(NULL, 0) == 1);
    assert(adler32_calcular((const uint8_t *)"Wikipedia", 9) == 0x11E60398u);
    assert(adler32_calcular((const uint8_t *)"a", 1) == 0x00620062u);
    assert(adler32_calcular((const uint8_t *)"abc", 3) == 0x024D0127u);

    /* incremental */
    const char *t = "Wikipedia";
    uint32_t v = adler32_atualizar(1, (const uint8_t *)t, 4);
    v = adler32_atualizar(v, (const uint8_t *)t + 4, 5);
    assert(v == 0x11E60398u);

    /* bloco grande de 0xFF: exercita o modulo */
    uint8_t grande[10000];
    memset(grande, 0xFF, sizeof grande);
    uint32_t g = adler32_calcular(grande, sizeof grande);
    uint32_t a = 1, b = 0;
    for (int i = 0; i < 10000; i++) {
        a = (a + 255) % 65521;
        b = (b + a) % 65521;
    }
    assert(g == ((b << 16) | a));

    puts("ok adler32");
    return 0;
}
