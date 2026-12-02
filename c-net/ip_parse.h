#ifndef IP_PARSE_H
#define IP_PARSE_H

#include <stddef.h>
#include <stdint.h>

/* Parser de enderecos IPv4 em notacao decimal pontuada. */

/* 0 = ok; -1 = invalido (octeto > 255, zeros a esquerda, campos demais...). */
int ip_parse(const char *texto, uint32_t *saida);
/* Escreve "a.b.c.d" em buf; retorna o tamanho ou -1 se nao couber. */
int ip_formatar(uint32_t ip, char *buf, size_t tam);
/* Classe historica: 'A', 'B', 'C', 'D' ou 'E'. */
char ip_classe(uint32_t ip);
/* 1 se o endereco e privado (RFC 1918). */
int ip_privado(uint32_t ip);
/* 1 se o endereco e loopback (127/8). */
int ip_loopback(uint32_t ip);

#endif
