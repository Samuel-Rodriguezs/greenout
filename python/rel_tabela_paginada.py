"""Tabela longa paginada em texto: repete o cabeçalho em cada página e numera as páginas."""
from __future__ import annotations

from typing import Sequence

from rel_paginacao_texto import paginar


def tabela_paginada(cabecalhos: Sequence[str], linhas: Sequence[Sequence[object]],
                    linhas_por_pagina: int = 20, titulo: str = "") -> list[str]:
    n = len(cabecalhos)
    for l in linhas:
        if len(l) != n:
            raise ValueError("linha com número de colunas diferente do cabeçalho")
    # larguras calculadas sobre todas as páginas, para as colunas alinharem entre elas
    cab = [str(c) for c in cabecalhos]
    corpo = [[str(c) for c in l] for l in linhas]
    larguras = [max([len(cab[i])] + [len(l[i]) for l in corpo]) for i in range(n)]
    numericas = [bool(linhas) and all(isinstance(l[i], (int, float)) and not isinstance(l[i], bool)
                                      for l in linhas) for i in range(n)]

    def fmt(celulas: list[str], dir_: list[bool]) -> str:
        return "  ".join(c.rjust(w) if d else c.ljust(w) for c, w, d in zip(celulas, larguras, dir_)).rstrip()

    cabeca = fmt(cab, [False] * n)
    regua = "  ".join("-" * w for w in larguras)
    blocos = paginar([fmt(l, numericas) for l in corpo], linhas_por_pagina) or [[]]
    total = len(blocos)
    paginas = []
    for p, bloco in enumerate(blocos, 1):
        partes = [titulo] if titulo else []
        partes += [cabeca, regua] + bloco
        partes += [regua, f"Página {p}/{total}"]
        paginas.append("\n".join(partes))
    return paginas
