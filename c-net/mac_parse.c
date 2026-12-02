#include "mac_parse.h"

#include <stdio.h>
#include <string.h>

static int nibble(char c) {
    if (c >= '0' && c <= '9') return c - '0';
    if (c >= 'a' && c <= 'f') return c - 'a' + 10;
    if (c >= 'A' && c <= 'F') return c - 'A' + 10;
    return -1;
}

int mac_parse(const char *t, uint8_t mac[6]) {
    if (!t) return -1;
    size_t n = strlen(t);
    uint8_t tmp[6];
    if (n == 17 && (t[2] == ':' || t[2] == '-')) {
        char sep = t[2];
        for (int i = 0; i < 6; i++) {
            int hi = nibble(t[3 * i]), lo = nibble(t[3 * i + 1]);
            if (hi < 0 || lo < 0) return -1;
            if (i < 5 && t[3 * i + 2] != sep) return -1;
            tmp[i] = (uint8_t)((hi << 4) | lo);
        }
    } else if (n == 14 && t[4] == '.' && t[9] == '.') {
        int k = 0;
        for (size_t i = 0; i < n; i++) {
            if (i == 4 || i == 9) continue;
            int v = nibble(t[i]);
            if (v < 0) return -1;
            if (k % 2 == 0)
                tmp[k / 2] = (uint8_t)(v << 4);
            else
                tmp[k / 2] |= (uint8_t)v;
            k++;
        }
    } else {
        return -1;
    }
    memcpy(mac, tmp, 6);
    return 0;
}

int mac_formatar(const uint8_t m[6], char *buf, size_t cap) {
    if (cap < 18) return -1;
    snprintf(buf, cap, "%02x:%02x:%02x:%02x:%02x:%02x", m[0], m[1], m[2], m[3], m[4],
             m[5]);
    return 17;
}

int mac_multicast(const uint8_t m[6]) { return m[0] & 1; }

int mac_local(const uint8_t m[6]) { return (m[0] & 2) != 0; }

int mac_broadcast(const uint8_t m[6]) {
    for (int i = 0; i < 6; i++)
        if (m[i] != 0xFF) return 0;
    return 1;
}

void mac_de_multicast_ipv4(uint32_t g, uint8_t mac[6]) {
    mac[0] = 0x01;
    mac[1] = 0x00;
    mac[2] = 0x5e;
    mac[3] = (uint8_t)((g >> 16) & 0x7F);
    mac[4] = (uint8_t)(g >> 8);
    mac[5] = (uint8_t)g;
}
