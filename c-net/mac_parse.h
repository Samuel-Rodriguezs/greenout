#ifndef MAC_PARSE_H
#define MAC_PARSE_H

#include <stddef.h>
#include <stdint.h>

/* Enderecos MAC de 48 bits. */

/* Aceita "aa:bb:cc:dd:ee:ff", "aa-bb-cc-dd-ee-ff" ou "aabb.ccdd.eeff"
 * (maiusculas ou minusculas; separador nao pode ser misturado).
 * 0 = ok, -1 = invalido. */
int mac_parse(const char *texto, uint8_t mac[6]);
/* Escreve "aa:bb:cc:dd:ee:ff" (18 bytes com '\0'); -1 se cap < 18. */
int mac_formatar(const uint8_t mac[6], char *buf, size_t cap);
int mac_multicast(const uint8_t mac[6]);
/* Bit "localmente administrado". */
int mac_local(const uint8_t mac[6]);
int mac_broadcast(const uint8_t mac[6]);
/* Endereco multicast MAC para um grupo IPv4 (01:00:5e + 23 bits baixos). */
void mac_de_multicast_ipv4(uint32_t grupo, uint8_t mac[6]);

#endif
