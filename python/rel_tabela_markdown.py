"""Gerador de tabelas Markdown com alinhamento por coluna e colunas com largura uniforme."""
from __future__ import annotations

from typing import Sequence

ALINHAMENTOS = ("esq", "dir", "centro")


def _escapar(valor: object) -> str:
    return str(valor).replace("|", "\\|").replace("\n", " ")


def _separador(largura: int, alin: str) -> str:
    if alin == "dir":
        return "-" * (largura - 1) + ":"
    if alin == "centro":
        return ":" + "-" * (largura - 2) + ":"
    return ":" + "-" * (largura - 1)


def _celula(texto: str, largura: int, alin: str) -> str:
    if alin == "dir":
        return texto.rjust(largura)
    if alin == "centro":
        return texto.center(largura)
    return texto.ljust(largura)


def tabela_markdown(cabecalhos: Sequence[str], linhas: Sequence[Sequence[object]],
                    alinhamentos: Sequence[str] | None = None) -> str:
    n = len(cabecalhos)
    alinhamentos = list(alinhamentos) if alinhamentos else ["esq"] * n
    if len(alinhamentos) != n:
        raise ValueError("alinhamentos deve ter um item por coluna")
    for a in alinhamentos:
        if a not in ALINHAMENTOS:
            raise ValueError(f"alinhamento inválido: {a}")
    corpo = []
    for linha in linhas:
        if len(linha) != n:
            raise ValueError("linha com número de colunas diferente do cabeçalho")
        corpo.append([_escapar(c) for c in linha])
    cab = [_escapar(c) for c in cabecalhos]
    larguras = [max(3, len(cab[i]), *(len(l[i]) for l in corpo)) for i in range(n)]
    saida = ["| " + " | ".join(_celula(cab[i], larguras[i], alinhamentos[i]) for i in range(n)) + " |",
             "| " + " | ".join(_separador(larguras[i], alinhamentos[i]) for i in range(n)) + " |"]
    for l in corpo:
        saida.append("| " + " | ".join(_celula(l[i], larguras[i], alinhamentos[i]) for i in range(n)) + " |")
    return "\n".join(saida)
