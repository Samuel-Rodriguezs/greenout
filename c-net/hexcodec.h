#ifndef HEXCODEC_H
#define HEXCODEC_H

#include <stddef.h>
#include <stdint.h>

/* Codificacao hexadecimal e dump estilo `hexdump -C`. */

/* Escreve 2*n digitos minusculos + '\0'. -1 se cap < 2*n+1. */
long hex_codificar(const uint8_t *dados, size_t n, char *saida, size_t cap);
/* Aceita maiusculas/minusculas; tamanho precisa ser par. -1 se invalido. */
long hex_decodificar(const char *texto, size_t tam, uint8_t *saida, size_t cap);
/* Uma linha de dump com ate 16 bytes: "offset  hex hex ...  |ascii|\n".
 * Retorna o tamanho escrito (sem '\0') ou -1 se nao couber. */
long hex_linha_dump(size_t offset, const uint8_t *dados, size_t n, char *saida,
                    size_t cap);

#endif
