#!/bin/sh
# str_trim.sh - remove espacos em branco no inicio e no fim do texto.
# Uso: str_trim.sh TEXTO     Saida: 0 ok | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: str_trim.sh TEXTO" >&2; exit 2; }
s=$1
s=${s#"${s%%[![:space:]]*}"}
s=${s%"${s##*[![:space:]]}"}
printf '%s\n' "$s"
