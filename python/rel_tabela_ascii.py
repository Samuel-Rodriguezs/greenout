"""Tabela ASCII com bordas (+---+), colunas dimensionadas pelo conteúdo e alinhamento numérico."""
from __future__ import annotations

from typing import Sequence


def _eh_numero(valor: object) -> bool:
    return isinstance(valor, (int, float)) and not isinstance(valor, bool)


def tabela_ascii(cabecalhos: Sequence[str], linhas: Sequence[Sequence[object]],
                 largura_max: int | None = None) -> str:
    """Números são alinhados à direita; textos à esquerda. Textos longos são truncados com '…'."""
    n = len(cabecalhos)
    if largura_max is not None and largura_max < 2:
        raise ValueError("largura_max deve ser >= 2")
    for l in linhas:
        if len(l) != n:
            raise ValueError("linha com número de colunas diferente do cabeçalho")

    def texto(v: object) -> str:
        t = str(v)
        if largura_max is not None and len(t) > largura_max:
            t = t[:largura_max - 1] + "…"
        return t

    cab = [texto(c) for c in cabecalhos]
    corpo = [[texto(c) for c in l] for l in linhas]
    larguras = [max([len(cab[i])] + [len(l[i]) for l in corpo]) for i in range(n)]
    direita = [bool(linhas) and all(_eh_numero(l[i]) for l in linhas) for i in range(n)]
    borda = "+" + "+".join("-" * (w + 2) for w in larguras) + "+"

    def fmt(celulas: list[str], dir_: list[bool]) -> str:
        return "|" + "|".join(
            " " + (c.rjust(w) if d else c.ljust(w)) + " " for c, w, d in zip(celulas, larguras, dir_)
        ) + "|"

    saida = [borda, fmt(cab, [False] * n), borda]
    saida += [fmt(l, direita) for l in corpo]
    saida.append(borda)
    return "\n".join(saida)
