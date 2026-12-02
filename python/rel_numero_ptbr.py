"""Formatação e leitura de números no padrão pt-BR (1.234.567,89), moeda e percentual."""
from __future__ import annotations

from decimal import ROUND_HALF_UP, Decimal


def formatar_numero(valor: float | int | Decimal, casas: int = 2) -> str:
    if casas < 0:
        raise ValueError("casas deve ser >= 0")
    d = Decimal(str(valor)).quantize(Decimal(1).scaleb(-casas), rounding=ROUND_HALF_UP)
    sinal = "-" if d < 0 else ""
    inteiro, _, frac = f"{abs(d):f}".partition(".")
    grupos = []
    while len(inteiro) > 3:
        grupos.insert(0, inteiro[-3:])
        inteiro = inteiro[:-3]
    grupos.insert(0, inteiro)
    texto = ".".join(grupos)
    if casas:
        texto += "," + frac.ljust(casas, "0")
    return sinal + texto


def formatar_moeda(valor: float | int | Decimal, simbolo: str = "R$") -> str:
    texto = formatar_numero(valor, 2)
    if texto.startswith("-"):
        return f"-{simbolo} {texto[1:]}"
    return f"{simbolo} {texto}"


def formatar_percentual(fracao: float | int | Decimal, casas: int = 1) -> str:
    return formatar_numero(Decimal(str(fracao)) * 100, casas) + "%"


def ler_numero(texto: str) -> Decimal:
    t = texto.strip().replace("R$", "").replace("%", "").replace(" ", "")
    if not t:
        raise ValueError("texto vazio")
    t = t.replace(".", "").replace(",", ".")
    try:
        return Decimal(t)
    except Exception as e:
        raise ValueError(f"número inválido: {texto!r}") from e


def abreviar(valor: float | int, casas: int = 1) -> str:
    """1.500 -> '1,5 mil'; 2.300.000 -> '2,3 mi'; 4e9 -> '4 bi'."""
    absoluto = abs(valor)
    for limite, nome in ((10**12, "tri"), (10**9, "bi"), (10**6, "mi"), (10**3, "mil")):
        if absoluto >= limite:
            texto = formatar_numero(Decimal(str(valor)) / limite, casas)
            if "," in texto:
                texto = texto.rstrip("0").rstrip(",")
            return f"{texto} {nome}"
    return formatar_numero(valor, 0)
