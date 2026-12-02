"""Escritor e leitor de CSV (RFC 4180 simplificado) com separador configurável."""
from __future__ import annotations

from typing import Iterable, Sequence


def _campo(valor: object, sep: str) -> str:
    texto = "" if valor is None else str(valor)
    if any(c in texto for c in (sep, '"', "\n", "\r")):
        return '"' + texto.replace('"', '""') + '"'
    return texto


def gerar_csv(cabecalhos: Sequence[str], linhas: Iterable[Sequence[object]], sep: str = ",") -> str:
    if len(sep) != 1 or sep in '"\n\r':
        raise ValueError("separador inválido")
    saida = [sep.join(_campo(c, sep) for c in cabecalhos)]
    for linha in linhas:
        if len(linha) != len(cabecalhos):
            raise ValueError("linha com número de colunas diferente do cabeçalho")
        saida.append(sep.join(_campo(c, sep) for c in linha))
    return "\r\n".join(saida) + "\r\n"


def ler_csv(texto: str, sep: str = ",") -> list[list[str]]:
    linhas: list[list[str]] = []
    campo: list[str] = []
    linha: list[str] = []
    entre_aspas = False
    i = 0
    houve_conteudo = False
    while i < len(texto):
        c = texto[i]
        if entre_aspas:
            if c == '"':
                if i + 1 < len(texto) and texto[i + 1] == '"':
                    campo.append('"')
                    i += 1
                else:
                    entre_aspas = False
            else:
                campo.append(c)
        elif c == '"':
            entre_aspas = True
            houve_conteudo = True
        elif c == sep:
            linha.append("".join(campo))
            campo = []
            houve_conteudo = True
        elif c in "\r\n":
            if c == "\r" and i + 1 < len(texto) and texto[i + 1] == "\n":
                i += 1
            if houve_conteudo or campo or linha:
                linha.append("".join(campo))
                linhas.append(linha)
            campo, linha, houve_conteudo = [], [], False
        else:
            campo.append(c)
            houve_conteudo = True
        i += 1
    if entre_aspas:
        raise ValueError("aspas não fechadas")
    if houve_conteudo or campo or linha:
        linha.append("".join(campo))
        linhas.append(linha)
    return linhas
