"""Relatório de agrupamento: agrupa registros por chave e calcula soma, média, mínimo, máximo e contagem."""
from __future__ import annotations

from typing import Callable, Iterable, Mapping

AGREGACOES: dict[str, Callable[[list[float]], float]] = {
    "soma": sum,
    "media": lambda v: sum(v) / len(v),
    "min": min,
    "max": max,
    "contagem": len,
}


def agrupar(registros: Iterable[Mapping], chave: str, valor: str,
            agregacoes: tuple[str, ...] = ("soma", "media", "contagem")) -> dict[object, dict[str, float]]:
    for a in agregacoes:
        if a not in AGREGACOES:
            raise ValueError(f"agregação desconhecida: {a}")
    grupos: dict[object, list[float]] = {}
    for r in registros:
        grupos.setdefault(r[chave], []).append(r[valor])
    return {k: {a: AGREGACOES[a](v) for a in agregacoes} for k, v in sorted(grupos.items(), key=lambda kv: str(kv[0]))}


def total_geral(resumo: dict[object, dict[str, float]], agregacao: str = "soma") -> float:
    return sum(g[agregacao] for g in resumo.values())


def relatorio_texto(resumo: dict[object, dict[str, float]], titulo_chave: str = "grupo") -> str:
    """Tabela de texto com uma linha por grupo; colunas são as agregações calculadas."""
    if not resumo:
        return "(sem dados)"
    colunas = list(next(iter(resumo.values())))
    linhas = [[titulo_chave] + colunas]
    for k, g in resumo.items():
        linhas.append([str(k)] + [f"{g[c]:.2f}".rstrip("0").rstrip(".") if c != "contagem" else str(int(g[c]))
                                  for c in colunas])
    larg = [max(len(l[i]) for l in linhas) for i in range(len(linhas[0]))]
    fmt = lambda l: "  ".join(c.ljust(larg[0]) if i == 0 else c.rjust(larg[i]) for i, c in enumerate(l))
    return "\n".join([fmt(linhas[0]), "  ".join("-" * w for w in larg)] + [fmt(l) for l in linhas[1:]])
