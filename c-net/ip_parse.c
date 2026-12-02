#include "ip_parse.h"

#include <stdio.h>

int ip_parse(const char *texto, uint32_t *saida) {
    if (!texto || !saida) return -1;
    uint32_t ip = 0;
    const char *p = texto;
    for (int campo = 0; campo < 4; campo++) {
        if (*p < '0' || *p > '9') return -1;
        const char *ini = p;
        unsigned v = 0;
        while (*p >= '0' && *p <= '9') {
            v = v * 10 + (unsigned)(*p - '0');
            if (v > 255) return -1;
            p++;
        }
        if (p - ini > 1 && *ini == '0') return -1;
        ip = (ip << 8) | v;
        if (campo < 3) {
            if (*p != '.') return -1;
            p++;
        }
    }
    if (*p != '\0') return -1;
    *saida = ip;
    return 0;
}

int ip_formatar(uint32_t ip, char *buf, size_t tam) {
    int n = snprintf(buf, tam, "%u.%u.%u.%u", (unsigned)(ip >> 24),
                     (unsigned)((ip >> 16) & 255), (unsigned)((ip >> 8) & 255),
                     (unsigned)(ip & 255));
    if (n < 0 || (size_t)n >= tam) return -1;
    return n;
}

char ip_classe(uint32_t ip) {
    if ((ip >> 31) == 0) return 'A';
    if ((ip >> 30) == 2) return 'B';
    if ((ip >> 29) == 6) return 'C';
    if ((ip >> 28) == 14) return 'D';
    return 'E';
}

int ip_privado(uint32_t ip) {
    return (ip >> 24) == 10 || (ip >> 20) == 0xAC1 || (ip >> 16) == 0xC0A8;
}

int ip_loopback(uint32_t ip) { return (ip >> 24) == 127; }
