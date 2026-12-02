#!/bin/sh
# path_extensao.sh - extensao do arquivo (sem o ponto); vazia se nao houver.
# Arquivos ocultos como .bashrc nao tem extensao. Uso: path_extensao.sh CAMINHO
# Saida: 0 ok | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: path_extensao.sh CAMINHO" >&2; exit 2; }
b=${1##*/}
n=${b#.}
case $n in
  *.*) printf '%s\n' "${n##*.}" ;;
  *) printf '\n' ;;
esac
