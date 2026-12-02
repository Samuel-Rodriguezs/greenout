// Maybe: valor opcional sem null/undefined espalhado.

const Nada = Object.freeze({
  tag: 'Nada',
  map: () => Nada,
  chain: () => Nada,
  ap: () => Nada,
  filter: () => Nada,
  getOrElse: (padrao) => padrao,
  orElse: (outro) => (typeof outro === 'function' ? outro() : outro),
  fold: (aoNada) => aoNada(),
  isJust: false,
  isNada: true,
  toString: () => 'Nada',
});

export class Just {
  constructor(valor) {
    this.valor = valor;
    this.tag = 'Just';
    this.isJust = true;
    this.isNada = false;
    Object.freeze(this);
  }
  map(f) { return Maybe.of(f(this.valor)); }
  chain(f) { return f(this.valor); }
  ap(outro) { return outro.map(this.valor); }
  filter(pred) { return pred(this.valor) ? this : Nada; }
  getOrElse() { return this.valor; }
  orElse() { return this; }
  fold(_aoNada, aoJust) { return aoJust(this.valor); }
  toString() { return `Just(${JSON.stringify(this.valor)})`; }
}

export const Maybe = {
  just: (v) => new Just(v),
  nada: () => Nada,
  /** null/undefined viram Nada. */
  of: (v) => (v === null || v === undefined ? Nada : new Just(v)),
  isMaybe: (x) => x === Nada || x instanceof Just,
  /** Envolve uma função que pode lançar. */
  tente: (f) => {
    try { return Maybe.of(f()); } catch { return Nada; }
  },
  /** Lift de função binária sobre dois Maybe. */
  lift2: (f) => (a, b) => a.chain((x) => b.map((y) => f(x, y))),
};

export { Nada };

/** Busca segura em caminho de propriedades. */
export const propriedade = (obj, ...caminho) =>
  caminho.reduce((m, k) => m.chain((o) => Maybe.of(o[k])), Maybe.of(obj));
