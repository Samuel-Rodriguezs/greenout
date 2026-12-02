"""Relatório de diferenças entre dois textos, linha a linha, via maior subsequência comum (LCS)."""
from __future__ import annotations


def diff_linhas(a: list[str], b: list[str]) -> list[tuple[str, str]]:
    """Lista de (marca, linha) com marca ' ' (igual), '-' (removida) ou '+' (adicionada)."""
    n, m = len(a), len(b)
    lcs = [[0] * (m + 1) for _ in range(n + 1)]
    for i in range(n - 1, -1, -1):
        for j in range(m - 1, -1, -1):
            lcs[i][j] = lcs[i + 1][j + 1] + 1 if a[i] == b[j] else max(lcs[i + 1][j], lcs[i][j + 1])
    saida: list[tuple[str, str]] = []
    i = j = 0
    while i < n and j < m:
        if a[i] == b[j]:
            saida.append((" ", a[i]))
            i += 1
            j += 1
        elif lcs[i + 1][j] >= lcs[i][j + 1]:
            saida.append(("-", a[i]))
            i += 1
        else:
            saida.append(("+", b[j]))
            j += 1
    saida += [("-", x) for x in a[i:]]
    saida += [("+", x) for x in b[j:]]
    return saida


def relatorio_diff(antes: str, depois: str, contexto: int = 1) -> str:
    """Mostra só as linhas alteradas com `contexto` linhas ao redor; '...' marca trechos omitidos."""
    if contexto < 0:
        raise ValueError("contexto deve ser >= 0")
    d = diff_linhas(antes.splitlines(), depois.splitlines())
    if all(marca == " " for marca, _ in d):
        return "(sem diferenças)"
    mostrar = [False] * len(d)
    for i, (marca, _) in enumerate(d):
        if marca != " ":
            for k in range(max(0, i - contexto), min(len(d), i + contexto + 1)):
                mostrar[k] = True
    saida = []
    omitiu = False
    for i, (marca, linha) in enumerate(d):
        if mostrar[i]:
            saida.append(f"{marca} {linha}")
            omitiu = False
        elif not omitiu:
            saida.append("...")
            omitiu = True
    return "\n".join(saida)


def estatisticas(antes: str, depois: str) -> dict[str, int]:
    d = diff_linhas(antes.splitlines(), depois.splitlines())
    return {
        "adicionadas": sum(1 for m, _ in d if m == "+"),
        "removidas": sum(1 for m, _ in d if m == "-"),
        "iguais": sum(1 for m, _ in d if m == " "),
    }
