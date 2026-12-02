#!/bin/sh
# lista_unica.sh - remove linhas repetidas da entrada padrao, mantendo a ordem.
# Uso: lista_unica.sh < lista        Saida: 0 ok
awk '!visto[$0]++'
