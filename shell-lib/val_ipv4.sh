#!/bin/sh
# val_ipv4.sh - valida um endereco IPv4 decimal (sem zeros a esquerda).
# Uso: val_ipv4.sh ENDERECO   Saida: 0 valido | 1 invalido | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: val_ipv4.sh ENDERECO" >&2; exit 2; }
case $1 in ''|.*|*.|*..*|*[!0-9.]*) exit 1 ;; esac
pontos=$(printf '%s' "$1" | tr -cd '.')
[ ${#pontos} -eq 3 ] || exit 1
velho=$IFS; IFS=.
set -f; set -- $1; IFS=$velho
for o in "$@"; do
  [ ${#o} -le 3 ] || exit 1
  case $o in 0?*) exit 1 ;; esac
  [ "$o" -le 255 ] || exit 1
done
exit 0
