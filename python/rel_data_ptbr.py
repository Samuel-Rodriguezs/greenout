"""Formatação de datas em pt-BR sem depender de locale: 'terça-feira, 5 de março de 2024'."""
from __future__ import annotations

from datetime import date, datetime

MESES = ["janeiro", "fevereiro", "março", "abril", "maio", "junho", "julho", "agosto",
         "setembro", "outubro", "novembro", "dezembro"]
DIAS = ["segunda-feira", "terça-feira", "quarta-feira", "quinta-feira", "sexta-feira", "sábado", "domingo"]


def data_curta(d: date) -> str:
    return f"{d.day:02d}/{d.month:02d}/{d.year:04d}"


def data_extenso(d: date, com_dia_semana: bool = True) -> str:
    texto = f"{d.day} de {MESES[d.month - 1]} de {d.year}"
    return f"{DIAS[d.weekday()]}, {texto}" if com_dia_semana else texto


def mes_ano(d: date) -> str:
    return f"{MESES[d.month - 1].capitalize()}/{d.year}"


def ler_data(texto: str) -> date:
    """Aceita 'dd/mm/aaaa' e 'aaaa-mm-dd'."""
    texto = texto.strip()
    for formato in ("%d/%m/%Y", "%Y-%m-%d"):
        try:
            return datetime.strptime(texto, formato).date()
        except ValueError:
            continue
    raise ValueError(f"data inválida: {texto!r}")


def formatar(d: date | datetime, padrao: str) -> str:
    """Tokens: dd, mm, aaaa, aa, mes (nome), Mes (capitalizado), dia (da semana), HH, MM, SS."""
    saida = padrao
    trocas = [
        ("aaaa", f"{d.year:04d}"), ("dd", f"{d.day:02d}"), ("Mes", MESES[d.month - 1].capitalize()),
        ("mes", MESES[d.month - 1]), ("dia", DIAS[d.weekday()]), ("aa", f"{d.year % 100:02d}"),
    ]
    if isinstance(d, datetime):
        trocas += [("HH", f"{d.hour:02d}"), ("SS", f"{d.second:02d}"), ("MM", f"{d.minute:02d}")]
    # troca por marcadores para evitar que o resultado seja reprocessado
    for i, (token, _) in enumerate(trocas):
        saida = saida.replace(token, f"\0{i}\0")
    saida = saida.replace("mm", f"{d.month:02d}")
    for i, (_, valor) in enumerate(trocas):
        saida = saida.replace(f"\0{i}\0", valor)
    return saida
