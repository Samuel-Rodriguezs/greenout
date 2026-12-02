// Either: resultado com erro tipado (Left = falha, Right = sucesso).

class Left {
  constructor(valor) { this.valor = valor; this.tag = 'Left'; Object.freeze(this); }
  get isLeft() { return true; }
  get isRight() { return false; }
  map() { return this; }
  mapLeft(f) { return new Left(f(this.valor)); }
  chain() { return this; }
  ap() { return this; }
  getOrElse(padrao) { return padrao; }
  orElse(f) { return f(this.valor); }
  fold(aoLeft) { return aoLeft(this.valor); }
  swap() { return new Right(this.valor); }
  toString() { return `Left(${JSON.stringify(this.valor)})`; }
}

class Right {
  constructor(valor) { this.valor = valor; this.tag = 'Right'; Object.freeze(this); }
  get isLeft() { return false; }
  get isRight() { return true; }
  map(f) { return new Right(f(this.valor)); }
  mapLeft() { return this; }
  chain(f) { return f(this.valor); }
  ap(outro) { return outro.map(this.valor); }
  getOrElse() { return this.valor; }
  orElse() { return this; }
  fold(_aoLeft, aoRight) { return aoRight(this.valor); }
  swap() { return new Left(this.valor); }
  toString() { return `Right(${JSON.stringify(this.valor)})`; }
}

export const Either = {
  left: (v) => new Left(v),
  right: (v) => new Right(v),
  isEither: (x) => x instanceof Left || x instanceof Right,
  /** Executa f; exceção vira Left(erro). */
  tente: (f) => {
    try { return new Right(f()); } catch (e) { return new Left(e); }
  },
  deNullable: (v, erro) => (v === null || v === undefined ? new Left(erro) : new Right(v)),
  /** Lista de Either -> Either de lista (primeiro Left vence). */
  sequence: (lista) => {
    const out = [];
    for (const e of lista) {
      if (e.isLeft) return e;
      out.push(e.valor);
    }
    return new Right(out);
  },
  /** Separa uma lista de Either em { lefts, rights }. */
  particiona: (lista) => ({
    lefts: lista.filter((e) => e.isLeft).map((e) => e.valor),
    rights: lista.filter((e) => e.isRight).map((e) => e.valor),
  }),
};
