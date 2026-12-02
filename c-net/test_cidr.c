#include <assert.h>
#include <stdio.h>

#include "cidr.h"
#include "ip_parse.h"

static uint32_t ip(const char *s) {
    uint32_t v = 0;
    assert(ip_parse(s, &v) == 0);
    return v;
}

int main(void) {
    Cidr c;
    assert(cidr_parse("192.168.1.77/24", &c) == 0);
    assert(c.rede == ip("192.168.1.0") && c.prefixo == 24);
    assert(cidr_mascara(24) == 0xFFFFFF00u);
    assert(cidr_mascara(0) == 0 && cidr_mascara(32) == 0xFFFFFFFFu);
    assert(cidr_broadcast(c) == ip("192.168.1.255"));
    assert(cidr_total(c) == 256 && cidr_hosts(c) == 254);
    assert(cidr_contem(c, ip("192.168.1.200")));
    assert(!cidr_contem(c, ip("192.168.2.1")));

    Cidr todo;
    assert(cidr_parse("0.0.0.0/0", &todo) == 0);
    assert(cidr_total(todo) == 4294967296ull);
    assert(cidr_contem(todo, ip("8.8.8.8")));

    Cidr p31, p32;
    cidr_parse("10.0.0.1/31", &p31);
    cidr_parse("10.0.0.1/32", &p32);
    assert(p31.rede == ip("10.0.0.0") && cidr_hosts(p31) == 2);
    assert(cidr_hosts(p32) == 1 && cidr_broadcast(p32) == ip("10.0.0.1"));

    Cidr a, b, d;
    cidr_parse("10.0.0.0/8", &a);
    cidr_parse("10.20.0.0/16", &b);
    cidr_parse("11.0.0.0/8", &d);
    assert(cidr_sobrepoe(a, b) && cidr_sobrepoe(b, a));
    assert(!cidr_sobrepoe(a, d));

    Cidr e, f;
    assert(cidr_dividir(b, &e, &f) == 0);
    assert(e.rede == ip("10.20.0.0") && e.prefixo == 17);
    assert(f.rede == ip("10.20.128.0") && f.prefixo == 17);
    assert(cidr_dividir(p32, &e, &f) == -1);

    const char *ruins[] = {"10.0.0.0", "10.0.0.0/", "10.0.0.0/33", "10.0.0.0/-1",
                           "10.0.0/8", "10.0.0.0/08", "x/8", "10.0.0.0/8x", "/8"};
    for (unsigned i = 0; i < sizeof ruins / sizeof *ruins; i++)
        assert(cidr_parse(ruins[i], &c) == -1);

    puts("ok cidr");
    return 0;
}
