#ifndef TOKEN_BUCKET_H
#define TOKEN_BUCKET_H

#include <stdint.h>

/* Limitador de taxa "token bucket" com tempo em microssegundos fornecido
 * pelo chamador (sem relogio global, logo totalmente testavel). Aritmetica
 * inteira: os tokens sao guardados em micro-tokens. */

typedef struct {
    uint64_t capacidade;  /* maximo de tokens (rajada) */
    uint64_t taxa;        /* tokens por segundo */
    uint64_t micro;       /* tokens atuais * 1e6 */
    uint64_t ultimo_us;
} TokenBucket;

/* Comeca cheio. */
void tb_iniciar(TokenBucket *tb, uint64_t capacidade, uint64_t taxa_por_s, uint64_t agora_us);
/* Tenta consumir n tokens no instante `agora_us`. 1 = permitido, 0 = nao. */
int tb_consumir(TokenBucket *tb, uint64_t n, uint64_t agora_us);
/* Tokens inteiros disponiveis no instante dado. */
uint64_t tb_disponiveis(TokenBucket *tb, uint64_t agora_us);
/* Microssegundos ate haver n tokens (0 se ja ha; UINT64_MAX se n excede a
 * capacidade ou a taxa e zero). */
uint64_t tb_espera_us(TokenBucket *tb, uint64_t n, uint64_t agora_us);

#endif
