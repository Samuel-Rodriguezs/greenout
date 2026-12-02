#!/bin/sh
# data_dias_mes.sh - numero de dias de um mes.
# Uso: data_dias_mes.sh ANO MES   Saida: 0 ok | 2 uso incorreto
[ $# -eq 2 ] && [ -n "$1" ] && [ -n "$2" ] || { echo "Uso: data_dias_mes.sh ANO MES" >&2; exit 2; }
case $1$2 in *[!0-9]*) echo "argumentos invalidos" >&2; exit 2;; esac
a=$1; m=$2
while [ ${#a} -gt 1 ] && [ "${a#0}" != "$a" ]; do a=${a#0}; done
while [ ${#m} -gt 1 ] && [ "${m#0}" != "$m" ]; do m=${m#0}; done
if [ "$m" -lt 1 ] || [ "$m" -gt 12 ]; then echo "mes invalido" >&2; exit 2; fi
case $m in
  4|6|9|11) echo 30 ;;
  2)
    if [ $((a % 400)) -eq 0 ] || { [ $((a % 4)) -eq 0 ] && [ $((a % 100)) -ne 0 ]; }; then
      echo 29
    else
      echo 28
    fi ;;
  *) echo 31 ;;
esac
