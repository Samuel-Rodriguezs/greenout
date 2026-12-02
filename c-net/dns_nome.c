#include "dns_nome.h"

#include <string.h>

int dns_nome_codificar(const char *nome, uint8_t *buf, size_t cap) {
    size_t len = strlen(nome);
    if (len > 0 && nome[len - 1] == '.') len--;
    if (len == 0) return -1;
    if (len > DNS_NOME_MAX - 2) return -1;
    size_t o = 0, ini = 0;
    for (size_t i = 0; i <= len; i++) {
        if (i == len || nome[i] == '.') {
            size_t r = i - ini;
            if (r == 0 || r > 63) return -1;
            if (cap - o < r + 1) return -1;
            buf[o++] = (uint8_t)r;
            memcpy(buf + o, nome + ini, r);
            o += r;
            ini = i + 1;
        }
    }
    if (cap - o < 1) return -1;
    buf[o++] = 0;
    return (int)o;
}

int dns_nome_decodificar(const uint8_t *msg, size_t n, size_t offset, char *out, size_t cap) {
    size_t pos = offset, o = 0;
    int consumido = -1;
    int saltos = 0;
    for (;;) {
        if (pos >= n) return -1;
        uint8_t b = msg[pos];
        if ((b & 0xC0) == 0xC0) {
            if (pos + 1 >= n) return -1;
            if (consumido < 0) consumido = (int)(pos + 2 - offset);
            size_t alvo = (size_t)(((b & 0x3F) << 8) | msg[pos + 1]);
            if (++saltos > 32 || alvo >= n) return -1;
            pos = alvo;
        } else if (b & 0xC0) {
            return -1; /* tipos de rotulo reservados */
        } else if (b == 0) {
            if (consumido < 0) consumido = (int)(pos + 1 - offset);
            if (o == 0) {
                if (cap < 2) return -1;
                out[0] = '.'; /* raiz */
                out[1] = '\0';
            } else {
                out[o - 1] = '\0'; /* troca o ponto final */
            }
            return consumido;
        } else {
            if (pos + 1 + b > n) return -1;
            if (cap - o < (size_t)b + 2) return -1;
            memcpy(out + o, msg + pos + 1, b);
            o += b;
            out[o++] = '.';
            pos += 1 + (size_t)b;
        }
    }
}
