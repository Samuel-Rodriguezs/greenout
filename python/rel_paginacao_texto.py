"""Quebra de texto em linhas (word wrap) e paginação com cabeçalho e rodapé numerado."""
from __future__ import annotations


def quebrar_linhas(texto: str, largura: int) -> list[str]:
    """Word wrap preservando parágrafos; palavras maiores que a largura são cortadas."""
    if largura < 1:
        raise ValueError("largura deve ser >= 1")
    saida: list[str] = []
    for paragrafo in texto.split("\n"):
        atual = ""
        for palavra in paragrafo.split():
            while len(palavra) > largura:
                if atual:
                    saida.append(atual)
                    atual = ""
                saida.append(palavra[:largura])
                palavra = palavra[largura:]
            if not atual:
                atual = palavra
            elif len(atual) + 1 + len(palavra) <= largura:
                atual += " " + palavra
            else:
                saida.append(atual)
                atual = palavra
        saida.append(atual)
    return saida


def paginar(linhas: list[str], linhas_por_pagina: int) -> list[list[str]]:
    if linhas_por_pagina < 1:
        raise ValueError("linhas_por_pagina deve ser >= 1")
    return [linhas[i:i + linhas_por_pagina] for i in range(0, len(linhas), linhas_por_pagina)]


def paginar_texto(texto: str, largura: int = 40, linhas_por_pagina: int = 10,
                  cabecalho: str = "") -> list[str]:
    """Cada página: cabeçalho (opcional), corpo e rodapé 'Página n/N' centralizado."""
    paginas = paginar(quebrar_linhas(texto, largura), linhas_por_pagina) or [[]]
    total = len(paginas)
    resultado = []
    for n, corpo in enumerate(paginas, 1):
        partes = []
        if cabecalho:
            partes += [cabecalho.center(largura).rstrip(), "-" * largura]
        partes += corpo
        partes += ["-" * largura, f"Página {n}/{total}".center(largura).rstrip()]
        resultado.append("\n".join(partes))
    return resultado
