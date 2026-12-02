// Parser combinators. Um parser é (entrada, pos) -> { ok: true, valor, pos } | { ok: false, pos, esperado }.

const ok = (valor, pos) => ({ ok: true, valor, pos });
const falha = (pos, esperado) => ({ ok: false, pos, esperado });

export const parser = (fn) => fn;

export const caractere = (c) => (s, i) => (s[i] === c ? ok(c, i + 1) : falha(i, `'${c}'`));

export const satisfaz = (pred, descricao = 'caractere') => (s, i) =>
  i < s.length && pred(s[i]) ? ok(s[i], i + 1) : falha(i, descricao);

export const texto = (t) => (s, i) => (s.startsWith(t, i) ? ok(t, i + t.length) : falha(i, `"${t}"`));

export const regex = (re, descricao = String(re)) => {
  const r = new RegExp(re.source, 'y');
  return (s, i) => {
    r.lastIndex = i;
    const m = r.exec(s);
    return m ? ok(m[0], i + m[0].length) : falha(i, descricao);
  };
};

export const eof = (s, i) => (i === s.length ? ok(null, i) : falha(i, 'fim da entrada'));

export const mapP = (p, f) => (s, i) => {
  const r = p(s, i);
  return r.ok ? ok(f(r.valor), r.pos) : r;
};

export const seq = (...ps) => (s, i) => {
  const valores = [];
  let pos = i;
  for (const p of ps) {
    const r = p(s, pos);
    if (!r.ok) return r;
    valores.push(r.valor);
    pos = r.pos;
  }
  return ok(valores, pos);
};

/** Tenta em ordem; em falha total, reporta a que foi mais longe. */
export const alt = (...ps) => (s, i) => {
  let pior = null;
  for (const p of ps) {
    const r = p(s, i);
    if (r.ok) return r;
    if (!pior || r.pos > pior.pos) pior = r;
  }
  return pior;
};

export const muitos = (p) => (s, i) => {
  const valores = [];
  let pos = i;
  for (;;) {
    const r = p(s, pos);
    if (!r.ok || r.pos === pos) break;
    valores.push(r.valor);
    pos = r.pos;
  }
  return ok(valores, pos);
};

export const muitos1 = (p) => (s, i) => {
  const r = muitos(p)(s, i);
  return r.valor.length === 0 ? falha(i, 'ao menos um') : r;
};

export const opcional = (p, padrao = null) => (s, i) => {
  const r = p(s, i);
  return r.ok ? r : ok(padrao, i);
};

export const sepPor = (p, sep) => (s, i) => {
  const primeiro = p(s, i);
  if (!primeiro.ok) return ok([], i);
  const resto = muitos(mapP(seq(sep, p), ([, v]) => v))(s, primeiro.pos);
  return ok([primeiro.valor, ...resto.valor], resto.pos);
};

export const entre = (abre, p, fecha) => mapP(seq(abre, p, fecha), ([, v]) => v);
export const ignoraEsq = (a, b) => mapP(seq(a, b), ([, v]) => v);
export const ignoraDir = (a, b) => mapP(seq(a, b), ([v]) => v);

/** Parser preguiçoso para gramáticas recursivas. */
export const lazy = (f) => {
  let p;
  return (s, i) => (p ??= f())(s, i);
};

/** Consome espaços; `token(p)` ignora espaços antes de `p`. */
export const espacos = regex(/\s*/, 'espaços');
export const token = (p) => ignoraEsq(espacos, p);

/** Executa o parser exigindo consumir toda a entrada. */
export function parse(p, entrada) {
  const r = ignoraDir(p, seq(espacos, eof))(entrada, 0);
  if (r.ok) return { ok: true, valor: r.valor };
  return { ok: false, pos: r.pos, erro: `esperado ${r.esperado} na posição ${r.pos}` };
}
