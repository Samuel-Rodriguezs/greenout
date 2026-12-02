// Reader: computação que depende de um ambiente (injeção de dependência funcional).

export class Reader {
  constructor(run) {
    this.run = run;
    Object.freeze(this);
  }
  static of(valor) { return new Reader(() => valor); }
  /** Lê o ambiente inteiro. */
  static ask() { return new Reader((env) => env); }
  /** Lê parte do ambiente. */
  static asks(f) { return new Reader(f); }
  map(f) { return new Reader((env) => f(this.run(env))); }
  chain(f) { return new Reader((env) => f(this.run(env)).run(env)); }
  ap(outro) { return new Reader((env) => this.run(env)(outro.run(env))); }
  /** Executa com ambiente modificado (escopo local). */
  local(f) { return new Reader((env) => this.run(f(env))); }
}

/** Sequência de Readers -> Reader de lista. */
export const sequence = (readers) =>
  new Reader((env) => readers.map((r) => r.run(env)));

/** Roda um Reader com o ambiente dado. */
export const rodar = (reader, env) => reader.run(env);
