#ifndef DNS_NOME_H
#define DNS_NOME_H

#include <stddef.h>
#include <stdint.h>

/* Nomes de dominio no formato de mensagens DNS (RFC 1035): sequencia de
 * rotulos com prefixo de tamanho, terminada em 0, com ponteiros de
 * compressao (0xC0 | offset de 14 bits). */

#define DNS_NOME_MAX 255

/* Codifica "www.exemplo.com" (ponto final opcional) em buf, sem compressao.
 * Retorna bytes escritos ou -1 (rotulo > 63, vazio, nome > 255, sem espaco). */
int dns_nome_codificar(const char *nome, uint8_t *buf, size_t cap);
/* Decodifica o nome em `offset` dentro da mensagem msg[0..n), seguindo
 * ponteiros (com protecao contra lacos). Escreve o nome com pontos em
 * saida. Retorna o numero de bytes ocupados no ponto de partida (o que
 * avanca a leitura da mensagem) ou -1 se invalido. */
int dns_nome_decodificar(const uint8_t *msg, size_t n, size_t offset, char *saida,
                         size_t cap);

#endif
