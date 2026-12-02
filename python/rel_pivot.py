"""Tabela dinâmica (pivot): linhas x colunas com soma, totais por linha/coluna e total geral."""
from __future__ import annotations

from typing import Iterable, Mapping


def pivot(registros: Iterable[Mapping], linha: str, coluna: str, valor: str) -> tuple[list, list, list[list[float]]]:
    """Retorna (rótulos_linha, rótulos_coluna, matriz); células sem dados valem 0."""
    acumulado: dict[tuple, float] = {}
    for r in registros:
        k = (r[linha], r[coluna])
        acumulado[k] = acumulado.get(k, 0) + r[valor]
    linhas = sorted({k[0] for k in acumulado}, key=str)
    colunas = sorted({k[1] for k in acumulado}, key=str)
    matriz = [[acumulado.get((l, c), 0) for c in colunas] for l in linhas]
    return linhas, colunas, matriz


def com_totais(linhas: list, colunas: list, matriz: list[list[float]]) -> tuple[list, list, list[list[float]]]:
    """Acrescenta a coluna e a linha 'Total'."""
    nova = [l + [sum(l)] for l in matriz]
    nova.append([sum(l[j] for l in matriz) for j in range(len(colunas))] + [sum(sum(l) for l in matriz)])
    return linhas + ["Total"], colunas + ["Total"], nova


def pivot_texto(registros: Iterable[Mapping], linha: str, coluna: str, valor: str, totais: bool = True) -> str:
    ls, cs, m = pivot(registros, linha, coluna, valor)
    if not ls:
        return "(sem dados)"
    if totais:
        ls, cs, m = com_totais(ls, cs, m)
    grade = [[linha + "\\" + coluna] + [str(c) for c in cs]]
    grade += [[str(l)] + [f"{x:g}" for x in linha_m] for l, linha_m in zip(ls, m)]
    larg = [max(len(g[i]) for g in grade) for i in range(len(grade[0]))]
    fmt = lambda g: "  ".join(c.ljust(larg[0]) if i == 0 else c.rjust(larg[i]) for i, c in enumerate(g))
    return "\n".join(fmt(g) for g in grade)
