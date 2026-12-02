// Writer: computação que acumula um log (monoide) junto com o valor.

export const monoideLista = { vazio: () => [], concat: (a, b) => [...a, ...b] };
export const monoideTexto = { vazio: () => '', concat: (a, b) => a + b };
export const monoideSoma = { vazio: () => 0, concat: (a, b) => a + b };

export class Writer {
  constructor(valor, log, monoide = monoideLista) {
    this.valor = valor;
    this.log = log;
    this.monoide = monoide;
    Object.freeze(this);
  }
  static of(valor, monoide = monoideLista) { return new Writer(valor, monoide.vazio(), monoide); }
  /** Registra uma entrada sem valor útil. */
  static tell(entrada, monoide = monoideLista) { return new Writer(undefined, entrada, monoide); }
  map(f) { return new Writer(f(this.valor), this.log, this.monoide); }
  chain(f) {
    const w = f(this.valor);
    return new Writer(w.valor, this.monoide.concat(this.log, w.log), this.monoide);
  }
  ap(outro) {
    return new Writer(this.valor(outro.valor), this.monoide.concat(this.log, outro.log), this.monoide);
  }
  /** [valor, log] */
  run() { return [this.valor, this.log]; }
}

/** Atalho: valor com uma mensagem de log (monoide de lista). */
export const comLog = (valor, msg) => new Writer(valor, [msg], monoideLista);
