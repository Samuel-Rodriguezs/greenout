#ifndef ROTA_LPM_H
#define ROTA_LPM_H

#include <stddef.h>
#include <stdint.h>

/* Tabela de roteamento IPv4 com busca por prefixo mais longo, usando uma
 * trie binaria. O valor associado e um inteiro (ex.: indice da interface). */

typedef struct TabelaRotas TabelaRotas;

TabelaRotas *rotas_criar(void);
void rotas_destruir(TabelaRotas *t);

/* Insere/substitui a rota rede/prefixo -> valor. -1 se prefixo invalido. */
int rotas_inserir(TabelaRotas *t, uint32_t rede, int prefixo, int valor);
/* Remove uma rota exata; 0 = removida, -1 = nao existia. */
int rotas_remover(TabelaRotas *t, uint32_t rede, int prefixo);
/* Busca o prefixo mais longo que cobre `ip`. 0 = achou (preenche saidas
 * opcionais), -1 = sem rota. */
int rotas_buscar(const TabelaRotas *t, uint32_t ip, int *valor, int *prefixo);
size_t rotas_quantidade(const TabelaRotas *t);

#endif
