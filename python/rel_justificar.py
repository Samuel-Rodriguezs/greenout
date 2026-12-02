"""Justificação de texto: alinha à esquerda, direita, centro ou justificado (distribuindo espaços)."""
from __future__ import annotations


def justificar_linha(palavras: list[str], largura: int) -> str:
    """Distribui espaços entre as palavras; os extras vão para os primeiros intervalos."""
    if not palavras:
        return " " * largura
    if len(palavras) == 1:
        return palavras[0].ljust(largura)
    total = largura - sum(len(p) for p in palavras)
    if total < len(palavras) - 1:
        raise ValueError("linha não cabe na largura")
    lacunas = len(palavras) - 1
    base, extra = divmod(total, lacunas)
    partes = []
    for i, p in enumerate(palavras[:-1]):
        partes.append(p + " " * (base + (1 if i < extra else 0)))
    partes.append(palavras[-1])
    return "".join(partes)


def _agrupar(texto: str, largura: int) -> list[list[str]]:
    linhas: list[list[str]] = []
    atual: list[str] = []
    tam = 0
    for palavra in texto.split():
        if len(palavra) > largura:
            raise ValueError(f"palavra maior que a largura: {palavra!r}")
        if atual and tam + len(atual) + len(palavra) > largura:
            linhas.append(atual)
            atual, tam = [], 0
        atual.append(palavra)
        tam += len(palavra)
    if atual:
        linhas.append(atual)
    return linhas


def alinhar(texto: str, largura: int, modo: str = "justificado") -> str:
    if largura < 1:
        raise ValueError("largura deve ser >= 1")
    if modo not in ("esq", "dir", "centro", "justificado"):
        raise ValueError(f"modo inválido: {modo}")
    linhas = _agrupar(texto, largura)
    saida = []
    for i, palavras in enumerate(linhas):
        simples = " ".join(palavras)
        if modo == "esq":
            saida.append(simples)
        elif modo == "dir":
            saida.append(simples.rjust(largura))
        elif modo == "centro":
            saida.append(simples.center(largura).rstrip())
        elif i == len(linhas) - 1:
            saida.append(simples)  # última linha não é esticada
        else:
            saida.append(justificar_linha(palavras, largura))
    return "\n".join(saida)
