#include "ipv6_parse.h"

#include <stdio.h>
#include <string.h>

#include "ip_parse.h"

static int nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

int ipv6_parse(const char *t, uint8_t ip[16]) {
    if (!t) return -1;
    uint16_t grupos[8];
    int n = 0;         /* grupos lidos */
    int compressao = -1; /* indice onde ocorreu "::" */
    const char *p = t;

    if (p[0] == ':') {
        if (p[1] != ':') return -1;
        compressao = 0;
        p += 2;
    }
    while (*p) {
        if (n >= 8) return -1;
        /* sufixo IPv4: ultimo componente com ponto */
        const char *fim = p;
        while (*fim && *fim != ':') fim++;
        int tem_ponto = 0;
        for (const char *q = p; q < fim; q++)
            if (*q == '.') tem_ponto = 1;
        if (tem_ponto) {
            if (*fim != '\0' || n > 6) return -1;
            uint32_t v4;
            if (ip_parse(p, &v4) != 0) return -1;
            grupos[n++] = (uint16_t)(v4 >> 16);
            grupos[n++] = (uint16_t)(v4 & 0xFFFF);
            p = fim;
            break;
        }
        int digitos = 0;
        unsigned v = 0;
        while (*p && *p != ':') {
            int x = nibble(*p);
            if (x < 0 || ++digitos > 4) return -1;
            v = (v << 4) | (unsigned)x;
            p++;
        }
        if (digitos == 0) return -1;
        grupos[n++] = (uint16_t)v;
        if (*p == ':') {
            p++;
            if (*p == ':') {
                if (compressao >= 0) return -1;
                compressao = n;
                p++;
            } else if (*p == '\0') {
                return -1; /* ":" no final */
            }
        }
    }
    if (compressao < 0) {
        if (n != 8) return -1;
    } else {
        if (n > 7) return -1;
        int falta = 8 - n;
        memmove(grupos + compressao + falta, grupos + compressao,
                (size_t)(n - compressao) * sizeof grupos[0]);
        for (int i = 0; i < falta; i++) grupos[compressao + i] = 0;
    }
    for (int i = 0; i < 8; i++) {
        ip[2 * i] = (uint8_t)(grupos[i] >> 8);
        ip[2 * i + 1] = (uint8_t)grupos[i];
    }
    return 0;
}

int ipv6_formatar(const uint8_t ip[16], char *buf, size_t cap) {
    uint16_t g[8];
    for (int i = 0; i < 8; i++) g[i] = (uint16_t)((ip[2 * i] << 8) | ip[2 * i + 1]);
    int melhor_ini = -1, melhor_tam = 0;
    for (int i = 0; i < 8;) {
        if (g[i] != 0) {
            i++;
            continue;
        }
        int j = i;
        while (j < 8 && g[j] == 0) j++;
        if (j - i > melhor_tam) {
            melhor_tam = j - i;
            melhor_ini = i;
        }
        i = j;
    }
    if (melhor_tam < 2) melhor_ini = -1;

    char saida[48];
    size_t o = 0;
    for (int i = 0; i < 8; i++) {
        if (i == melhor_ini) {
            saida[o++] = ':';
            saida[o++] = ':';
            i += melhor_tam - 1;
            continue;
        }
        if (o > 0 && saida[o - 1] != ':') saida[o++] = ':';
        o += (size_t)snprintf(saida + o, sizeof saida - o, "%x", g[i]);
    }
    saida[o] = '\0';
    if (cap < o + 1) return -1;
    memcpy(buf, saida, o + 1);
    return (int)o;
}

int ipv6_nao_especificado(const uint8_t ip[16]) {
    for (int i = 0; i < 16; i++)
        if (ip[i]) return 0;
    return 1;
}

int ipv6_loopback(const uint8_t ip[16]) {
    for (int i = 0; i < 15; i++)
        if (ip[i]) return 0;
    return ip[15] == 1;
}

int ipv6_link_local(const uint8_t ip[16]) { return ip[0] == 0xFE && (ip[1] & 0xC0) == 0x80; }
