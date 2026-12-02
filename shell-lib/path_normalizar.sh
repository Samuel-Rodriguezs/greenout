#!/bin/sh
# path_normalizar.sh - normaliza um caminho lexicamente (resolve ., .. e barras repetidas).
# Uso: path_normalizar.sh CAMINHO   Saida: 0 ok | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: path_normalizar.sh CAMINHO" >&2; exit 2; }
abs=0
case $1 in /*) abs=1 ;; esac
out=
velho=$IFS; IFS=/; set -f
for p in $1; do
  case $p in
    ''|.) ;;
    ..)
      case $out in
        ''|..|*/..) if [ $abs -eq 0 ]; then out=${out:+$out/}..; fi ;;
        */*) out=${out%/*} ;;
        *) out= ;;
      esac ;;
    *) out=${out:+$out/}$p ;;
  esac
done
IFS=$velho; set +f
if [ $abs -eq 1 ]; then printf '/%s\n' "$out"
else printf '%s\n' "${out:-.}"; fi
