"""Diagramação em colunas: distribui um texto em N colunas lado a lado, como num jornal."""
from __future__ import annotations

from rel_paginacao_texto import quebrar_linhas


def colunas_texto(texto: str, n_colunas: int, largura_coluna: int, espaco: int = 3,
                  separador: str = "") -> str:
    """Preenche a primeira coluna até a altura necessária, depois a segunda, etc."""
    if n_colunas < 1:
        raise ValueError("n_colunas deve ser >= 1")
    if espaco < 0:
        raise ValueError("espaco deve ser >= 0")
    linhas = quebrar_linhas(texto, largura_coluna)
    if not linhas:
        return ""
    altura = -(-len(linhas) // n_colunas)
    colunas = [linhas[i * altura:(i + 1) * altura] for i in range(n_colunas)]
    colunas = [c + [""] * (altura - len(c)) for c in colunas]
    meio = " " * espaco
    juncao = f"{meio}{separador}{meio}" if separador else meio
    saida = []
    for r in range(altura):
        saida.append(juncao.join(c[r].ljust(largura_coluna) for c in colunas).rstrip())
    return "\n".join(saida)
