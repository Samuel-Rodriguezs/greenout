"""Números por extenso em português do Brasil (até 999.999.999) e valores em reais por extenso."""
from __future__ import annotations

from decimal import ROUND_HALF_UP, Decimal

UNIDADES = ["zero", "um", "dois", "três", "quatro", "cinco", "seis", "sete", "oito", "nove",
            "dez", "onze", "doze", "treze", "quatorze", "quinze", "dezesseis", "dezessete",
            "dezoito", "dezenove"]
DEZENAS = ["", "", "vinte", "trinta", "quarenta", "cinquenta", "sessenta", "setenta", "oitenta", "noventa"]
CENTENAS = ["", "cento", "duzentos", "trezentos", "quatrocentos", "quinhentos", "seiscentos",
            "setecentos", "oitocentos", "novecentos"]


def _ate_999(n: int) -> str:
    if n == 100:
        return "cem"
    c, resto = divmod(n, 100)
    partes = []
    if c:
        partes.append(CENTENAS[c])
    if resto:
        if resto < 20:
            partes.append(UNIDADES[resto])
        else:
            d, u = divmod(resto, 10)
            partes.append(DEZENAS[d] + (f" e {UNIDADES[u]}" if u else ""))
    return " e ".join(partes)


def extenso(n: int) -> str:
    if not isinstance(n, int):
        raise TypeError("n deve ser inteiro")
    if abs(n) > 999_999_999:
        raise ValueError("fora do intervalo suportado")
    if n < 0:
        return "menos " + extenso(-n)
    if n == 0:
        return "zero"
    milhoes, resto = divmod(n, 1_000_000)
    milhares, unidades = divmod(resto, 1000)
    grupos: list[tuple[int, str]] = []
    if milhoes:
        grupos.append((milhoes, "um milhão" if milhoes == 1 else f"{_ate_999(milhoes)} milhões"))
    if milhares:
        grupos.append((milhares, "mil" if milhares == 1 else f"{_ate_999(milhares)} mil"))
    if unidades:
        grupos.append((unidades, _ate_999(unidades)))
    texto = grupos[0][1]
    for valor, parte in grupos[1:]:
        texto += (" e " if valor < 100 or valor % 100 == 0 else ", ") + parte
    return texto


def reais_extenso(valor: Decimal | float | str) -> str:
    d = Decimal(str(valor)).quantize(Decimal("0.01"), rounding=ROUND_HALF_UP)
    if d < 0:
        return "menos " + reais_extenso(-d)
    reais, centavos = divmod(int(d * 100), 100)
    partes = []
    if reais:
        if reais % 1_000_000 == 0 and reais >= 1_000_000:
            nome = "de reais"
        else:
            nome = "real" if reais == 1 else "reais"
        partes.append(f"{extenso(reais)} {nome}")
    if centavos:
        partes.append(f"{extenso(centavos)} {'centavo' if centavos == 1 else 'centavos'}")
    return " e ".join(partes) if partes else "zero reais"
