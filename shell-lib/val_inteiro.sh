#!/bin/sh
# val_inteiro.sh - verifica se o argumento e um inteiro (com sinal opcional).
# Uso: val_inteiro.sh VALOR   Saida: 0 sim | 1 nao | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: val_inteiro.sh VALOR" >&2; exit 2; }
s=${1#[+-]}
case $s in ''|*[!0-9]*) exit 1 ;; esac
exit 0
