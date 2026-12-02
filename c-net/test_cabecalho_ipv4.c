#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "cabecalho_ipv4.h"
#include "checksum_inet.h"

int main(void) {
    CabIpv4 c;
    memset(&c, 0, sizeof c);
    c.tamanho_total = 0x73;
    c.flags = IPV4_FLAG_DF;
    c.ttl = 0x40;
    c.protocolo = 17;
    c.origem = 0xC0A80001u;
    c.destino = 0xC0A800C7u;

    uint8_t b[20];
    assert(ipv4_serializar(&c, b, sizeof b) == 20);
    /* mesmo cabecalho do exemplo classico: checksum b861 */
    assert(b[0] == 0x45 && b[6] == 0x40 && b[7] == 0x00);
    assert(b[10] == 0xb8 && b[11] == 0x61);
    assert(checksum_valido(b, 20));
    assert(ipv4_serializar(&c, b, 19) == -1);

    CabIpv4 r;
    assert(ipv4_ler(b, sizeof b, &r) == 20);
    assert(r.versao == 4 && r.ihl == 5 && r.tamanho_total == 0x73);
    assert(r.flags == IPV4_FLAG_DF && r.offset == 0 && r.ttl == 0x40);
    assert(r.protocolo == 17 && r.origem == c.origem && r.destino == c.destino);
    assert(r.checksum == 0xb861);

    /* fragmento: MF + offset */
    c.flags = IPV4_FLAG_MF;
    c.offset = 185;
    c.id = 0x1234;
    assert(ipv4_serializar(&c, b, sizeof b) == 20);
    assert(ipv4_ler(b, sizeof b, &r) == 20);
    assert(r.flags == IPV4_FLAG_MF && r.offset == 185 && r.id == 0x1234);

    /* decremento de TTL mantem checksum valido */
    assert(ipv4_decrementar_ttl(b, sizeof b) == 0x3f);
    assert(checksum_valido(b, 20) && b[8] == 0x3f);
    b[8] = 1;
    b[10] = b[11] = 0;
    uint16_t cs = checksum_inet(b, 20);
    b[10] = (uint8_t)(cs >> 8);
    b[11] = (uint8_t)cs;
    assert(ipv4_decrementar_ttl(b, sizeof b) == 0);
    assert(ipv4_decrementar_ttl(b, sizeof b) == -1); /* TTL ja zero */

    /* invalidos */
    assert(ipv4_ler(b, 10, &r) == -1);
    uint8_t ruim[20];
    ipv4_serializar(&c, ruim, sizeof ruim);
    ruim[15] ^= 0xFF; /* checksum quebra */
    assert(ipv4_ler(ruim, sizeof ruim, &r) == -1);
    ipv4_serializar(&c, ruim, sizeof ruim);
    ruim[0] = 0x65; /* versao 6 */
    assert(ipv4_ler(ruim, sizeof ruim, &r) == -1);
    ipv4_serializar(&c, ruim, sizeof ruim);
    ruim[0] = 0x46; /* IHL maior que o buffer */
    assert(ipv4_ler(ruim, sizeof ruim, &r) == -1);

    puts("ok cabecalho_ipv4");
    return 0;
}
