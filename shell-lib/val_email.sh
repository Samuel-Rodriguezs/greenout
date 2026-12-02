#!/bin/sh
# val_email.sh - validacao simples de e-mail (local@dominio.tld).
# Uso: val_email.sh EMAIL   Saida: 0 valido | 1 invalido | 2 uso incorreto
[ $# -eq 1 ] || { echo "Uso: val_email.sh EMAIL" >&2; exit 2; }
case $1 in
  *@*@*|@*|*@|'') exit 1 ;;
  *@*) ;;
  *) exit 1 ;;
esac
parte_local=${1%@*}; dom=${1#*@}
case $parte_local in
  *[!A-Za-z0-9._%+-]*|.*|*.|*..*) exit 1 ;;
esac
case $dom in
  *[!A-Za-z0-9.-]*|.*|*.|*..*|-*|*-.*|*.-*|*-) exit 1 ;;
  *.*) ;;
  *) exit 1 ;;
esac
tld=${dom##*.}
case $tld in *[!A-Za-z]*|?) exit 1 ;; esac
exit 0
