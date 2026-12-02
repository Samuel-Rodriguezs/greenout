"""Gráfico de linha em ASCII: uma coluna por ponto, eixo Y rotulado com mínimo e máximo."""
from __future__ import annotations

from typing import Sequence


def linha_ascii(valores: Sequence[float], altura: int = 8, marca: str = "*") -> str:
    if altura < 2:
        raise ValueError("altura deve ser >= 2")
    if len(marca) != 1:
        raise ValueError("marca deve ter um caractere")
    if not valores:
        return ""
    lo, hi = min(valores), max(valores)
    intervalo = hi - lo

    def linha_de(v: float) -> int:
        if intervalo == 0:
            return altura // 2
        return round((v - lo) / intervalo * (altura - 1))

    grade = [[" "] * len(valores) for _ in range(altura)]
    for x, v in enumerate(valores):
        grade[linha_de(v)][x] = marca
    rotulos = {altura - 1: f"{hi:g}", 0: f"{lo:g}"}
    larg = max(len(r) for r in rotulos.values())
    saida = []
    for y in range(altura - 1, -1, -1):
        rot = rotulos.get(y, "").rjust(larg)
        saida.append(f"{rot} |{''.join(grade[y])}".rstrip())
    saida.append(" " * larg + " +" + "-" * len(valores))
    return "\n".join(saida)
