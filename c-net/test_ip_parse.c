#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "ip_parse.h"

int main(void) {
    uint32_t ip;
    assert(ip_parse("192.168.1.10", &ip) == 0 && ip == 0xC0A8010Au);
    assert(ip_parse("0.0.0.0", &ip) == 0 && ip == 0);
    assert(ip_parse("255.255.255.255", &ip) == 0 && ip == 0xFFFFFFFFu);

    const char *ruins[] = {"", "1.2.3", "1.2.3.4.5", "256.1.1.1", "1.2.3.04",
                           "a.b.c.d", "1..2.3", "1.2.3.4 ", " 1.2.3.4", "1.2.3.",
                           "-1.2.3.4", "1.2.3.4/8"};
    for (size_t i = 0; i < sizeof ruins / sizeof *ruins; i++)
        assert(ip_parse(ruins[i], &ip) == -1);
    assert(ip_parse(NULL, &ip) == -1);

    char buf[16];
    assert(ip_formatar(0x0A000001u, buf, sizeof buf) == 8);
    assert(strcmp(buf, "10.0.0.1") == 0);
    assert(ip_formatar(0xFFFFFFFFu, buf, sizeof buf) == 15);
    char pequeno[8];
    assert(ip_formatar(0xFFFFFFFFu, pequeno, sizeof pequeno) == -1);

    ip_parse("10.1.2.3", &ip);
    assert(ip_classe(ip) == 'A');
    ip_parse("172.16.0.1", &ip);
    assert(ip_classe(ip) == 'B' && ip_privado(ip));
    ip_parse("172.32.0.1", &ip);
    assert(!ip_privado(ip));
    ip_parse("192.168.5.5", &ip);
    assert(ip_classe(ip) == 'C' && ip_privado(ip));
    ip_parse("224.0.0.1", &ip);
    assert(ip_classe(ip) == 'D');
    ip_parse("240.0.0.1", &ip);
    assert(ip_classe(ip) == 'E');
    ip_parse("127.0.0.1", &ip);
    assert(ip_loopback(ip) && !ip_privado(ip));
    ip_parse("8.8.8.8", &ip);
    assert(!ip_loopback(ip) && !ip_privado(ip));

    puts("ok ip_parse");
    return 0;
}
