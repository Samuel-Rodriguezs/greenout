#include "tlv.h"

#include <string.h>

long tlv_escrever(uint8_t *buf, size_t cap, uint8_t tipo, const uint8_t *valor,
                  size_t tam) {
    size_t k = 0; /* bytes extras do tamanho */
    if (tam >= 128) {
        for (size_t t = tam; t; t >>= 8) k++;
        if (k > 4) return -1;
    }
    size_t total = 2 + k + tam;
    if (cap < total) return -1;
    buf[0] = tipo;
    if (k == 0) {
        buf[1] = (uint8_t)tam;
    } else {
        buf[1] = (uint8_t)(0x80 | k);
        for (size_t i = 0; i < k; i++) buf[2 + i] = (uint8_t)(tam >> (8 * (k - 1 - i)));
    }
    if (tam) memcpy(buf + 2 + k, valor, tam);
    return (long)total;
}

long tlv_ler(const uint8_t *buf, size_t n, TlvItem *item) {
    if (n < 2) return -1;
    size_t pos = 2, tam = buf[1];
    if (tam & 0x80) {
        size_t k = tam & 0x7F;
        if (k == 0 || k > 4 || n < 2 + k) return -1;
        tam = 0;
        for (size_t i = 0; i < k; i++) tam = (tam << 8) | buf[2 + i];
        if (tam < 128) return -1; /* forma nao minima */
        pos += k;
    }
    if (n - pos < tam) return -1;
    item->tipo = buf[0];
    item->valor = buf + pos;
    item->tam = tam;
    return (long)(pos + tam);
}

int tlv_buscar(const uint8_t *buf, size_t n, uint8_t tipo, TlvItem *item) {
    size_t pos = 0;
    while (pos < n) {
        TlvItem it;
        long c = tlv_ler(buf + pos, n - pos, &it);
        if (c < 0) return -2;
        if (it.tipo == tipo) {
            *item = it;
            return 0;
        }
        pos += (size_t)c;
    }
    return -1;
}

long tlv_contar(const uint8_t *buf, size_t n) {
    size_t pos = 0;
    long cont = 0;
    while (pos < n) {
        TlvItem it;
        long c = tlv_ler(buf + pos, n - pos, &it);
        if (c < 0) return -1;
        pos += (size_t)c;
        cont++;
    }
    return cont;
}
