#ifndef CABECALHO_UDP_H
#define CABECALHO_UDP_H

#include <stddef.h>
#include <stdint.h>

/* Datagrama UDP (RFC 768) sobre IPv4, com pseudo-cabecalho no checksum. */

#define UDP_TAM_CAB 8

typedef struct {
    uint16_t porta_origem;
    uint16_t porta_destino;
    uint16_t tamanho; /* cabecalho + dados */
    uint16_t checksum;
} CabUdp;

/* Monta cabecalho + payload em buf e calcula o checksum. Retorna o tamanho
 * total ou -1 se nao couber / payload grande demais. */
long udp_montar(uint32_t ip_origem, uint32_t ip_destino, uint16_t porta_origem,
                uint16_t porta_destino, const uint8_t *payload, size_t n, uint8_t *buf,
                size_t cap);
/* Valida e le o cabecalho. 0 = ok; -1 = truncado/tamanho incoerente;
 * -2 = checksum errado. Checksum 0 significa "nao calculado" e e aceito. */
int udp_ler(uint32_t ip_origem, uint32_t ip_destino, const uint8_t *buf, size_t n,
            CabUdp *cab);

#endif
