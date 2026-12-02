#include <assert.h>
#include <stdio.h>

#include "token_bucket.h"

int main(void) {
    TokenBucket tb;
    tb_iniciar(&tb, 5, 10, 0); /* rajada 5, 10 tokens/s */
    assert(tb_disponiveis(&tb, 0) == 5);

    /* consome a rajada inteira */
    for (int i = 0; i < 5; i++) assert(tb_consumir(&tb, 1, 0) == 1);
    assert(tb_consumir(&tb, 1, 0) == 0);
    assert(tb_espera_us(&tb, 1, 0) == 100000);

    /* 100 ms depois ha exatamente 1 token */
    assert(tb_consumir(&tb, 1, 99999) == 0);
    assert(tb_consumir(&tb, 1, 100000) == 1);
    assert(tb_consumir(&tb, 1, 100000) == 0);

    /* 250 ms: 2 tokens (e meio) */
    assert(tb_disponiveis(&tb, 350000) == 2);
    assert(tb_espera_us(&tb, 3, 350000) == 50000);
    assert(tb_consumir(&tb, 3, 350000) == 0);
    assert(tb_consumir(&tb, 3, 400000) == 1);

    /* satura na capacidade depois de muito tempo (sem overflow) */
    assert(tb_disponiveis(&tb, 3600ull * 1000000ull * 24 * 365) == 5);
    assert(tb_consumir(&tb, 5, 3600ull * 1000000ull * 24 * 365) == 1);

    /* pedido maior que a capacidade nunca passa */
    assert(tb_consumir(&tb, 6, 4000000000000000ull) == 0);
    assert(tb_espera_us(&tb, 6, 4000000000000000ull) == UINT64_MAX);

    /* relogio que anda para tras nao quebra */
    tb_iniciar(&tb, 2, 1, 1000000);
    assert(tb_consumir(&tb, 2, 500000) == 1);
    assert(tb_consumir(&tb, 1, 500000) == 0);

    /* taxa zero: nunca reabastece */
    tb_iniciar(&tb, 1, 0, 0);
    assert(tb_consumir(&tb, 1, 0) == 1);
    assert(tb_consumir(&tb, 1, 1000000000) == 0);
    assert(tb_espera_us(&tb, 1, 1000000000) == UINT64_MAX);

    puts("ok token_bucket");
    return 0;
}
