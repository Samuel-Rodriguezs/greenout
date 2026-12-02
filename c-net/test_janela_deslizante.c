#include <assert.h>
#include <stdio.h>

#include "janela_deslizante.h"

int main(void) {
    JanelaRx *j = janela_criar(4, 100);
    assert(j && janela_proximo(j) == 100 && janela_pendentes(j) == 0);
    int c;
    assert(janela_entregar(j, &c) == -1);

    /* fora de ordem: 102 e 101 chegam antes de 100 */
    assert(janela_receber(j, 102, 2) == JAN_ACEITO);
    assert(janela_receber(j, 101, 1) == JAN_ACEITO);
    assert(janela_pendentes(j) == 2);
    assert(janela_entregar(j, &c) == -1); /* buraco em 100 */
    assert(janela_receber(j, 101, 9) == JAN_DUPLICADO);

    assert(janela_receber(j, 100, 0) == JAN_ACEITO);
    for (int esperado = 0; esperado < 3; esperado++) {
        assert(janela_entregar(j, &c) == 0 && c == esperado);
    }
    assert(janela_entregar(j, &c) == -1);
    assert(janela_proximo(j) == 103 && janela_pendentes(j) == 0);

    /* limites da janela [103, 107) */
    assert(janela_receber(j, 106, 6) == JAN_ACEITO);
    assert(janela_receber(j, 107, 7) == JAN_FORA_DA_JANELA);
    assert(janela_receber(j, 500, 0) == JAN_FORA_DA_JANELA);
    /* retransmissao de algo ja entregue */
    assert(janela_receber(j, 100, 0) == JAN_DUPLICADO);
    assert(janela_receber(j, 102, 0) == JAN_DUPLICADO);
    assert(janela_receber(j, 99, 0) == JAN_DUPLICADO);
    assert(janela_receber(j, 98, 0) == JAN_FORA_DA_JANELA);
    janela_destruir(j);

    /* wrap-around de 32 bits */
    j = janela_criar(8, 0xFFFFFFFEu);
    assert(janela_receber(j, 1, 3) == JAN_ACEITO);
    assert(janela_receber(j, 0, 2) == JAN_ACEITO);
    assert(janela_receber(j, 0xFFFFFFFFu, 1) == JAN_ACEITO);
    assert(janela_receber(j, 0xFFFFFFFEu, 0) == JAN_ACEITO);
    for (int esperado = 0; esperado < 4; esperado++)
        assert(janela_entregar(j, &c) == 0 && c == esperado);
    assert(janela_proximo(j) == 2);
    janela_destruir(j);

    /* tamanho que nao divide 2^32: wrap continua correto */
    j = janela_criar(5, 0xFFFFFFFDu);
    for (int k = 0; k < 12; k++) {
        uint32_t s = 0xFFFFFFFDu + (uint32_t)k;
        assert(janela_receber(j, s, k) == JAN_ACEITO);
        assert(janela_entregar(j, &c) == 0 && c == k);
    }
    janela_destruir(j);

    /* fluxo longo reaproveitando slots */
    j = janela_criar(3, 0);
    for (uint32_t s = 0; s < 50; s++) {
        assert(janela_receber(j, s, (int)s * 2) == JAN_ACEITO);
        assert(janela_entregar(j, &c) == 0 && c == (int)s * 2);
    }
    janela_destruir(j);

    assert(janela_criar(0, 0) == NULL);
    puts("ok janela_deslizante");
    return 0;
}
