#ifndef CIDR_H
#define CIDR_H

#include <stdint.h>

/* Bloco CIDR IPv4: endereco base ja normalizado (bits de host zerados). */
typedef struct {
    uint32_t rede;
    int prefixo; /* 0..32 */
} Cidr;

/* "a.b.c.d/n". 0 = ok, -1 = invalido. Os bits de host sao zerados. */
int cidr_parse(const char *texto, Cidr *saida);
uint32_t cidr_mascara(int prefixo);
uint32_t cidr_broadcast(Cidr c);
/* Total de enderecos no bloco (2^(32-prefixo)). */
uint64_t cidr_total(Cidr c);
/* Hosts utilizaveis (exclui rede e broadcast; /31 -> 2, /32 -> 1). */
uint64_t cidr_hosts(Cidr c);
int cidr_contem(Cidr c, uint32_t ip);
/* 1 se os blocos se sobrepoem. */
int cidr_sobrepoe(Cidr a, Cidr b);
/* Divide em duas metades; -1 se prefixo ja for 32. */
int cidr_dividir(Cidr c, Cidr *esq, Cidr *dir);

#endif
