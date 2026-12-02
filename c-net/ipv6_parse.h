#ifndef IPV6_PARSE_H
#define IPV6_PARSE_H

#include <stddef.h>
#include <stdint.h>

/* Enderecos IPv6 de 128 bits (16 bytes, ordem de rede). */

/* Aceita a forma completa, compressao "::" (uma vez) e sufixo IPv4
 * ("::ffff:1.2.3.4"). 0 = ok, -1 = invalido. */
int ipv6_parse(const char *texto, uint8_t ip[16]);
/* Forma canonica comprimida (RFC 5952): minusculas, sem zeros a esquerda,
 * "::" no maior trecho de zeros com 2+ grupos (o primeiro em empate).
 * Retorna o tamanho ou -1 se nao couber em cap. */
int ipv6_formatar(const uint8_t ip[16], char *buf, size_t cap);
int ipv6_loopback(const uint8_t ip[16]);
int ipv6_nao_especificado(const uint8_t ip[16]);
int ipv6_link_local(const uint8_t ip[16]); /* fe80::/10 */

#endif
