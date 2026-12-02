#ifndef CHECKSUM_INET_H
#define CHECKSUM_INET_H

#include <stddef.h>
#include <stdint.h>

/* Checksum da Internet (RFC 1071): complemento de um da soma em
 * complemento de um de palavras de 16 bits big-endian. */

/* Soma parcial (sem complemento final), para encadear blocos. O tamanho
 * impar e completado com um byte zero. `inicial` e a soma anterior. */
uint32_t checksum_soma(const uint8_t *dados, size_t n, uint32_t inicial);
/* Dobra os carries e complementa. */
uint16_t checksum_finalizar(uint32_t soma);
uint16_t checksum_inet(const uint8_t *dados, size_t n);
/* 1 se o bloco (com o checksum embutido) e valido. */
int checksum_valido(const uint8_t *dados, size_t n);

#endif
