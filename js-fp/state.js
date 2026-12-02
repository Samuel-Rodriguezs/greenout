// State: computação com estado encadeado de forma pura. run(s) -> [valor, novoEstado].

export class State {
  constructor(run) {
    this.run = run;
    Object.freeze(this);
  }
  static of(valor) { return new State((s) => [valor, s]); }
  static get() { return new State((s) => [s, s]); }
  static put(novo) { return new State(() => [undefined, novo]); }
  static modify(f) { return new State((s) => [undefined, f(s)]); }
  static gets(f) { return new State((s) => [f(s), s]); }
  map(f) {
    return new State((s) => {
      const [a, s2] = this.run(s);
      return [f(a), s2];
    });
  }
  chain(f) {
    return new State((s) => {
      const [a, s2] = this.run(s);
      return f(a).run(s2);
    });
  }
  evalState(s) { return this.run(s)[0]; }
  execState(s) { return this.run(s)[1]; }
}

/** Executa uma lista de States em ordem e coleta os valores. */
export const sequence = (states) =>
  states.reduce(
    (acc, st) => acc.chain((xs) => st.map((x) => [...xs, x])),
    State.of([]),
  );

export const mapM = (f, lista) => sequence(lista.map(f));

/** Repete um State n vezes. */
export const repetir = (n, st) => sequence(Array.from({ length: n }, () => st));

/** Gerador pseudoaleatório puro (LCG) usando State. */
export const proximoAleatorio = new State((seed) => {
  const novo = (seed * 1664525 + 1013904223) >>> 0;
  return [novo / 2 ** 32, novo];
});
