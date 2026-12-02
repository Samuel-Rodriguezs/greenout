#!/bin/sh
# path_dirname.sh - diretorio pai de um caminho.
# Uso: path_dirname.sh CAMINHO   Saida: 0 ok | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: path_dirname.sh CAMINHO" >&2; exit 2; }
p=$1
while [ "$p" != "/" ] && [ "${p%/}" != "$p" ]; do p=${p%/}; done
case $p in
  /) echo /; exit 0 ;;
  '') echo .; exit 0 ;;
  */*) p=${p%/*} ;;
  *) echo .; exit 0 ;;
esac
while [ "$p" != "/" ] && [ "${p%/}" != "$p" ]; do p=${p%/}; done
printf '%s\n' "${p:-/}"
