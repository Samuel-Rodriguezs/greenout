#!/bin/sh
# data_bissexto.sh - informa se o ano e bissexto (imprime sim/nao).
# Uso: data_bissexto.sh ANO   Saida: 0 bissexto | 1 nao | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: data_bissexto.sh ANO" >&2; exit 2; }
case $1 in ''|*[!0-9]*) echo "ano invalido" >&2; exit 2;; esac
a=$1
while [ ${#a} -gt 1 ] && [ "${a#0}" != "$a" ]; do a=${a#0}; done
if [ $((a % 400)) -eq 0 ] || { [ $((a % 4)) -eq 0 ] && [ $((a % 100)) -ne 0 ]; }; then
  echo sim; exit 0
fi
echo nao; exit 1
