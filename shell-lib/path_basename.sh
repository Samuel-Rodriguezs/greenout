#!/bin/sh
# path_basename.sh - ultimo componente de um caminho, com sufixo opcional removido.
# Uso: path_basename.sh CAMINHO [SUFIXO]   Saida: 0 ok | 2 uso incorreto
[ $# -ge 1 ] && [ $# -le 2 ] || { echo "Uso: path_basename.sh CAMINHO [SUFIXO]" >&2; exit 2; }
p=$1
while [ "$p" != "/" ] && [ "${p%/}" != "$p" ]; do p=${p%/}; done
if [ "$p" = "/" ]; then echo /; exit 0; fi
b=${p##*/}
if [ $# -eq 2 ] && [ -n "$2" ] && [ "$b" != "$2" ]; then b=${b%"$2"}; fi
printf '%s\n' "$b"
