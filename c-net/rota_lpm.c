#include "rota_lpm.h"

#include <stdlib.h>

typedef struct No {
    struct No *filho[2];
    int tem_rota;
    int valor;
} No;

struct TabelaRotas {
    No *raiz;
    size_t qtd;
};

static No *novo_no(void) { return calloc(1, sizeof(No)); }

static void liberar(No *n) {
    if (!n) return;
    liberar(n->filho[0]);
    liberar(n->filho[1]);
    free(n);
}

TabelaRotas *rotas_criar(void) {
    TabelaRotas *t = calloc(1, sizeof *t);
    if (!t) return NULL;
    t->raiz = novo_no();
    if (!t->raiz) {
        free(t);
        return NULL;
    }
    return t;
}

void rotas_destruir(TabelaRotas *t) {
    if (!t) return;
    liberar(t->raiz);
    free(t);
}

static int bit(uint32_t ip, int i) { return (int)((ip >> (31 - i)) & 1); }

int rotas_inserir(TabelaRotas *t, uint32_t rede, int prefixo, int valor) {
    if (prefixo < 0 || prefixo > 32) return -1;
    No *n = t->raiz;
    for (int i = 0; i < prefixo; i++) {
        int b = bit(rede, i);
        if (!n->filho[b]) {
            n->filho[b] = novo_no();
            if (!n->filho[b]) return -1;
        }
        n = n->filho[b];
    }
    if (!n->tem_rota) t->qtd++;
    n->tem_rota = 1;
    n->valor = valor;
    return 0;
}

int rotas_remover(TabelaRotas *t, uint32_t rede, int prefixo) {
    if (prefixo < 0 || prefixo > 32) return -1;
    No *n = t->raiz;
    for (int i = 0; i < prefixo && n; i++) n = n->filho[bit(rede, i)];
    if (!n || !n->tem_rota) return -1;
    n->tem_rota = 0;
    t->qtd--;
    return 0;
}

int rotas_buscar(const TabelaRotas *t, uint32_t ip, int *valor, int *prefixo) {
    const No *n = t->raiz;
    int achou = 0, v = 0, p = 0;
    for (int i = 0; n; i++) {
        if (n->tem_rota) {
            achou = 1;
            v = n->valor;
            p = i;
        }
        if (i == 32) break;
        n = n->filho[bit(ip, i)];
    }
    if (!achou) return -1;
    if (valor) *valor = v;
    if (prefixo) *prefixo = p;
    return 0;
}

size_t rotas_quantidade(const TabelaRotas *t) { return t->qtd; }
