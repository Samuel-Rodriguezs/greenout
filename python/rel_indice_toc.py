"""Sumário (TOC) a partir dos títulos de um documento Markdown, com âncoras estilo GitHub e numeração."""
from __future__ import annotations

import re
import unicodedata

_TITULO = re.compile(r"^(#{1,6})\s+(.+?)\s*#*\s*$")


def ancora(titulo: str) -> str:
    t = unicodedata.normalize("NFKD", titulo).encode("ascii", "ignore").decode().lower()
    t = re.sub(r"[^\w\s-]", "", t)
    return re.sub(r"\s+", "-", t.strip())


def extrair_titulos(markdown: str) -> list[tuple[int, str]]:
    """Ignora linhas dentro de blocos de código cercados por ```."""
    titulos = []
    em_codigo = False
    for linha in markdown.splitlines():
        if linha.lstrip().startswith("```"):
            em_codigo = not em_codigo
            continue
        if em_codigo:
            continue
        m = _TITULO.match(linha)
        if m:
            titulos.append((len(m.group(1)), m.group(2)))
    return titulos


def gerar_toc(markdown: str, numerar: bool = False, nivel_max: int = 6) -> str:
    titulos = [(n, t) for n, t in extrair_titulos(markdown) if n <= nivel_max]
    if not titulos:
        return ""
    base = min(n for n, _ in titulos)
    usadas: dict[str, int] = {}
    contadores = [0] * 7
    linhas = []
    for nivel, titulo in titulos:
        a = ancora(titulo)
        vezes = usadas.get(a, 0)
        usadas[a] = vezes + 1
        if vezes:
            a = f"{a}-{vezes}"
        contadores[nivel] += 1
        for i in range(nivel + 1, 7):
            contadores[i] = 0
        prefixo = ""
        if numerar:
            prefixo = ".".join(str(c) for c in contadores[base:nivel + 1] if c) + ". "
        linhas.append(f"{'  ' * (nivel - base)}- {prefixo}[{titulo}](#{a})")
    return "\n".join(linhas)
