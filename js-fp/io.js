// IO: efeitos colaterais descritos como valores; só executam em `executar()`.

export class IO {
  constructor(efeito) {
    this.efeito = efeito;
    Object.freeze(this);
  }
  static of(valor) { return new IO(() => valor); }
  static de(efeito) { return new IO(efeito); }
  map(f) { return new IO(() => f(this.efeito())); }
  chain(f) { return new IO(() => f(this.efeito()).efeito()); }
  ap(outro) { return new IO(() => this.efeito()(outro.efeito())); }
  /** Descarta o resultado e roda `proximo` em seguida. */
  entao(proximo) { return this.chain(() => proximo); }
  executar() { return this.efeito(); }
}

/** Lista de IO -> IO de lista (executa em ordem). */
export const sequence = (ios) =>
  new IO(() => ios.map((io) => io.executar()));

/** Roda um IO n vezes. */
export const repetir = (n, io) =>
  new IO(() => {
    const out = [];
    for (let i = 0; i < n; i += 1) out.push(io.executar());
    return out;
  });

/** Executa `io` e, se lançar, usa `tratador(erro)` (que devolve IO). */
export const captura = (io, tratador) =>
  new IO(() => {
    try {
      return io.executar();
    } catch (e) {
      return tratador(e).executar();
    }
  });

/** Garante `limpeza` mesmo em caso de erro (como finally). */
export const finalmente = (io, limpeza) =>
  new IO(() => {
    try {
      return io.executar();
    } finally {
      limpeza.executar();
    }
  });
