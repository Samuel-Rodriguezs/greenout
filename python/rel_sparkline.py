"""Sparklines em texto: série numérica comprimida em uma linha de blocos Unicode."""
from __future__ import annotations

from typing import Sequence

BLOCOS = "▁▂▃▄▅▆▇█"


def sparkline(valores: Sequence[float], minimo: float | None = None, maximo: float | None = None) -> str:
    if not valores:
        return ""
    lo = min(valores) if minimo is None else minimo
    hi = max(valores) if maximo is None else maximo
    if hi < lo:
        raise ValueError("maximo menor que minimo")
    if hi == lo:
        return BLOCOS[0] * len(valores)
    saida = []
    for v in valores:
        v = min(max(v, lo), hi)
        saida.append(BLOCOS[round((v - lo) / (hi - lo) * (len(BLOCOS) - 1))])
    return "".join(saida)


def tendencia(valores: Sequence[float]) -> str:
    """'alta', 'baixa' ou 'estável' comparando a primeira e a última metade pela média."""
    if len(valores) < 2:
        return "estável"
    meio = len(valores) // 2
    a = sum(valores[:meio]) / meio
    b = sum(valores[-meio:]) / meio
    if b > a:
        return "alta"
    if b < a:
        return "baixa"
    return "estável"


def resumo_sparkline(nome: str, valores: Sequence[float]) -> str:
    if not valores:
        return f"{nome}: (sem dados)"
    return f"{nome}: {sparkline(valores)} min={min(valores):g} max={max(valores):g} ({tendencia(valores)})"
