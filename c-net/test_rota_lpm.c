#include <assert.h>
#include <stdio.h>

#include "rota_lpm.h"

#define IP(a, b, c, d) (((uint32_t)(a) << 24) | ((b) << 16) | ((c) << 8) | (d))

int main(void) {
    TabelaRotas *t = rotas_criar();
    assert(t && rotas_quantidade(t) == 0);
    int v, p;
    assert(rotas_buscar(t, IP(1, 2, 3, 4), &v, &p) == -1);

    assert(rotas_inserir(t, IP(0, 0, 0, 0), 0, 1) == 0); /* default */
    assert(rotas_inserir(t, IP(10, 0, 0, 0), 8, 2) == 0);
    assert(rotas_inserir(t, IP(10, 1, 0, 0), 16, 3) == 0);
    assert(rotas_inserir(t, IP(10, 1, 2, 0), 24, 4) == 0);
    assert(rotas_inserir(t, IP(10, 1, 2, 3), 32, 5) == 0);
    assert(rotas_quantidade(t) == 5);

    assert(rotas_buscar(t, IP(8, 8, 8, 8), &v, &p) == 0 && v == 1 && p == 0);
    assert(rotas_buscar(t, IP(10, 9, 9, 9), &v, &p) == 0 && v == 2 && p == 8);
    assert(rotas_buscar(t, IP(10, 1, 9, 9), &v, &p) == 0 && v == 3 && p == 16);
    assert(rotas_buscar(t, IP(10, 1, 2, 99), &v, &p) == 0 && v == 4 && p == 24);
    assert(rotas_buscar(t, IP(10, 1, 2, 3), &v, &p) == 0 && v == 5 && p == 32);
    assert(rotas_buscar(t, IP(10, 1, 2, 3), NULL, NULL) == 0);

    /* substituir nao aumenta a contagem */
    assert(rotas_inserir(t, IP(10, 1, 0, 0), 16, 33) == 0);
    assert(rotas_quantidade(t) == 5);
    rotas_buscar(t, IP(10, 1, 9, 9), &v, NULL);
    assert(v == 33);

    /* remover uma rota intermediaria faz cair para a mais curta */
    assert(rotas_remover(t, IP(10, 1, 2, 0), 24) == 0);
    assert(rotas_remover(t, IP(10, 1, 2, 0), 24) == -1);
    assert(rotas_remover(t, IP(172, 16, 0, 0), 12) == -1);
    assert(rotas_buscar(t, IP(10, 1, 2, 99), &v, &p) == 0 && v == 33 && p == 16);
    assert(rotas_buscar(t, IP(10, 1, 2, 3), &v, &p) == 0 && v == 5);
    assert(rotas_quantidade(t) == 4);

    /* sem rota default */
    assert(rotas_remover(t, 0, 0) == 0);
    assert(rotas_buscar(t, IP(8, 8, 8, 8), &v, &p) == -1);

    assert(rotas_inserir(t, 0, 33, 0) == -1);
    assert(rotas_inserir(t, 0, -1, 0) == -1);

    rotas_destruir(t);
    puts("ok rota_lpm");
    return 0;
}
