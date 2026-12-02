#include "token_bucket.h"

#define MICRO 1000000ull

void tb_iniciar(TokenBucket *tb, uint64_t capacidade, uint64_t taxa, uint64_t agora) {
    tb->capacidade = capacidade;
    tb->taxa = taxa;
    tb->micro = capacidade * MICRO;
    tb->ultimo_us = agora;
}

static void reabastecer(TokenBucket *tb, uint64_t agora) {
    if (agora <= tb->ultimo_us) return;
    uint64_t dt = agora - tb->ultimo_us;
    uint64_t maximo = tb->capacidade * MICRO;
    /* cada us rende `taxa` micro-tokens; evita overflow limitando dt */
    if (tb->taxa != 0 && dt > maximo / tb->taxa + 1) {
        tb->micro = maximo;
    } else {
        tb->micro += dt * tb->taxa;
        if (tb->micro > maximo) tb->micro = maximo;
    }
    tb->ultimo_us = agora;
}

int tb_consumir(TokenBucket *tb, uint64_t n, uint64_t agora) {
    reabastecer(tb, agora);
    if (n > tb->capacidade || tb->micro < n * MICRO) return 0;
    tb->micro -= n * MICRO;
    return 1;
}

uint64_t tb_disponiveis(TokenBucket *tb, uint64_t agora) {
    reabastecer(tb, agora);
    return tb->micro / MICRO;
}

uint64_t tb_espera_us(TokenBucket *tb, uint64_t n, uint64_t agora) {
    reabastecer(tb, agora);
    if (n > tb->capacidade) return UINT64_MAX;
    uint64_t precisa = n * MICRO;
    if (tb->micro >= precisa) return 0;
    if (tb->taxa == 0) return UINT64_MAX;
    uint64_t falta = precisa - tb->micro;
    return (falta + tb->taxa - 1) / tb->taxa;
}
