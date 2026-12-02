#!/bin/sh
# str_reverse.sh - inverte os caracteres do texto.
# Uso: str_reverse.sh TEXTO     Saida: 0 ok | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: str_reverse.sh TEXTO" >&2; exit 2; }
resto=$1
saida=
while [ -n "$resto" ]; do
  c=${resto%"${resto#?}"}
  resto=${resto#?}
  saida=$c$saida
done
printf '%s\n' "$saida"
