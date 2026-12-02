"""Barras empilhadas em ASCII: cada categoria é dividida em segmentos por série, com legenda."""
from __future__ import annotations

from typing import Mapping, Sequence

SIMBOLOS = "#=+*o%@&"


def _repartir(valores: Sequence[float], largura: int) -> list[int]:
    """Converte valores em larguras inteiras somando exatamente `largura` (maior resto)."""
    total = sum(valores)
    if total == 0:
        return [0] * len(valores)
    exatos = [v / total * largura for v in valores]
    base = [int(e) for e in exatos]
    faltam = largura - sum(base)
    ordem = sorted(range(len(valores)), key=lambda i: (exatos[i] - base[i], -i), reverse=True)
    for i in ordem[:faltam]:
        base[i] += 1
    return base


def barras_empilhadas(dados: Mapping[str, Sequence[float]], series: Sequence[str], largura: int = 40) -> str:
    """Cada barra ocupa `largura` colunas (100%); o total absoluto aparece à direita."""
    if largura < 1:
        raise ValueError("largura deve ser >= 1")
    if len(series) > len(SIMBOLOS):
        raise ValueError("séries demais")
    for k, v in dados.items():
        if len(v) != len(series):
            raise ValueError(f"{k}: esperado {len(series)} valores")
        if any(x < 0 for x in v):
            raise ValueError("valores negativos não suportados")
    rotulo = max((len(str(k)) for k in dados), default=0)
    linhas = []
    for k, v in dados.items():
        partes = _repartir(v, largura)
        barra = "".join(SIMBOLOS[i] * n for i, n in enumerate(partes))
        linhas.append(f"{str(k).ljust(rotulo)} |{barra.ljust(largura)}| {sum(v):g}")
    legenda = "  ".join(f"{SIMBOLOS[i]} {s}" for i, s in enumerate(series))
    return "\n".join(linhas + ["", legenda])
