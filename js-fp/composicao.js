// Composição de funções: pipe, compose, curry, flip, partial.

export const pipe = (...fns) => (x) => fns.reduce((acc, f) => f(acc), x);
export const compose = (...fns) => (x) => fns.reduceRight((acc, f) => f(acc), x);

export function curry(fn, aridade = fn.length) {
  const acumula = (args) => (...novos) => {
    const todos = [...args, ...novos];
    return todos.length >= aridade ? fn(...todos) : acumula(todos);
  };
  return acumula([]);
}

export const flip = (fn) => (a, b, ...resto) => fn(b, a, ...resto);
export const partial = (fn, ...fixos) => (...resto) => fn(...fixos, ...resto);
export const identidade = (x) => x;
export const constante = (x) => () => x;
export const tap = (efeito) => (x) => {
  efeito(x);
  return x;
};
