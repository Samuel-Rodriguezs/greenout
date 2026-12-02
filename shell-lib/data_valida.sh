#!/bin/sh
# data_valida.sh - valida uma data no formato AAAA-MM-DD.
# Uso: data_valida.sh DATA   Saida: 0 valida | 1 invalida | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: data_valida.sh AAAA-MM-DD" >&2; exit 2; }
case $1 in
  [0-9][0-9][0-9][0-9]-[0-9][0-9]-[0-9][0-9]) ;;
  *) exit 1 ;;
esac
a=${1%%-*}; resto=${1#*-}; m=${resto%%-*}; d=${resto#*-}
m=${m#0}; d=${d#0}
[ "$m" -ge 1 ] && [ "$m" -le 12 ] || exit 1
case $m in
  4|6|9|11) max=30 ;;
  2)
    a=${a#"${a%%[!0]*}"}; a=${a:-0}
    if [ $((a % 400)) -eq 0 ] || { [ $((a % 4)) -eq 0 ] && [ $((a % 100)) -ne 0 ]; }; then max=29; else max=28; fi ;;
  *) max=31 ;;
esac
[ "$d" -ge 1 ] && [ "$d" -le "$max" ]
