#!/bin/sh
# lista_juntar.sh - junta as linhas da entrada padrao com um separador.
# Uso: lista_juntar.sh SEP < lista     Saida: 0 ok | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: lista_juntar.sh SEP < lista" >&2; exit 2; }
sep=$1; saida=; primeiro=1
while IFS= read -r linha || [ -n "$linha" ]; do
  if [ $primeiro -eq 1 ]; then saida=$linha; primeiro=0
  else saida=$saida$sep$linha; fi
done
printf '%s\n' "$saida"
