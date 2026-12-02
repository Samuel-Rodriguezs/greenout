#!/bin/sh
# lista_dividir.sh - divide TEXTO por SEP (pode ter varios caracteres), um item por linha.
# Campos vazios sao preservados. Uso: lista_dividir.sh SEP TEXTO
# Saida: 0 ok | 2 uso incorreto
[ $# -eq 2 ] && [ -n "$1" ] || { echo "Uso: lista_dividir.sh SEP TEXTO (SEP nao vazio)" >&2; exit 2; }
sep=$1; resto=$2
while :; do
  case $resto in
    *"$sep"*)
      printf '%s\n' "${resto%%"$sep"*}"
      resto=${resto#*"$sep"} ;;
    *) printf '%s\n' "$resto"; break ;;
  esac
done
