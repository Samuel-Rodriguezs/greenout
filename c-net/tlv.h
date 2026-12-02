#ifndef TLV_H
#define TLV_H

#include <stddef.h>
#include <stdint.h>

/* Codificacao TLV: tipo (1 byte), tamanho (1 byte se < 128; senao 0x80|k
 * seguido de k bytes big-endian) e valor. */

typedef struct {
    uint8_t tipo;
    const uint8_t *valor; /* aponta para dentro do buffer decodificado */
    size_t tam;
} TlvItem;

/* Escreve um item em buf; retorna bytes escritos ou -1 se nao couber. */
long tlv_escrever(uint8_t *buf, size_t cap, uint8_t tipo, const uint8_t *valor,
                  size_t tam);
/* Le um item no inicio de buf; retorna bytes consumidos ou -1 se truncado
 * ou malformado. */
long tlv_ler(const uint8_t *buf, size_t n, TlvItem *item);
/* Procura o primeiro item de dado tipo numa sequencia de TLVs.
 * 0 = achou, -1 = nao achou, -2 = sequencia malformada. */
int tlv_buscar(const uint8_t *buf, size_t n, uint8_t tipo, TlvItem *item);
/* Conta itens; -1 se malformado. */
long tlv_contar(const uint8_t *buf, size_t n);

#endif
