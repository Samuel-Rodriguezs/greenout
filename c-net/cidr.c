#include "cidr.h"

#include <string.h>

#include "ip_parse.h"

uint32_t cidr_mascara(int prefixo) {
    if (prefixo <= 0) return 0;
    if (prefixo >= 32) return 0xFFFFFFFFu;
    return 0xFFFFFFFFu << (32 - prefixo);
}

int cidr_parse(const char *texto, Cidr *saida) {
    if (!texto || !saida) return -1;
    const char *barra = strchr(texto, '/');
    if (!barra || barra - texto > 15) return -1;
    char ipbuf[16];
    size_t n = (size_t)(barra - texto);
    memcpy(ipbuf, texto, n);
    ipbuf[n] = '\0';
    uint32_t ip;
    if (ip_parse(ipbuf, &ip) != 0) return -1;
    const char *p = barra + 1;
    if (*p < '0' || *p > '9') return -1;
    int pref = 0;
    const char *ini = p;
    while (*p >= '0' && *p <= '9') {
        pref = pref * 10 + (*p - '0');
        if (pref > 32) return -1;
        p++;
    }
    if (*p != '\0' || (p - ini > 1 && *ini == '0')) return -1;
    saida->prefixo = pref;
    saida->rede = ip & cidr_mascara(pref);
    return 0;
}

uint32_t cidr_broadcast(Cidr c) { return c.rede | ~cidr_mascara(c.prefixo); }

uint64_t cidr_total(Cidr c) { return (uint64_t)1 << (32 - c.prefixo); }

uint64_t cidr_hosts(Cidr c) {
    if (c.prefixo == 32) return 1;
    if (c.prefixo == 31) return 2;
    return cidr_total(c) - 2;
}

int cidr_contem(Cidr c, uint32_t ip) {
    return (ip & cidr_mascara(c.prefixo)) == c.rede;
}

int cidr_sobrepoe(Cidr a, Cidr b) {
    return cidr_contem(a, b.rede) || cidr_contem(b, a.rede);
}

int cidr_dividir(Cidr c, Cidr *esq, Cidr *dir) {
    if (c.prefixo >= 32) return -1;
    esq->prefixo = dir->prefixo = c.prefixo + 1;
    esq->rede = c.rede;
    dir->rede = c.rede | (1u << (31 - c.prefixo));
    return 0;
}
