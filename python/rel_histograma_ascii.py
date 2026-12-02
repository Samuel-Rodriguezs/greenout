"""Histograma em ASCII: divide os valores em faixas de mesma largura e desenha as contagens."""
from __future__ import annotations

from typing import Sequence


def contar_faixas(valores: Sequence[float], faixas: int) -> list[tuple[float, float, int]]:
    """Retorna (inicio, fim, contagem); o último intervalo inclui o máximo."""
    if faixas < 1:
        raise ValueError("faixas deve ser >= 1")
    if not valores:
        raise ValueError("sem valores")
    lo, hi = min(valores), max(valores)
    if lo == hi:
        return [(lo, hi, len(valores))] + [(hi, hi, 0)] * (faixas - 1)
    passo = (hi - lo) / faixas
    contagens = [0] * faixas
    for v in valores:
        i = min(int((v - lo) / passo), faixas - 1)
        contagens[i] += 1
    return [(lo + i * passo, lo + (i + 1) * passo, contagens[i]) for i in range(faixas)]


def histograma_ascii(valores: Sequence[float], faixas: int = 5, largura: int = 20) -> str:
    if largura < 1:
        raise ValueError("largura deve ser >= 1")
    dados = contar_faixas(valores, faixas)
    maximo = max(c for _, _, c in dados)
    rotulos = [f"[{a:g}, {b:g}{']' if i == len(dados) - 1 else ')'}" for i, (a, b, _) in enumerate(dados)]
    larg = max(len(r) for r in rotulos)
    linhas = []
    for rot, (_, _, c) in zip(rotulos, dados):
        n = round(c / maximo * largura) if maximo else 0
        if c and not n:
            n = 1
        linhas.append(f"{rot.ljust(larg)} {'#' * n} {c}")
    return "\n".join(linhas)
