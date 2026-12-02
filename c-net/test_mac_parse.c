#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "mac_parse.h"

int main(void) {
    uint8_t m[6];
    const uint8_t esperado[6] = {0x00, 0x1A, 0x2B, 0x3C, 0x4D, 0x5E};
    assert(mac_parse("00:1a:2b:3c:4d:5e", m) == 0 && memcmp(m, esperado, 6) == 0);
    assert(mac_parse("00-1A-2B-3C-4D-5E", m) == 0 && memcmp(m, esperado, 6) == 0);
    assert(mac_parse("001a.2b3c.4d5e", m) == 0 && memcmp(m, esperado, 6) == 0);

    const char *ruins[] = {"", "00:1a:2b:3c:4d", "00:1a:2b:3c:4d:5e:6f", "00:1a-2b:3c:4d:5e",
                           "00:1a:2b:3c:4d:5g", "001a.2b3c.4d5", "001a:2b3c:4d5e",
                           "0:1a:2b:3c:4d:5e1", "001a.2b3c.4d5z"};
    for (unsigned i = 0; i < sizeof ruins / sizeof *ruins; i++)
        assert(mac_parse(ruins[i], m) == -1);
    assert(mac_parse(NULL, m) == -1);

    /* falha nao altera a saida */
    memcpy(m, esperado, 6);
    assert(mac_parse("00:1a:2b:3c:4d:zz", m) == -1 && memcmp(m, esperado, 6) == 0);

    char buf[18];
    assert(mac_formatar(esperado, buf, sizeof buf) == 17);
    assert(strcmp(buf, "00:1a:2b:3c:4d:5e") == 0);
    assert(mac_formatar(esperado, buf, 17) == -1);

    uint8_t bc[6] = {255, 255, 255, 255, 255, 255};
    assert(mac_broadcast(bc) && mac_multicast(bc) && mac_local(bc));
    assert(!mac_broadcast(esperado) && !mac_multicast(esperado) && !mac_local(esperado));
    uint8_t laa[6] = {0x02, 0, 0, 0, 0, 1};
    assert(mac_local(laa) && !mac_multicast(laa));

    /* 224.0.0.251 (mDNS) -> 01:00:5e:00:00:fb ; 239.129.1.2 descarta o bit 24 */
    mac_de_multicast_ipv4(0xE00000FBu, m);
    assert(mac_formatar(m, buf, sizeof buf) == 17);
    assert(strcmp(buf, "01:00:5e:00:00:fb") == 0);
    mac_de_multicast_ipv4(0xEF810102u, m);
    mac_formatar(m, buf, sizeof buf);
    assert(strcmp(buf, "01:00:5e:01:01:02") == 0);
    assert(mac_multicast(m));

    puts("ok mac_parse");
    return 0;
}
