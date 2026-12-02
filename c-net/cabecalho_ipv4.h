#ifndef CABECALHO_IPV4_H
#define CABECALHO_IPV4_H

#include <stddef.h>
#include <stdint.h>

/* Cabecalho IPv4 (RFC 791), sem opcoes ao serializar (IHL = 5). */

typedef struct {
    uint8_t versao;   /* 4 */
    uint8_t ihl;      /* em palavras de 32 bits, 5..15 */
    uint8_t tos;
    uint16_t tamanho_total;
    uint16_t id;
    uint8_t flags;    /* 3 bits: reservado, DF (2), MF (1) */
    uint16_t offset;  /* de fragmento, em unidades de 8 bytes (13 bits) */
    uint8_t ttl;
    uint8_t protocolo;
    uint16_t checksum;
    uint32_t origem;
    uint32_t destino;
} CabIpv4;

#define IPV4_FLAG_DF 2
#define IPV4_FLAG_MF 1
#define IPV4_TAM_MIN 20

/* Serializa em 20 bytes calculando o checksum. -1 se cap < 20. */
int ipv4_serializar(const CabIpv4 *c, uint8_t *buf, size_t cap);
/* Le e valida (versao, IHL, tamanho_total, checksum). Retorna o tamanho do
 * cabecalho em bytes (IHL*4) ou -1 se invalido. */
int ipv4_ler(const uint8_t *buf, size_t n, CabIpv4 *c);
/* Decrementa o TTL de um cabecalho serializado e atualiza o checksum.
 * Retorna o novo TTL, ou -1 se ja era 0 ou o cabecalho e invalido. */
int ipv4_decrementar_ttl(uint8_t *buf, size_t n);

#endif
