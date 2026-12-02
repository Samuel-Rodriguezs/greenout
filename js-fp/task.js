// Task: computação assíncrona preguiçosa (só roda em `executar`), com Either no resultado.
// executar() devolve Promise<{ ok: true, valor } | { ok: false, erro }> e nunca rejeita.

export class Task {
  constructor(computa) {
    this.computa = computa; // () => Promise<valor>
    Object.freeze(this);
  }
  static of(valor) { return new Task(async () => valor); }
  static rejeita(erro) { return new Task(async () => { throw erro; }); }
  static de(fn) { return new Task(async () => fn()); }

  map(f) { return new Task(async () => f(await this.computa())); }
  chain(f) { return new Task(async () => f(await this.computa()).computa()); }
  mapErro(f) {
    return new Task(async () => {
      try { return await this.computa(); } catch (e) { throw f(e); }
    });
  }
  /** Recupera de erro com outra Task. */
  recupera(f) {
    return new Task(async () => {
      try { return await this.computa(); } catch (e) { return f(e).computa(); }
    });
  }
  /** Tenta de novo até `vezes` tentativas totais. */
  tentar(vezes) {
    return new Task(async () => {
      let ultimo;
      for (let i = 0; i < vezes; i += 1) {
        try { return await this.computa(); } catch (e) { ultimo = e; }
      }
      throw ultimo;
    });
  }
  /** Falha com `Error('timeout')` se passar de `ms`. */
  timeout(ms) {
    return new Task(() =>
      new Promise((resolve, reject) => {
        const t = setTimeout(() => reject(new Error('timeout')), ms);
        this.computa().then(
          (v) => { clearTimeout(t); resolve(v); },
          (e) => { clearTimeout(t); reject(e); },
        );
      }),
    );
  }
  async executar() {
    try { return { ok: true, valor: await this.computa() }; } catch (erro) { return { ok: false, erro }; }
  }
}

/** Executa em paralelo; falha no primeiro erro. */
export const todas = (tasks) => new Task(() => Promise.all(tasks.map((t) => t.computa())));

/** Executa em ordem, uma após a outra. */
export const emSerie = (tasks) =>
  new Task(async () => {
    const out = [];
    for (const t of tasks) out.push(await t.computa());
    return out;
  });
