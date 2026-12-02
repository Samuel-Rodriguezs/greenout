#!/bin/sh
# data_dia_semana.sh - dia da semana de uma data AAAA-MM-DD (ano >= 1).
# Uso: data_dia_semana.sh DATA   Saida: 0 ok | 1 data invalida | 2 uso incorreto
dir=$(dirname "$0")
[ $# -eq 1 ] || { echo "Uso: data_dia_semana.sh AAAA-MM-DD" >&2; exit 2; }
sh "$dir/data_valida.sh" "$1" || { echo "data invalida" >&2; exit 1; }
a=${1%%-*}; resto=${1#*-}; m=${resto%%-*}; d=${resto#*-}
a=${a#"${a%%[!0]*}"}; m=${m#0}; d=${d#0}
[ -n "$a" ] || { echo "ano fora do intervalo" >&2; exit 1; }
# dias desde 1970-01-01 (algoritmo de dias civis)
if [ "$m" -le 2 ]; then a=$((a - 1)); fi
era=$((a / 400)); yoe=$((a - era * 400))
mp=$(((m + 9) % 12))
doy=$(((153 * mp + 2) / 5 + d - 1))
doe=$((yoe * 365 + yoe / 4 - yoe / 100 + doy))
dias=$((era * 146097 + doe - 719468))
w=$((((dias % 7) + 7 + 4) % 7))
set -- domingo segunda terca quarta quinta sexta sabado
shift "$w"
echo "$1"
