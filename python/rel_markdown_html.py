"""Conversor de um subconjunto de Markdown para HTML: títulos, parágrafos, listas, código, negrito, itálico e links."""
from __future__ import annotations

import re
from html import escape


def _inline(texto: str) -> str:
    texto = escape(texto)
    codigos: list[str] = []

    def guardar(m: re.Match) -> str:
        codigos.append(f"<code>{m.group(1)}</code>")
        return f"\0{len(codigos) - 1}\0"

    texto = re.sub(r"`([^`]+)`", guardar, texto)
    texto = re.sub(r"\*\*(.+?)\*\*", r"<strong>\1</strong>", texto)
    texto = re.sub(r"\*(.+?)\*", r"<em>\1</em>", texto)
    texto = re.sub(r"\[([^\]]+)\]\(([^)\s]+)\)", r'<a href="\2">\1</a>', texto)
    return re.sub(r"\0(\d+)\0", lambda m: codigos[int(m.group(1))], texto)


def markdown_para_html(md: str) -> str:
    saida: list[str] = []
    paragrafo: list[str] = []
    lista: list[str] = []
    tipo_lista = ""
    codigo: list[str] | None = None

    def fechar_paragrafo() -> None:
        if paragrafo:
            saida.append("<p>" + _inline(" ".join(paragrafo)) + "</p>")
            paragrafo.clear()

    def fechar_lista() -> None:
        nonlocal tipo_lista
        if lista:
            itens = "".join(f"<li>{_inline(i)}</li>" for i in lista)
            saida.append(f"<{tipo_lista}>{itens}</{tipo_lista}>")
            lista.clear()
            tipo_lista = ""

    for linha in md.splitlines():
        if codigo is not None:
            if linha.startswith("```"):
                saida.append("<pre><code>" + escape("\n".join(codigo)) + "</code></pre>")
                codigo = None
            else:
                codigo.append(linha)
            continue
        if linha.startswith("```"):
            fechar_paragrafo()
            fechar_lista()
            codigo = []
            continue
        titulo = re.match(r"^(#{1,6})\s+(.+?)\s*$", linha)
        item = re.match(r"^\s*([-*]|\d+\.)\s+(.+)$", linha)
        if titulo:
            fechar_paragrafo()
            fechar_lista()
            n = len(titulo.group(1))
            saida.append(f"<h{n}>{_inline(titulo.group(2))}</h{n}>")
        elif item:
            fechar_paragrafo()
            tipo = "ol" if item.group(1)[0].isdigit() else "ul"
            if lista and tipo != tipo_lista:
                fechar_lista()
            tipo_lista = tipo
            lista.append(item.group(2))
        elif not linha.strip():
            fechar_paragrafo()
            fechar_lista()
        else:
            fechar_lista()
            paragrafo.append(linha.strip())
    if codigo is not None:
        raise ValueError("bloco de código não fechado")
    fechar_paragrafo()
    fechar_lista()
    return "\n".join(saida)
