#include "base64.h"

static const char ALFA[] =
    "ABCDEFGHIJKLMNOPQRSTUVWXYZabcdefghijklmnopqrstuvwxyz0123456789+/";

size_t base64_tam_codificado(size_t n) { return (n + 2) / 3 * 4; }

long base64_codificar(const uint8_t *d, size_t n, char *out, size_t cap) {
    size_t total = base64_tam_codificado(n);
    if (cap < total + 1) return -1;
    size_t o = 0;
    for (size_t i = 0; i < n; i += 3) {
        uint32_t v = (uint32_t)d[i] << 16;
        if (i + 1 < n) v |= (uint32_t)d[i + 1] << 8;
        if (i + 2 < n) v |= d[i + 2];
        out[o++] = ALFA[(v >> 18) & 63];
        out[o++] = ALFA[(v >> 12) & 63];
        out[o++] = i + 1 < n ? ALFA[(v >> 6) & 63] : '=';
        out[o++] = i + 2 < n ? ALFA[v & 63] : '=';
    }
    out[o] = '\0';
    return (long)o;
}

static int valor(char c) {
    if (c >= 'A' && c <= 'Z') return c - 'A';
    if (c >= 'a' && c <= 'z') return c - 'a' + 26;
    if (c >= '0' && c <= '9') return c - '0' + 52;
    if (c == '+') return 62;
    if (c == '/') return 63;
    return -1;
}

long base64_decodificar(const char *t, size_t tam, uint8_t *out, size_t cap) {
    if (tam % 4 != 0) return -1;
    size_t o = 0;
    for (size_t i = 0; i < tam; i += 4) {
        int pad = 0;
        uint32_t v = 0;
        for (int k = 0; k < 4; k++) {
            char c = t[i + (size_t)k];
            if (c == '=') {
                /* so no fim do texto e nas duas ultimas posicoes */
                if (i + 4 != tam || k < 2) return -1;
                pad++;
                v <<= 6;
            } else {
                if (pad) return -1;
                int x = valor(c);
                if (x < 0) return -1;
                v = (v << 6) | (uint32_t)x;
            }
        }
        size_t nb = 3 - (size_t)pad;
        if (cap - o < nb) return -1;
        out[o++] = (uint8_t)(v >> 16);
        if (nb > 1) out[o++] = (uint8_t)(v >> 8);
        if (nb > 2) out[o++] = (uint8_t)v;
    }
    return (long)o;
}
