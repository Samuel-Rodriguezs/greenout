// Validation: como Either, mas acumula todos os erros (applicative).

export class Valido {
  constructor(valor) { this.valor = valor; this.isValido = true; Object.freeze(this); }
  map(f) { return new Valido(f(this.valor)); }
  ap(outro) {
    // this contém a função
    return outro.isValido ? new Valido(this.valor(outro.valor)) : outro;
  }
  fold(_aoErro, aoValido) { return aoValido(this.valor); }
  get erros() { return []; }
}

export class Invalido {
  constructor(erros) { this.erros = Object.freeze([...erros]); this.isValido = false; Object.freeze(this); }
  map() { return this; }
  ap(outro) {
    return new Invalido(outro.isValido ? this.erros : [...this.erros, ...outro.erros]);
  }
  fold(aoErro) { return aoErro(this.erros); }
}

export const Validation = {
  valido: (v) => new Valido(v),
  invalido: (...erros) => new Invalido(erros),
  /** Combina validações independentes acumulando erros. */
  todos: (f, ...vs) => vs.reduce((acc, v) => acc.ap(v), new Valido(curriedN(f, vs.length))),
};

function curriedN(f, n) {
  const acumula = (args) => (x) => {
    const todos = [...args, x];
    return todos.length === n ? f(...todos) : acumula(todos);
  };
  return n === 0 ? f() : acumula([]);
}

/** Cria uma regra: pred(valor) ? valido : invalido(msg). */
export const regra = (pred, msg) => (v) => (pred(v) ? new Valido(v) : new Invalido([msg]));

/** Aplica várias regras ao mesmo valor, acumulando mensagens. */
export const todasRegras = (...regras) => (v) => {
  const erros = regras.map((r) => r(v)).flatMap((r) => r.erros);
  return erros.length === 0 ? new Valido(v) : new Invalido(erros);
};

/** Valida um objeto campo a campo. */
export const validaObjeto = (esquema) => (obj) => {
  const erros = [];
  for (const [campo, r] of Object.entries(esquema)) {
    for (const e of r(obj[campo]).erros) erros.push(`${campo}: ${e}`);
  }
  return erros.length === 0 ? new Valido(obj) : new Invalido(erros);
};
