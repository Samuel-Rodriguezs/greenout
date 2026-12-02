#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "tlv.h"

int main(void) {
    uint8_t buf[512];
    long n = tlv_escrever(buf, sizeof buf, 0x01, (const uint8_t *)"abc", 3);
    assert(n == 5);
    assert(buf[0] == 1 && buf[1] == 3 && memcmp(buf + 2, "abc", 3) == 0);

    TlvItem it;
    assert(tlv_ler(buf, (size_t)n, &it) == 5);
    assert(it.tipo == 1 && it.tam == 3 && memcmp(it.valor, "abc", 3) == 0);

    /* valor vazio */
    long v = tlv_escrever(buf + n, sizeof buf - (size_t)n, 0x02, NULL, 0);
    assert(v == 2);

    /* valor longo: tamanho em forma longa */
    uint8_t grande[300];
    for (int i = 0; i < 300; i++) grande[i] = (uint8_t)i;
    long g = tlv_escrever(buf + n + v, sizeof buf - (size_t)(n + v), 0x03, grande, 300);
    assert(g == 2 + 2 + 300);
    assert(buf[n + v + 1] == 0x82 && buf[n + v + 2] == 0x01 && buf[n + v + 3] == 0x2C);

    size_t total = (size_t)(n + v + g);
    assert(tlv_contar(buf, total) == 3);
    assert(tlv_buscar(buf, total, 0x03, &it) == 0);
    assert(it.tam == 300 && memcmp(it.valor, grande, 300) == 0);
    assert(tlv_buscar(buf, total, 0x02, &it) == 0 && it.tam == 0);
    assert(tlv_buscar(buf, total, 0x09, &it) == -1);

    /* truncado e malformado */
    assert(tlv_ler(buf, 4, &it) == -1);
    assert(tlv_ler(buf, 1, &it) == -1);
    assert(tlv_contar(buf, total - 1) == -1);
    assert(tlv_buscar(buf, total - 1, 0x09, &it) == -2);
    const uint8_t nao_minimo[] = {0x05, 0x81, 0x03, 1, 2, 3};
    assert(tlv_ler(nao_minimo, sizeof nao_minimo, &it) == -1);
    const uint8_t indefinido[] = {0x05, 0x80};
    assert(tlv_ler(indefinido, 2, &it) == -1);

    /* buffer pequeno */
    uint8_t pequeno[4];
    assert(tlv_escrever(pequeno, sizeof pequeno, 1, (const uint8_t *)"abc", 3) == -1);
    assert(tlv_contar(NULL, 0) == 0);

    puts("ok tlv");
    return 0;
}
