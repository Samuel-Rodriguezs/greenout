"""Ranking top-N com posições (empates compartilham posição), percentual do total e barra."""
from __future__ import annotations

from typing import Mapping


def ranquear(pontos: Mapping[str, float], top: int | None = None) -> list[tuple[int, str, float]]:
    """Ordena por valor decrescente (desempate alfabético). Empates têm a mesma posição (1,2,2,4)."""
    ordenados = sorted(pontos.items(), key=lambda kv: (-kv[1], kv[0]))
    resultado = []
    posicao = 0
    anterior = None
    for i, (nome, valor) in enumerate(ordenados, 1):
        if valor != anterior:
            posicao = i
            anterior = valor
        resultado.append((posicao, nome, valor))
    return resultado if top is None else resultado[:top]


def relatorio_ranking(pontos: Mapping[str, float], top: int = 5, largura_barra: int = 10) -> str:
    if top < 1:
        raise ValueError("top deve ser >= 1")
    if largura_barra < 1:
        raise ValueError("largura_barra deve ser >= 1")
    if any(v < 0 for v in pontos.values()):
        raise ValueError("valores negativos não suportados")
    if not pontos:
        return "(sem dados)"
    total = sum(pontos.values())
    ranking = ranquear(pontos, top)
    maximo = ranking[0][2]
    larg_nome = max(len(n) for _, n, _ in ranking)
    linhas = []
    for pos, nome, valor in ranking:
        pct = valor / total * 100 if total else 0.0
        n = round(valor / maximo * largura_barra) if maximo else 0
        linhas.append(f"{pos:>2}. {nome.ljust(larg_nome)} {valor:>8g} {pct:5.1f}% {'#' * n}".rstrip())
    return "\n".join(linhas)
