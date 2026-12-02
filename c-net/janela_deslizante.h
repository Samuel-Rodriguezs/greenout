#ifndef JANELA_DESLIZANTE_H
#define JANELA_DESLIZANTE_H

#include <stddef.h>
#include <stdint.h>

/* Receptor com janela deslizante (selective repeat) sobre numeros de
 * sequencia de 32 bits com wrap-around. Guarda segmentos fora de ordem e
 * entrega apenas dados contiguos. */

typedef struct JanelaRx JanelaRx;

/* `tam` = largura da janela (em pacotes); `base` = primeiro seq esperado. */
JanelaRx *janela_criar(size_t tam, uint32_t base);
void janela_destruir(JanelaRx *j);

/* Resultado de janela_receber. */
enum { JAN_ACEITO = 0, JAN_DUPLICADO = 1, JAN_FORA_DA_JANELA = -1 };

/* Recebe o pacote `seq` com um valor inteiro (carga). */
int janela_receber(JanelaRx *j, uint32_t seq, int carga);
/* Retira o proximo pacote em ordem; 0 = entregue em *carga, -1 = nada. */
int janela_entregar(JanelaRx *j, int *carga);
/* Proximo seq esperado (o ACK cumulativo). */
uint32_t janela_proximo(const JanelaRx *j);
/* Quantos pacotes estao guardados fora de ordem esperando buraco. */
size_t janela_pendentes(const JanelaRx *j);

#endif
