#ifndef VARINT_H
#define VARINT_H

#include <stddef.h>
#include <stdint.h>

/* Inteiros de tamanho variavel: LEB128 (sem sinal e com sinal/zigzag). */

#define VARINT_MAX_BYTES 10

/* Escreve v em buf; retorna bytes escritos ou -1 se nao couber. */
int varint_escrever(uint8_t *buf, size_t cap, uint64_t v);
/* Le um varint; retorna bytes consumidos, ou -1 se truncado/longo demais. */
int varint_ler(const uint8_t *buf, size_t n, uint64_t *v);
/* Quantos bytes ocupa v. */
int varint_tamanho(uint64_t v);

uint64_t zigzag_codificar(int64_t v);
int64_t zigzag_decodificar(uint64_t v);

#endif
