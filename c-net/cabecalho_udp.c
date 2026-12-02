#include "cabecalho_udp.h"

#include <string.h>

#include "checksum_inet.h"

static uint16_t g16(const uint8_t *b) { return (uint16_t)((b[0] << 8) | b[1]); }

static uint16_t soma_udp(uint32_t org, uint32_t dst, const uint8_t *seg, size_t n) {
    uint8_t pseudo[12] = {(uint8_t)(org >> 24), (uint8_t)(org >> 16), (uint8_t)(org >> 8),
                          (uint8_t)org,         (uint8_t)(dst >> 24), (uint8_t)(dst >> 16),
                          (uint8_t)(dst >> 8),  (uint8_t)dst,         0,
                          17,                   (uint8_t)(n >> 8),    (uint8_t)n};
    uint32_t s = checksum_soma(pseudo, sizeof pseudo, 0);
    s = checksum_soma(seg, n, s);
    return checksum_finalizar(s);
}

long udp_montar(uint32_t org, uint32_t dst, uint16_t po, uint16_t pd, const uint8_t *payload,
                size_t n, uint8_t *buf, size_t cap) {
    size_t total = UDP_TAM_CAB + n;
    if (total > 0xFFFF || cap < total) return -1;
    buf[0] = (uint8_t)(po >> 8);
    buf[1] = (uint8_t)po;
    buf[2] = (uint8_t)(pd >> 8);
    buf[3] = (uint8_t)pd;
    buf[4] = (uint8_t)(total >> 8);
    buf[5] = (uint8_t)total;
    buf[6] = buf[7] = 0;
    if (n) memcpy(buf + UDP_TAM_CAB, payload, n);
    uint16_t cs = soma_udp(org, dst, buf, total);
    if (cs == 0) cs = 0xFFFF; /* 0 significa "sem checksum" */
    buf[6] = (uint8_t)(cs >> 8);
    buf[7] = (uint8_t)cs;
    return (long)total;
}

int udp_ler(uint32_t org, uint32_t dst, const uint8_t *buf, size_t n, CabUdp *cab) {
    if (n < UDP_TAM_CAB) return -1;
    uint16_t tam = g16(buf + 4);
    if (tam < UDP_TAM_CAB || tam > n) return -1;
    uint16_t cs = g16(buf + 6);
    if (cs != 0) {
        uint16_t r = soma_udp(org, dst, buf, tam);
        if (r != 0 && !(r == 0xFFFF && cs == 0xFFFF)) return -2;
    }
    cab->porta_origem = g16(buf);
    cab->porta_destino = g16(buf + 2);
    cab->tamanho = tam;
    cab->checksum = cs;
    return 0;
}
