// Traversals: focam vários alvos de uma vez (todos os elementos, filtrados, etc.).
// Um traversal é { toList(s), over(f, s) }.

export const traversal = (toList, over) => ({ toList, over });

/** Todos os elementos de um array. */
export const cada = traversal(
  (a) => [...a],
  (f, a) => a.map(f),
);

/** Apenas os elementos que satisfazem pred. */
export const filtrado = (pred) =>
  traversal(
    (a) => a.filter(pred),
    (f, a) => a.map((x) => (pred(x) ? f(x) : x)),
  );

/** Traversal sobre os valores de um objeto. */
export const valores = traversal(
  (o) => Object.values(o),
  (f, o) => Object.fromEntries(Object.entries(o).map(([k, v]) => [k, f(v)])),
);

/** Traversal que foca a propriedade `chave` de um objeto (0 ou 1 alvo). */
export const campo = (chave) =>
  traversal(
    (o) => (o !== null && typeof o === 'object' && chave in o ? [o[chave]] : []),
    (f, o) => (o !== null && typeof o === 'object' && chave in o ? { ...o, [chave]: f(o[chave]) } : o),
  );

/** Compõe traversals: externo depois interno. */
export const compoeT = (...ts) =>
  ts.reduce((ext, int) =>
    traversal(
      (s) => ext.toList(s).flatMap((x) => int.toList(x)),
      (f, s) => ext.over((x) => int.over(f, x), s),
    ),
  );

export const toList = (t, s) => t.toList(s);
export const overT = (t, f, s) => t.over(f, s);
export const setT = (t, valor, s) => t.over(() => valor, s);
export const soma = (t, s) => t.toList(s).reduce((a, b) => a + b, 0);
