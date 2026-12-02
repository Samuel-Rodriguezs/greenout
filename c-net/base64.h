#ifndef BASE64_H
#define BASE64_H

#include <stddef.h>
#include <stdint.h>

/* Base64 (RFC 4648) com preenchimento '='. */

/* Tamanho do texto codificado para n bytes (sem o terminador). */
size_t base64_tam_codificado(size_t n);
/* Escreve texto + '\0' em saida (cap deve ser >= tam_codificado + 1).
 * Retorna o tamanho do texto ou -1 se nao couber. */
long base64_codificar(const uint8_t *dados, size_t n, char *saida, size_t cap);
/* Decodifica texto de tamanho tam. Retorna bytes escritos ou -1 se o texto
 * for invalido (caractere estranho, preenchimento errado) ou nao couber. */
long base64_decodificar(const char *texto, size_t tam, uint8_t *saida, size_t cap);

#endif
