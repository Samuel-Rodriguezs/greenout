#ifndef ADLER32_H
#define ADLER32_H

#include <stddef.h>
#include <stdint.h>

/* Adler-32 (RFC 1950, usado pelo zlib). */

uint32_t adler32_calcular(const uint8_t *dados, size_t n);
/* Continua a partir de um valor anterior (comece com 1). */
uint32_t adler32_atualizar(uint32_t adler, const uint8_t *dados, size_t n);

#endif
