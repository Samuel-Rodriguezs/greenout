#!/bin/sh
# data_diff_dias.sh - diferenca em dias entre duas datas AAAA-MM-DD (B - A).
# Uso: data_diff_dias.sh A B   Saida: 0 ok | 1 data invalida | 2 uso incorreto
dir=$(dirname "$0")
[ $# -eq 2 ] || { echo "Uso: data_diff_dias.sh A B" >&2; exit 2; }
dias() {
  sh "$dir/data_valida.sh" "$1" || return 1
  a=${1%%-*}; r=${1#*-}; m=${r%%-*}; d=${r#*-}
  a=${a#"${a%%[!0]*}"}; m=${m#0}; d=${d#0}
  [ -n "$a" ] || return 1
  if [ "$m" -le 2 ]; then a=$((a - 1)); fi
  era=$((a / 400)); yoe=$((a - era * 400))
  mp=$(((m + 9) % 12))
  doy=$(((153 * mp + 2) / 5 + d - 1))
  doe=$((yoe * 365 + yoe / 4 - yoe / 100 + doy))
  echo $((era * 146097 + doe - 719468))
}
da=$(dias "$1") && db=$(dias "$2") || { echo "data invalida" >&2; exit 1; }
echo $((db - da))
