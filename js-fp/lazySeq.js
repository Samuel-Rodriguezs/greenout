// Sequências preguiçosas (possivelmente infinitas) com operadores encadeáveis.

export class Seq {
  constructor(fabrica) {
    this.fabrica = fabrica; // () => iterador
    Object.freeze(this);
  }
  [Symbol.iterator]() { return this.fabrica(); }

  static de(iteravel) { return new Seq(function* () { yield* iteravel; }); }
  static gera(f) { return new Seq(function* () { for (let i = 0; ; i += 1) yield f(i); }); }
  static itera(f, inicio) {
    return new Seq(function* () { for (let x = inicio; ; x = f(x)) yield x; });
  }
  static intervalo(a, b = Infinity, passo = 1) {
    return new Seq(function* () { for (let x = a; passo > 0 ? x < b : x > b; x += passo) yield x; });
  }
  static repete(x) { return new Seq(function* () { for (;;) yield x; }); }

  map(f) { const s = this; return new Seq(function* () { for (const x of s) yield f(x); }); }
  filter(p) { const s = this; return new Seq(function* () { for (const x of s) if (p(x)) yield x; }); }
  take(n) {
    const s = this;
    return new Seq(function* () {
      if (n <= 0) return;
      let i = 0;
      for (const x of s) {
        yield x;
        if (++i >= n) return;
      }
    });
  }
  drop(n) {
    const s = this;
    return new Seq(function* () { let i = 0; for (const x of s) if (i++ >= n) yield x; });
  }
  takeWhile(p) { const s = this; return new Seq(function* () { for (const x of s) { if (!p(x)) return; yield x; } }); }
  flatMap(f) { const s = this; return new Seq(function* () { for (const x of s) yield* f(x); }); }
  zip(outra) {
    const s = this;
    return new Seq(function* () {
      const a = s[Symbol.iterator]();
      const b = outra[Symbol.iterator]();
      for (;;) {
        const x = a.next();
        const y = b.next();
        if (x.done || y.done) return;
        yield [x.value, y.value];
      }
    });
  }
  scan(f, ini) {
    const s = this;
    return new Seq(function* () { let acc = ini; yield acc; for (const x of s) { acc = f(acc, x); yield acc; } });
  }
  concat(outra) { const s = this; return new Seq(function* () { yield* s; yield* outra; }); }

  // Terminais
  toArray() { return [...this]; }
  reduce(f, ini) { let acc = ini; for (const x of this) acc = f(acc, x); return acc; }
  first(padrao) { for (const x of this) return x; return padrao; }
  find(p) { for (const x of this) if (p(x)) return x; return undefined; }
  some(p) { for (const x of this) if (p(x)) return true; return false; }
  every(p) { for (const x of this) if (!p(x)) return false; return true; }
}

export const primos = new Seq(function* () {
  const achados = [];
  for (let n = 2; ; n += 1) {
    if (achados.every((p) => p * p > n || n % p !== 0)) {
      achados.push(n);
      yield n;
    }
  }
});

export const fibonacciSeq = Seq.itera(([a, b]) => [b, a + b], [0, 1]).map(([a]) => a);
