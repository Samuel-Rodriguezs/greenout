// Trampolim: recursão em cauda sem estourar a pilha.
// Uma função devolve um valor final ou um `salto(() => ...)` para continuar.

const SALTO = Symbol('salto');

export const salto = (thunk) => ({ [SALTO]: true, thunk });
const ehSalto = (x) => x !== null && typeof x === 'object' && x[SALTO] === true;

/** Executa até obter um valor que não seja salto. */
export function trampolim(fn) {
  return (...args) => {
    let r = fn(...args);
    while (ehSalto(r)) r = r.thunk();
    return r;
  };
}

export const soma = trampolim(function s(n, acc = 0) {
  return n === 0 ? acc : salto(() => s(n - 1, acc + n));
});

export const fatorial = trampolim(function f(n, acc = 1n) {
  return n <= 1 ? acc : salto(() => f(n - 1, acc * BigInt(n)));
});

function ehPar(n) {
  return n === 0 ? true : salto(() => ehImpar(n - 1));
}
function ehImpar(n) {
  return n === 0 ? false : salto(() => ehPar(n - 1));
}
export const par = trampolim(ehPar);
export const impar = (n) => !par(n);

export const mdc = trampolim(function g(a, b) {
  return b === 0 ? Math.abs(a) : salto(() => g(b, a % b));
});
