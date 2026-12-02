"""Gráfico de barras horizontais em ASCII, proporcional ao maior valor."""
from __future__ import annotations

from typing import Mapping


def barras_ascii(dados: Mapping[str, float], largura: int = 30, char: str = "#",
                 mostrar_valor: bool = True) -> str:
    if largura < 1:
        raise ValueError("largura deve ser >= 1")
    if len(char) != 1:
        raise ValueError("char deve ter um caractere")
    if not dados:
        return ""
    if any(v < 0 for v in dados.values()):
        raise ValueError("valores negativos não suportados")
    maximo = max(dados.values())
    rotulo = max(len(str(k)) for k in dados)
    linhas = []
    for k, v in dados.items():
        n = round(v / maximo * largura) if maximo else 0
        if v > 0 and n == 0:
            n = 1
        barra = char * n
        linha = f"{str(k).ljust(rotulo)} | {barra.ljust(largura)}"
        if mostrar_valor:
            linha += f" {v:g}"
        linhas.append(linha.rstrip())
    return "\n".join(linhas)
