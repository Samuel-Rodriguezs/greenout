#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "cabecalho_udp.h"

int main(void) {
    const uint32_t org = 0xC0A80001u, dst = 0xC0A80002u;
    uint8_t b[64];
    const uint8_t dados[] = "ola, udp";
    long n = udp_montar(org, dst, 5000, 53, dados, sizeof dados, b, sizeof b);
    assert(n == 8 + (long)sizeof dados);
    assert(b[0] == 0x13 && b[1] == 0x88 && b[2] == 0 && b[3] == 53);
    assert(b[4] == 0 && b[5] == (uint8_t)n);
    assert(memcmp(b + 8, dados, sizeof dados) == 0);

    CabUdp c;
    assert(udp_ler(org, dst, b, (size_t)n, &c) == 0);
    assert(c.porta_origem == 5000 && c.porta_destino == 53 && c.tamanho == n);
    assert(c.checksum != 0);

    /* pseudo-cabecalho: IP trocado invalida o checksum */
    assert(udp_ler(org, 0xC0A80003u, b, (size_t)n, &c) == -2);
    /* payload corrompido */
    b[9] ^= 0x01;
    assert(udp_ler(org, dst, b, (size_t)n, &c) == -2);
    b[9] ^= 0x01;
    assert(udp_ler(org, dst, b, (size_t)n, &c) == 0);

    /* checksum zero = nao calculado */
    b[6] = b[7] = 0;
    b[9] ^= 0x01;
    assert(udp_ler(org, dst, b, (size_t)n, &c) == 0 && c.checksum == 0);

    /* bytes extras alem do campo de tamanho sao ignorados */
    n = udp_montar(org, dst, 1, 2, dados, 3, b, sizeof b);
    assert(n == 11);
    assert(udp_ler(org, dst, b, 20, &c) == 0 && c.tamanho == 11);

    /* payload de tamanho impar e vazio */
    n = udp_montar(org, dst, 7, 7, NULL, 0, b, sizeof b);
    assert(n == 8 && udp_ler(org, dst, b, 8, &c) == 0);

    /* erros */
    assert(udp_ler(org, dst, b, 7, &c) == -1);
    n = udp_montar(org, dst, 1, 2, dados, 3, b, sizeof b);
    assert(udp_ler(org, dst, b, 10, &c) == -1); /* menor que o campo tamanho */
    assert(udp_montar(org, dst, 1, 2, dados, 3, b, 10) == -1);
    b[4] = 0;
    b[5] = 4;
    assert(udp_ler(org, dst, b, 11, &c) == -1);

    puts("ok cabecalho_udp");
    return 0;
}
