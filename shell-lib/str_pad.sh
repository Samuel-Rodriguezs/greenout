#!/bin/sh
# str_pad.sh - completa o texto ate a largura dada.
# Uso: str_pad.sh esq|dir|centro TEXTO LARGURA [CARACTERE]
# Saida: 0 ok | 1 argumento invalido | 2 uso incorreto
[ $# -ge 3 ] && [ $# -le 4 ] || { echo "Uso: str_pad.sh esq|dir|centro TEXTO LARGURA [CHAR]" >&2; exit 2; }
modo=$1; texto=$2; larg=$3; ch=${4:- }
case $larg in ''|*[!0-9]*) echo "largura invalida" >&2; exit 1;; esac
[ ${#ch} -eq 1 ] || { echo "preenchimento deve ter 1 caractere" >&2; exit 1; }
falta=$((larg - ${#texto}))
[ "$falta" -gt 0 ] || { printf '%s\n' "$texto"; exit 0; }
repete() {
  r=; i=0
  while [ "$i" -lt "$1" ]; do r=$r$ch; i=$((i + 1)); done
  printf '%s' "$r"
}
case $modo in
  esq) printf '%s%s\n' "$(repete "$falta")" "$texto" ;;
  dir) printf '%s%s\n' "$texto" "$(repete "$falta")" ;;
  centro)
    e=$((falta / 2)); d=$((falta - e))
    printf '%s%s%s\n' "$(repete "$e")" "$texto" "$(repete "$d")" ;;
  *) echo "modo invalido: $modo" >&2; exit 1 ;;
esac
