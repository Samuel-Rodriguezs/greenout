"""Gerador de tabelas HTML com escape, <thead>/<tbody>, legenda e atributos de classe."""
from __future__ import annotations

from html import escape
from typing import Sequence


def tabela_html(cabecalhos: Sequence[str], linhas: Sequence[Sequence[object]],
                legenda: str | None = None, classe: str | None = None,
                alinhamentos: Sequence[str] | None = None, indent: int = 2) -> str:
    n = len(cabecalhos)
    mapa = {"esq": "left", "dir": "right", "centro": "center"}
    alinhamentos = list(alinhamentos) if alinhamentos else [None] * n
    if len(alinhamentos) != n:
        raise ValueError("alinhamentos deve ter um item por coluna")
    for a in alinhamentos:
        if a is not None and a not in mapa:
            raise ValueError(f"alinhamento inválido: {a}")

    def attr(i: int) -> str:
        return f' style="text-align: {mapa[alinhamentos[i]]}"' if alinhamentos[i] else ""

    esp = " " * indent
    abre = f'<table class="{escape(classe, quote=True)}">' if classe else "<table>"
    saida = [abre]
    if legenda:
        saida.append(f"{esp}<caption>{escape(legenda)}</caption>")
    saida += [f"{esp}<thead>", f"{esp * 2}<tr>"]
    saida += [f"{esp * 3}<th{attr(i)}>{escape(str(c))}</th>" for i, c in enumerate(cabecalhos)]
    saida += [f"{esp * 2}</tr>", f"{esp}</thead>", f"{esp}<tbody>"]
    for linha in linhas:
        if len(linha) != n:
            raise ValueError("linha com número de colunas diferente do cabeçalho")
        saida.append(f"{esp * 2}<tr>")
        saida += [f"{esp * 3}<td{attr(i)}>{escape(str(c))}</td>" for i, c in enumerate(linha)]
        saida.append(f"{esp * 2}</tr>")
    saida += [f"{esp}</tbody>", "</table>"]
    return "\n".join(saida)
