#ifndef FLETCHER16_H
#define FLETCHER16_H

#include <stddef.h>
#include <stdint.h>

/* Checksum de Fletcher de 16 bits (duas somas modulo 255). */

uint16_t fletcher16_calcular(const uint8_t *dados, size_t n);
/* Calcula os dois bytes de verificacao que, anexados aos dados, fazem o
 * Fletcher do conjunto ser zero. */
void fletcher16_bytes_verificacao(const uint8_t *dados, size_t n, uint8_t out[2]);

#endif
