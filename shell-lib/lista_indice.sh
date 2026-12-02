#!/bin/sh
# lista_indice.sh - imprime o item N (1 = primeiro, -1 = ultimo) das linhas da entrada.
# Uso: lista_indice.sh N < lista   Saida: 0 ok | 1 fora do intervalo | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: lista_indice.sh N < lista" >&2; exit 2; }
case ${1#-} in ''|*[!0-9]*) echo "N invalido" >&2; exit 2;; esac
awk -v n="$1" '
  { l[NR] = $0 }
  END {
    i = (n < 0) ? NR + 1 + n : n
    if (n == 0 || i < 1 || i > NR) exit 1
    print l[i]
  }'
