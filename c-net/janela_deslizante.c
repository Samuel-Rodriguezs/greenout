#include "janela_deslizante.h"

#include <stdlib.h>

struct JanelaRx {
    size_t tam;
    uint32_t base; /* proximo seq a entregar */
    size_t cabeca; /* slot de `base` */
    int *carga;    /* indexado a partir de `cabeca` */
    unsigned char *cheio;
    size_t pendentes;
};

JanelaRx *janela_criar(size_t tam, uint32_t base) {
    if (tam == 0) return NULL;
    JanelaRx *j = calloc(1, sizeof *j);
    if (!j) return NULL;
    j->carga = calloc(tam, sizeof *j->carga);
    j->cheio = calloc(tam, 1);
    if (!j->carga || !j->cheio) {
        janela_destruir(j);
        return NULL;
    }
    j->tam = tam;
    j->base = base;
    return j;
}

void janela_destruir(JanelaRx *j) {
    if (!j) return;
    free(j->carga);
    free(j->cheio);
    free(j);
}

int janela_receber(JanelaRx *j, uint32_t seq, int carga) {
    uint32_t dist = seq - j->base; /* aritmetica modular */
    if (dist >= j->tam) {
        /* ate uma janela atras = retransmissao de algo ja entregue */
        if ((uint32_t)(j->base - seq) <= j->tam) return JAN_DUPLICADO;
        return JAN_FORA_DA_JANELA;
    }
    size_t slot = (j->cabeca + dist) % j->tam;
    if (j->cheio[slot]) return JAN_DUPLICADO;
    j->cheio[slot] = 1;
    j->carga[slot] = carga;
    j->pendentes++;
    return JAN_ACEITO;
}

int janela_entregar(JanelaRx *j, int *carga) {
    size_t slot = j->cabeca;
    if (!j->cheio[slot]) return -1;
    *carga = j->carga[slot];
    j->cheio[slot] = 0;
    j->pendentes--;
    j->base++;
    j->cabeca = (j->cabeca + 1) % j->tam;
    return 0;
}

uint32_t janela_proximo(const JanelaRx *j) { return j->base; }

size_t janela_pendentes(const JanelaRx *j) { return j->pendentes; }
