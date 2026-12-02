#!/bin/sh
# num_primo.sh - informa se N e primo (imprime sim/nao).
# Uso: num_primo.sh N   Saida: 0 primo | 1 nao primo | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: num_primo.sh N" >&2; exit 2; }
case $1 in ''|*[!0-9]*) echo "inteiro nao negativo apenas" >&2; exit 2;; esac
n=$1
if [ "$n" -lt 2 ]; then echo nao; exit 1; fi
i=2
while [ $((i * i)) -le "$n" ]; do
  if [ $((n % i)) -eq 0 ]; then echo nao; exit 1; fi
  i=$((i + 1))
done
echo sim
