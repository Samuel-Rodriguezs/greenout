#!/bin/sh
# val_cpf.sh - valida CPF (com ou sem pontuacao) pelos digitos verificadores.
# Uso: val_cpf.sh CPF   Saida: 0 valido | 1 invalido | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: val_cpf.sh CPF" >&2; exit 2; }
case $1 in
  [0-9][0-9][0-9].[0-9][0-9][0-9].[0-9][0-9][0-9]-[0-9][0-9]) ;;
  [0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9][0-9]) ;;
  *) exit 1 ;;
esac
s=$(printf '%s' "$1" | tr -d '.-')
primeiro=${s%"${s#?}"}
iguais=$(printf '%s' "$s" | tr -d "$primeiro")
[ -n "$iguais" ] || exit 1
resto=$s; i=0; s1=0; s2=0; d9=; d10=
while [ -n "$resto" ]; do
  c=${resto%"${resto#?}"}; resto=${resto#?}
  if [ $i -le 8 ]; then
    s1=$((s1 + c * (10 - i)))
    s2=$((s2 + c * (11 - i)))
  fi
  [ $i -eq 9 ] && d9=$c
  [ $i -eq 10 ] && d10=$c
  i=$((i + 1))
done
v1=$(((s1 * 10) % 11)); [ $v1 -eq 10 ] && v1=0
[ "$v1" -eq "$d9" ] || exit 1
s2=$((s2 + v1 * 2))
v2=$(((s2 * 10) % 11)); [ $v2 -eq 10 ] && v2=0
[ "$v2" -eq "$d10" ]
