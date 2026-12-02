#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "url_parse.h"

int main(void) {
    Url u;
    assert(url_parse("https://user@Exemplo.COM:8443/a/b.html?x=1&y=2#topo", &u) == 0);
    assert(strcmp(u.esquema, "https") == 0 && strcmp(u.usuario, "user") == 0);
    assert(strcmp(u.host, "exemplo.com") == 0 && u.porta == 8443);
    assert(strcmp(u.caminho, "/a/b.html") == 0);
    assert(strcmp(u.consulta, "x=1&y=2") == 0 && strcmp(u.fragmento, "topo") == 0);
    assert(url_porta_efetiva(&u) == 8443);

    assert(url_parse("http://exemplo.com", &u) == 0);
    assert(strcmp(u.caminho, "/") == 0 && u.porta == -1 && u.usuario[0] == '\0');
    assert(url_porta_efetiva(&u) == 80);

    assert(url_parse("HTTPS://a.b?q=1", &u) == 0);
    assert(strcmp(u.esquema, "https") == 0 && strcmp(u.caminho, "/") == 0);
    assert(strcmp(u.consulta, "q=1") == 0 && url_porta_efetiva(&u) == 443);

    assert(url_parse("ftp://h#f", &u) == 0);
    assert(strcmp(u.fragmento, "f") == 0 && url_porta_efetiva(&u) == 21);
    assert(url_parse("ssh://git@h:22", &u) == 0 && u.porta == 22);
    assert(url_parse("gopher://h/", &u) == 0 && url_porta_efetiva(&u) == -1);

    /* '?' dentro do fragmento nao vira consulta */
    assert(url_parse("http://h/p#a?b", &u) == 0);
    assert(u.consulta[0] == '\0' && strcmp(u.fragmento, "a?b") == 0);

    const char *ruins[] = {"", "exemplo.com", "://h", "http://", "http://:80/",
                           "http://h:/", "http://h:99999/", "http://h:8a/", "1http://h",
                           "ht tp://h", "http:///caminho"};
    for (unsigned i = 0; i < sizeof ruins / sizeof *ruins; i++)
        assert(url_parse(ruins[i], &u) == -1);
    assert(url_parse(NULL, &u) == -1);

    char longo[400] = "http://h/";
    memset(longo + 9, 'a', 300);
    longo[309] = '\0';
    assert(url_parse(longo, &u) == -1);

    char b[64];
    assert(url_decodificar("a%20b+c%2Fd", 1, b, sizeof b) == 7);
    assert(strcmp(b, "a b c/d") == 0);
    assert(url_decodificar("a+b", 0, b, sizeof b) == 3 && strcmp(b, "a+b") == 0);
    assert(url_decodificar("%zz", 1, b, sizeof b) == -1);
    assert(url_decodificar("abc%4", 1, b, sizeof b) == -1);
    assert(url_decodificar("abcdef", 1, b, 4) == -1);

    assert(url_codificar("ola mundo/ç", b, sizeof b) == 20);
    assert(strcmp(b, "ola%20mundo%2F%C3%A7") == 0);
    assert(url_codificar("a-b._c~", b, sizeof b) == 7);
    assert(url_codificar("a b", b, 4) == -1);
    char rt[64];
    url_codificar("x=1&y=2 ok", b, sizeof b);
    assert(url_decodificar(b, 0, rt, sizeof rt) == 10 && strcmp(rt, "x=1&y=2 ok") == 0);

    puts("ok url_parse");
    return 0;
}
