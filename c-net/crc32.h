#ifndef CRC32_H
#define CRC32_H

#include <stddef.h>
#include <stdint.h>

/* CRC-32 IEEE 802.3 (polinomio refletido 0xEDB88320), o mesmo de
 * Ethernet, zlib e PNG. */

uint32_t crc32_calcular(const uint8_t *dados, size_t n);
/* Versao incremental: comece com crc32_inicio() e termine com crc32_fim(). */
uint32_t crc32_inicio(void);
uint32_t crc32_atualizar(uint32_t estado, const uint8_t *dados, size_t n);
uint32_t crc32_fim(uint32_t estado);

#endif
