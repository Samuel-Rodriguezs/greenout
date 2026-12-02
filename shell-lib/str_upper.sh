#!/bin/sh
# str_upper.sh - converte o texto (ASCII) para maiusculas.
# Uso: str_upper.sh TEXTO     Saida: 0 ok | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: str_upper.sh TEXTO" >&2; exit 2; }
printf '%s\n' "$1" | tr '[:lower:]' '[:upper:]'
