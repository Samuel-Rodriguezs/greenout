"""Motor de templates: {{ var.caminho | filtro }}, {% for x in lista %}...{% endfor %} e {% if x %}...{% endif %}."""
from __future__ import annotations

import re
from typing import Any, Callable

FILTROS: dict[str, Callable[[Any], Any]] = {
    "upper": lambda v: str(v).upper(),
    "lower": lambda v: str(v).lower(),
    "title": lambda v: str(v).title(),
    "len": len,
    "strip": lambda v: str(v).strip(),
}

_TOKEN = re.compile(r"(\{\{.*?\}\}|\{%.*?%\})", re.S)


def _resolver(nome: str, ctx: dict) -> Any:
    atual: Any = ctx
    for parte in nome.split("."):
        if isinstance(atual, dict) and parte in atual:
            atual = atual[parte]
        elif isinstance(atual, (list, tuple)) and parte.lstrip("-").isdigit():
            atual = atual[int(parte)]
        elif hasattr(atual, parte):
            atual = getattr(atual, parte)
        else:
            raise KeyError(f"variável indefinida: {nome}")
    return atual


def _avaliar(expr: str, ctx: dict) -> Any:
    partes = [p.strip() for p in expr.split("|")]
    valor = _resolver(partes[0], ctx)
    for f in partes[1:]:
        if f not in FILTROS:
            raise ValueError(f"filtro desconhecido: {f}")
        valor = FILTROS[f](valor)
    return valor


def _parse(tokens: list[str], i: int, fim: tuple[str, ...]) -> tuple[list, int, str]:
    nos: list = []
    while i < len(tokens):
        t = tokens[i]
        if t.startswith("{{"):
            nos.append(("var", t[2:-2].strip()))
        elif t.startswith("{%"):
            cmd = t[2:-2].strip()
            palavra = cmd.split()[0] if cmd else ""
            if palavra in fim:
                return nos, i, palavra
            if palavra == "for":
                m = re.fullmatch(r"for\s+(\w+)\s+in\s+(.+)", cmd)
                if not m:
                    raise ValueError(f"for inválido: {cmd}")
                corpo, i, _ = _parse(tokens, i + 1, ("endfor",))
                nos.append(("for", m.group(1), m.group(2).strip(), corpo))
            elif palavra == "if":
                cond = cmd[2:].strip()
                if not cond:
                    raise ValueError("if sem condição")
                corpo, i, fechou = _parse(tokens, i + 1, ("else", "endif"))
                senao: list = []
                if fechou == "else":
                    senao, i, _ = _parse(tokens, i + 1, ("endif",))
                nos.append(("if", cond, corpo, senao))
            else:
                raise ValueError(f"comando desconhecido: {cmd}")
        elif t:
            nos.append(("txt", t))
        i += 1
    if fim:
        raise ValueError(f"bloco não fechado, esperado {fim[-1]}")
    return nos, i, ""


def _exec(nos: list, ctx: dict) -> str:
    saida = []
    for no in nos:
        if no[0] == "txt":
            saida.append(no[1])
        elif no[0] == "var":
            saida.append(str(_avaliar(no[1], ctx)))
        elif no[0] == "for":
            for item in _avaliar(no[2], ctx):
                saida.append(_exec(no[3], {**ctx, no[1]: item}))
        else:
            negar = no[1].startswith("not ")
            v = bool(_avaliar(no[1][4:].strip() if negar else no[1], ctx))
            saida.append(_exec(no[2] if v != negar else no[3], ctx))
    return "".join(saida)


def renderizar(modelo: str, contexto: dict) -> str:
    tokens = _TOKEN.split(modelo)
    nos, _, _ = _parse(tokens, 0, ())
    return _exec(nos, contexto)
