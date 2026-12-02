#!/bin/sh
# str_contar.sh - conta ocorrencias (sem sobreposicao) de SUB em TEXTO.
# Uso: str_contar.sh TEXTO SUB     Saida: 0 ok | 2 uso incorreto
[ $# -eq 2 ] && [ -n "$2" ] || { echo "Uso: str_contar.sh TEXTO SUB (SUB nao vazio)" >&2; exit 2; }
resto=$1; sub=$2; n=0
while :; do
  case $resto in
    *"$sub"*) n=$((n + 1)); resto=${resto#*"$sub"} ;;
    *) break ;;
  esac
done
printf '%s\n' "$n"
