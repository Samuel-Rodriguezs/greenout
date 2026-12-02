#include "hexcodec.h"

#include <stdio.h>

static const char DIG[] = "0123456789abcdef";

long hex_codificar(const uint8_t *d, size_t n, char *out, size_t cap) {
    if (cap < 2 * n + 1) return -1;
    for (size_t i = 0; i < n; i++) {
        out[2 * i] = DIG[d[i] >> 4];
        out[2 * i + 1] = DIG[d[i] & 15];
    }
    out[2 * n] = '\0';
    return (long)(2 * n);
}

static int nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

long hex_decodificar(const char *t, size_t tam, uint8_t *out, size_t cap) {
    if (tam % 2 != 0 || cap < tam / 2) return -1;
    for (size_t i = 0; i < tam / 2; i++) {
        int hi = nibble(t[2 * i]), lo = nibble(t[2 * i + 1]);
        if (hi < 0 || lo < 0) return -1;
        out[i] = (uint8_t)((hi << 4) | lo);
    }
    return (long)(tam / 2);
}

long hex_linha_dump(size_t offset, const uint8_t *d, size_t n, char *out, size_t cap) {
    if (n > 16) return -1;
    char linha[96];
    size_t p = 0;
    p += (size_t)snprintf(linha + p, sizeof linha - p, "%08zx ", offset);
    for (size_t i = 0; i < 16; i++) {
        if (i == 8) linha[p++] = ' ';
        if (i < n)
            p += (size_t)snprintf(linha + p, sizeof linha - p, " %02x", d[i]);
        else
            p += (size_t)snprintf(linha + p, sizeof linha - p, "   ");
    }
    p += (size_t)snprintf(linha + p, sizeof linha - p, "  |");
    for (size_t i = 0; i < n; i++) linha[p++] = (d[i] >= 32 && d[i] < 127) ? (char)d[i] : '.';
    linha[p++] = '|';
    linha[p++] = '\n';
    linha[p] = '\0';
    if (cap < p + 1) return -1;
    for (size_t i = 0; i <= p; i++) out[i] = linha[i];
    return (long)p;
}
