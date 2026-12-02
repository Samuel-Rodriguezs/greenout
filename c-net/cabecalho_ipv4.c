#include "cabecalho_ipv4.h"

#include "checksum_inet.h"

static void p16(uint8_t *b, uint16_t v) {
    b[0] = (uint8_t)(v >> 8);
    b[1] = (uint8_t)v;
}
static void p32(uint8_t *b, uint32_t v) {
    p16(b, (uint16_t)(v >> 16));
    p16(b + 2, (uint16_t)v);
}
static uint16_t g16(const uint8_t *b) { return (uint16_t)((b[0] << 8) | b[1]); }
static uint32_t g32(const uint8_t *b) { return ((uint32_t)g16(b) << 16) | g16(b + 2); }

int ipv4_serializar(const CabIpv4 *c, uint8_t *buf, size_t cap) {
    if (cap < IPV4_TAM_MIN) return -1;
    buf[0] = (uint8_t)((4 << 4) | 5);
    buf[1] = c->tos;
    p16(buf + 2, c->tamanho_total);
    p16(buf + 4, c->id);
    p16(buf + 6, (uint16_t)(((c->flags & 7) << 13) | (c->offset & 0x1FFF)));
    buf[8] = c->ttl;
    buf[9] = c->protocolo;
    p16(buf + 10, 0);
    p32(buf + 12, c->origem);
    p32(buf + 16, c->destino);
    p16(buf + 10, checksum_inet(buf, IPV4_TAM_MIN));
    return IPV4_TAM_MIN;
}

int ipv4_ler(const uint8_t *buf, size_t n, CabIpv4 *c) {
    if (n < IPV4_TAM_MIN) return -1;
    int versao = buf[0] >> 4, ihl = buf[0] & 15;
    if (versao != 4 || ihl < 5 || (size_t)ihl * 4 > n) return -1;
    if (!checksum_valido(buf, (size_t)ihl * 4)) return -1;
    uint16_t total = g16(buf + 2);
    if (total < (uint16_t)(ihl * 4)) return -1;
    c->versao = (uint8_t)versao;
    c->ihl = (uint8_t)ihl;
    c->tos = buf[1];
    c->tamanho_total = total;
    c->id = g16(buf + 4);
    c->flags = (uint8_t)(g16(buf + 6) >> 13);
    c->offset = g16(buf + 6) & 0x1FFF;
    c->ttl = buf[8];
    c->protocolo = buf[9];
    c->checksum = g16(buf + 10);
    c->origem = g32(buf + 12);
    c->destino = g32(buf + 16);
    return ihl * 4;
}

int ipv4_decrementar_ttl(uint8_t *buf, size_t n) {
    CabIpv4 c;
    int tam = ipv4_ler(buf, n, &c);
    if (tam < 0 || buf[8] == 0) return -1;
    buf[8]--;
    p16(buf + 10, 0);
    p16(buf + 10, checksum_inet(buf, (size_t)tam));
    return buf[8];
}
