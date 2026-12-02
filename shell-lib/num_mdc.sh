#!/bin/sh
# num_mdc.sh - maximo divisor comum (algoritmo de Euclides).
# Uso: num_mdc.sh A B   (inteiros nao negativos)   Saida: 0 ok | 2 uso incorreto
[ $# -eq 2 ] || { echo "Uso: num_mdc.sh A B" >&2; exit 2; }
for v in "$1" "$2"; do
  case $v in ''|*[!0-9]*) echo "inteiros nao negativos apenas" >&2; exit 2;; esac
done
a=$1; b=$2
while [ "$b" -ne 0 ]; do t=$((a % b)); a=$b; b=$t; done
echo "$a"
