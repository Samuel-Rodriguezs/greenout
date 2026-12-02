#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "ipv6_parse.h"

static void ida_e_volta(const char *entrada, const char *canonico) {
    uint8_t ip[16];
    char buf[48];
    assert(ipv6_parse(entrada, ip) == 0);
    int n = ipv6_formatar(ip, buf, sizeof buf);
    assert(n == (int)strlen(canonico));
    assert(strcmp(buf, canonico) == 0);
}

int main(void) {
    ida_e_volta("2001:0db8:0000:0000:0000:ff00:0042:8329", "2001:db8::ff00:42:8329");
    ida_e_volta("2001:db8::ff00:42:8329", "2001:db8::ff00:42:8329");
    ida_e_volta("::", "::");
    ida_e_volta("::1", "::1");
    ida_e_volta("1::", "1::");
    ida_e_volta("FE80::1", "fe80::1");
    ida_e_volta("1:0:0:2:0:0:0:3", "1:0:0:2::3");       /* maior trecho vence */
    ida_e_volta("1:0:0:2:0:0:3:4", "1::2:0:0:3:4");     /* empate: o primeiro */
    ida_e_volta("1:2:3:4:5:6:7:0", "1:2:3:4:5:6:7:0");  /* zero isolado nao comprime */
    ida_e_volta("::ffff:192.168.1.1", "::ffff:c0a8:101");
    ida_e_volta("64:ff9b::10.0.0.1", "64:ff9b::a00:1");

    uint8_t ip[16];
    ipv6_parse("::1", ip);
    assert(ipv6_loopback(ip) && !ipv6_nao_especificado(ip));
    ipv6_parse("::", ip);
    assert(ipv6_nao_especificado(ip) && !ipv6_loopback(ip));
    ipv6_parse("fe80::abcd", ip);
    assert(ipv6_link_local(ip));
    ipv6_parse("fec0::1", ip);
    assert(!ipv6_link_local(ip));
    ipv6_parse("febf::1", ip);
    assert(ipv6_link_local(ip));

    ipv6_parse("2001:db8::1", ip);
    assert(ip[0] == 0x20 && ip[1] == 0x01 && ip[2] == 0x0d && ip[3] == 0xb8);
    assert(ip[15] == 1 && ip[4] == 0);

    const char *ruins[] = {"", ":", ":::", "1::2::3", "1:2:3:4:5:6:7", "1:2:3:4:5:6:7:8:9",
                           "12345::", "g::1", "1:2:3:4:5:6:7:", ":1:2:3:4:5:6:7",
                           "::1.2.3", "::1.2.3.4:5", "1:2:3:4:5:6:7::8", "1::2:", "1.2.3.4"};
    for (unsigned i = 0; i < sizeof ruins / sizeof *ruins; i++)
        assert(ipv6_parse(ruins[i], ip) == -1);
    assert(ipv6_parse(NULL, ip) == -1);

    char pequeno[4];
    ipv6_parse("2001:db8::1", ip);
    assert(ipv6_formatar(ip, pequeno, sizeof pequeno) == -1);

    puts("ok ipv6_parse");
    return 0;
}
