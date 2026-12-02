// Lentes imutáveis no estilo getter/setter: view, set, over, composição.

export const lens = (get, set) => ({ get, set });

/** Lente para propriedade de objeto (copia, não muta). */
export const prop = (chave) =>
  lens(
    (o) => o?.[chave],
    (valor, o) => ({ ...o, [chave]: valor }),
  );

/** Lente para índice de array. */
export const indice = (i) =>
  lens(
    (a) => a?.[i],
    (valor, a) => {
      const copia = [...a];
      copia[i] = valor;
      return copia;
    },
  );

export const view = (l, alvo) => l.get(alvo);
export const set = (l, valor, alvo) => l.set(valor, alvo);
export const over = (l, f, alvo) => l.set(f(l.get(alvo)), alvo);

/** Compõe lentes: a primeira foca o mais externo. */
export const compoe = (...lentes) =>
  lentes.reduce((ext, int) =>
    lens(
      (o) => int.get(ext.get(o)),
      (v, o) => ext.set(int.set(v, ext.get(o)), o),
    ),
  );

/** Atalho: caminho de chaves/índices numéricos. */
export const caminho = (...chaves) =>
  compoe(...chaves.map((k) => (typeof k === 'number' ? indice(k) : prop(k))));
