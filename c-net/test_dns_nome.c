#include <assert.h>
#include <stdio.h>
#include <string.h>

#include "dns_nome.h"

int main(void) {
    uint8_t b[300];
    int n = dns_nome_codificar("www.exemplo.com", b, sizeof b);
    assert(n == 17);
    assert(b[0] == 3 && memcmp(b + 1, "www", 3) == 0 && b[4] == 7 && b[12] == 3);
    assert(b[16] == 0);
    assert(dns_nome_codificar("www.exemplo.com.", b, sizeof b) == 17);

    char s[256];
    assert(dns_nome_decodificar(b, 17, 0, s, sizeof s) == 17);
    assert(strcmp(s, "www.exemplo.com") == 0);

    /* mensagem com compressao: exemplo.com em 0, "mail" + ponteiro para 4 */
    uint8_t msg[64];
    int a = dns_nome_codificar("www.exemplo.com", msg, sizeof msg); /* 0..16 */
    assert(a == 17);
    msg[17] = 4;
    memcpy(msg + 18, "mail", 4);
    msg[22] = 0xC0;
    msg[23] = 4; /* aponta para "exemplo.com" */
    assert(dns_nome_decodificar(msg, 24, 17, s, sizeof s) == 7);
    assert(strcmp(s, "mail.exemplo.com") == 0);
    /* ponteiro puro */
    msg[24] = 0xC0;
    msg[25] = 0;
    assert(dns_nome_decodificar(msg, 26, 24, s, sizeof s) == 2);
    assert(strcmp(s, "www.exemplo.com") == 0);

    /* raiz */
    uint8_t raiz[1] = {0};
    assert(dns_nome_decodificar(raiz, 1, 0, s, sizeof s) == 1 && strcmp(s, ".") == 0);

    /* laco de ponteiros e ponteiros invalidos */
    uint8_t laco[2] = {0xC0, 0x00};
    assert(dns_nome_decodificar(laco, 2, 0, s, sizeof s) == -1);
    uint8_t fora[2] = {0xC0, 0x30};
    assert(dns_nome_decodificar(fora, 2, 0, s, sizeof s) == -1);
    uint8_t cortado[2] = {0xC0};
    assert(dns_nome_decodificar(cortado, 1, 0, s, sizeof s) == -1);
    uint8_t reservado[2] = {0x80, 0};
    assert(dns_nome_decodificar(reservado, 2, 0, s, sizeof s) == -1);
    uint8_t trunc[4] = {5, 'a', 'b', 'c'};
    assert(dns_nome_decodificar(trunc, 4, 0, s, sizeof s) == -1);
    assert(dns_nome_decodificar(b, 17, 17, s, sizeof s) == -1);
    assert(dns_nome_decodificar(b, 17, 0, s, 8) == -1); /* saida curta */

    /* codificacao invalida */
    assert(dns_nome_codificar("", b, sizeof b) == -1);
    assert(dns_nome_codificar(".", b, sizeof b) == -1);
    assert(dns_nome_codificar("a..b", b, sizeof b) == -1);
    assert(dns_nome_codificar(".a", b, sizeof b) == -1);
    char rotulo[80];
    memset(rotulo, 'x', 64);
    rotulo[64] = '\0';
    assert(dns_nome_codificar(rotulo, b, sizeof b) == -1);
    rotulo[63] = '\0';
    assert(dns_nome_codificar(rotulo, b, sizeof b) == 65);
    assert(dns_nome_codificar("www.exemplo.com", b, 16) == -1);

    char gigante[300];
    for (int i = 0; i < 299; i++) gigante[i] = (i % 10 == 9) ? '.' : 'a';
    gigante[299] = '\0';
    assert(dns_nome_codificar(gigante, (uint8_t[400]){0}, 400) == -1);

    puts("ok dns_nome");
    return 0;
}
