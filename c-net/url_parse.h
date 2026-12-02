#ifndef URL_PARSE_H
#define URL_PARSE_H

#include <stddef.h>

/* Parser de URLs no formato esquema://[usuario@]host[:porta][/caminho][?consulta][#fragmento]. */

typedef struct {
    char esquema[16];
    char usuario[64];
    char host[128];
    int porta; /* -1 se ausente */
    char caminho[256];
    char consulta[256];
    char fragmento[64];
} Url;

/* 0 = ok; -1 = invalida ou campo longo demais. Caminho vazio vira "/". */
int url_parse(const char *texto, Url *u);
/* Porta explicita ou a padrao do esquema (http 80, https 443, ftp 21,
 * ssh 22); -1 se desconhecida. */
int url_porta_efetiva(const Url *u);
/* Decodifica %XX e '+' (como espaco, se mais_e_espaco) em saida.
 * Retorna o tamanho ou -1 se invalido/nao couber. */
long url_decodificar(const char *texto, int mais_e_espaco, char *saida, size_t cap);
/* Codifica tudo exceto letras, digitos e "-._~". */
long url_codificar(const char *texto, char *saida, size_t cap);

#endif
