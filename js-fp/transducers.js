// Transducers: transformações componíveis de redução, sem listas intermediárias.
// Um transducer recebe um reducer e devolve outro reducer.

const REDUZIDO = Symbol('reduzido');
export const reduzido = (v) => ({ [REDUZIDO]: true, valor: v });
const ehReduzido = (x) => x !== null && typeof x === 'object' && x[REDUZIDO] === true;

export const mapT = (f) => (rf) => (acc, x) => rf(acc, f(x));
export const filterT = (pred) => (rf) => (acc, x) => (pred(x) ? rf(acc, x) : acc);

export const takeT = (n) => (rf) => {
  let vistos = 0;
  return (acc, x) => {
    if (vistos >= n) return reduzido(acc);
    vistos += 1;
    const r = rf(acc, x);
    if (vistos >= n && !ehReduzido(r)) return reduzido(r);
    return r;
  };
};

export const dropT = (n) => (rf) => {
  let vistos = 0;
  return (acc, x) => (vistos++ < n ? acc : rf(acc, x));
};

export const takeWhileT = (pred) => (rf) => (acc, x) => (pred(x) ? rf(acc, x) : reduzido(acc));

export const flatMapT = (f) => (rf) => (acc, x) => {
  let r = acc;
  for (const y of f(x)) {
    r = rf(r, y);
    if (ehReduzido(r)) return r;
  }
  return r;
};

export const dedupeT = () => (rf) => {
  let primeiro = true;
  let anterior;
  return (acc, x) => {
    if (!primeiro && Object.is(anterior, x)) return acc;
    primeiro = false;
    anterior = x;
    return rf(acc, x);
  };
};

/** Compõe transducers: o primeiro da lista processa o item primeiro. */
export const compoeT = (...ts) => (rf) => ts.reduceRight((acc, t) => t(acc), rf);

/** Reduz iterável com transducer, respeitando parada antecipada. */
export function transduz(xf, rf, init, iteravel) {
  const f = xf(rf);
  let acc = init;
  for (const x of iteravel) {
    acc = f(acc, x);
    if (ehReduzido(acc)) return acc.valor;
  }
  return acc;
}

export const paraArray = (xf, iteravel) =>
  transduz(xf, (a, x) => { a.push(x); return a; }, [], iteravel);

export const paraSoma = (xf, iteravel) => transduz(xf, (a, x) => a + x, 0, iteravel);
