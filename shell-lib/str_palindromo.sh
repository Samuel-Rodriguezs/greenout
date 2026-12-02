#!/bin/sh
# str_palindromo.sh - verifica se o texto e palindromo (ignora caixa e simbolos).
# Uso: str_palindromo.sh TEXTO   Imprime sim/nao. Saida: 0 sim | 1 nao | 2 uso
[ $# -eq 1 ] || { echo "Uso: str_palindromo.sh TEXTO" >&2; exit 2; }
t=$(printf '%s' "$1" | tr '[:upper:]' '[:lower:]' | tr -cd '[:alnum:]')
resto=$t; inv=
while [ -n "$resto" ]; do
  c=${resto%"${resto#?}"}
  resto=${resto#?}
  inv=$c$inv
done
if [ "$t" = "$inv" ]; then echo sim; exit 0; fi
echo nao; exit 1
