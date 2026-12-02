// Monoides e foldMap: combinar valores com elemento neutro e operação associativa.

export const monoide = (vazio, concat) => ({ vazio, concat });

export const Soma = monoide(() => 0, (a, b) => a + b);
export const Produto = monoide(() => 1, (a, b) => a * b);
export const Tudo = monoide(() => true, (a, b) => a && b);
export const Algum = monoide(() => false, (a, b) => a || b);
export const Texto = monoide(() => '', (a, b) => a + b);
export const Lista = monoide(() => [], (a, b) => [...a, ...b]);
export const Max = monoide(() => -Infinity, (a, b) => (b > a ? b : a));
export const Min = monoide(() => Infinity, (a, b) => (b < a ? b : a));
export const Primeiro = monoide(() => undefined, (a, b) => (a !== undefined ? a : b));
export const Ultimo = monoide(() => undefined, (a, b) => (b !== undefined ? b : a));

/** Monoide de funções: compõe (f . g). */
export const Endo = monoide(() => (x) => x, (f, g) => (x) => f(g(x)));

/** Monoide de objetos: mescla com o monoide `m` nas chaves repetidas. */
export const Mapa = (m) =>
  monoide(
    () => ({}),
    (a, b) => {
      const r = { ...a };
      for (const [k, v] of Object.entries(b)) r[k] = k in r ? m.concat(r[k], v) : v;
      return r;
    },
  );

/** Produto de monoides: combina tuplas componente a componente. */
export const Tupla = (...ms) =>
  monoide(
    () => ms.map((m) => m.vazio()),
    (a, b) => ms.map((m, i) => m.concat(a[i], b[i])),
  );

export const mconcat = (m, lista) => lista.reduce(m.concat, m.vazio());
export const foldMap = (m, f, lista) => lista.reduce((acc, x) => m.concat(acc, f(x)), m.vazio());

/** Dual: inverte a ordem da combinação. */
export const dual = (m) => monoide(m.vazio, (a, b) => m.concat(b, a));
