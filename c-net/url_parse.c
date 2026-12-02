#include "url_parse.h"

#include <ctype.h>
#include <string.h>

/* Copia [ini, fim) para dest (de capacidade cap). -1 se nao couber. */
static int copiar(char *dest, size_t cap, const char *ini, const char *fim) {
    size_t n = (size_t)(fim - ini);
    if (n >= cap) return -1;
    memcpy(dest, ini, n);
    dest[n] = '\0';
    return 0;
}

int url_parse(const char *t, Url *u) {
    if (!t || !u) return -1;
    memset(u, 0, sizeof *u);
    u->porta = -1;

    const char *sep = strstr(t, "://");
    if (!sep || sep == t) return -1;
    if (!isalpha((unsigned char)t[0])) return -1;
    for (const char *c = t; c < sep; c++)
        if (!isalnum((unsigned char)*c) && *c != '+' && *c != '-' && *c != '.') return -1;
    if (copiar(u->esquema, sizeof u->esquema, t, sep) != 0) return -1;
    for (char *c = u->esquema; *c; c++) *c = (char)tolower((unsigned char)*c);

    const char *auth = sep + 3;
    const char *fim_auth = auth + strcspn(auth, "/?#");
    const char *arroba = NULL;
    for (const char *c = auth; c < fim_auth; c++)
        if (*c == '@') arroba = c;
    if (arroba) {
        if (copiar(u->usuario, sizeof u->usuario, auth, arroba) != 0) return -1;
        auth = arroba + 1;
    }
    const char *dois = NULL;
    for (const char *c = auth; c < fim_auth; c++)
        if (*c == ':') dois = c;
    const char *fim_host = fim_auth;
    if (dois) {
        if (dois + 1 == fim_auth) return -1;
        int p = 0;
        for (const char *c = dois + 1; c < fim_auth; c++) {
            if (*c < '0' || *c > '9') return -1;
            p = p * 10 + (*c - '0');
            if (p > 65535) return -1;
        }
        u->porta = p;
        fim_host = dois;
    }
    if (fim_host == auth) return -1;
    if (copiar(u->host, sizeof u->host, auth, fim_host) != 0) return -1;
    for (char *c = u->host; *c; c++) *c = (char)tolower((unsigned char)*c);

    const char *p = fim_auth;
    const char *fim_cam = p + strcspn(p, "?#");
    if (fim_cam == p) {
        strcpy(u->caminho, "/");
    } else if (copiar(u->caminho, sizeof u->caminho, p, fim_cam) != 0) {
        return -1;
    }
    p = fim_cam;
    if (*p == '?') {
        const char *fim_q = p + 1 + strcspn(p + 1, "#");
        if (copiar(u->consulta, sizeof u->consulta, p + 1, fim_q) != 0) return -1;
        p = fim_q;
    }
    if (*p == '#') {
        if (copiar(u->fragmento, sizeof u->fragmento, p + 1, p + 1 + strlen(p + 1)) != 0)
            return -1;
    }
    return 0;
}

int url_porta_efetiva(const Url *u) {
    if (u->porta >= 0) return u->porta;
    if (strcmp(u->esquema, "http") == 0) return 80;
    if (strcmp(u->esquema, "https") == 0) return 443;
    if (strcmp(u->esquema, "ftp") == 0) return 21;
    if (strcmp(u->esquema, "ssh") == 0) return 22;
    return -1;
}

static int hexval(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

long url_decodificar(const char *t, int mais, char *out, size_t cap) {
    size_t o = 0;
    for (size_t i = 0; t[i]; i++) {
        char c = t[i];
        if (c == '%') {
            int hi = hexval(t[i + 1]);
            int lo = hi < 0 ? -1 : hexval(t[i + 2]);
            if (hi < 0 || lo < 0) return -1;
            c = (char)((hi << 4) | lo);
            i += 2;
        } else if (c == '+' && mais) {
            c = ' ';
        }
        if (o + 1 >= cap) return -1;
        out[o++] = c;
    }
    if (cap == 0) return -1;
    out[o] = '\0';
    return (long)o;
}

long url_codificar(const char *t, char *out, size_t cap) {
    static const char HEX[] = "0123456789ABCDEF";
    size_t o = 0;
    for (size_t i = 0; t[i]; i++) {
        unsigned char c = (unsigned char)t[i];
        int livre = isalnum(c) || c == '-' || c == '.' || c == '_' || c == '~';
        size_t need = livre ? 1 : 3;
        if (o + need >= cap) return -1;
        if (livre) {
            out[o++] = (char)c;
        } else {
            out[o++] = '%';
            out[o++] = HEX[c >> 4];
            out[o++] = HEX[c & 15];
        }
    }
    if (cap == 0) return -1;
    out[o] = '\0';
    return (long)o;
}
