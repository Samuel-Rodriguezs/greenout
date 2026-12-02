// traverse/sequence: aplica uma função com efeito (Maybe/Either) a cada item e inverte as camadas.
// lista de F<a> -> F<lista de a>, parando no primeiro Nada/Left.

import { Maybe, Nada } from './maybe.js';
import { Either } from './either.js';

export const traverseMaybe = (f, lista) => {
  const out = [];
  for (const x of lista) {
    const m = f(x);
    if (m === Nada) return Nada;
    out.push(m.valor);
  }
  return Maybe.just(out);
};

export const sequenceMaybe = (lista) => traverseMaybe((m) => m, lista);

export const traverseEither = (f, lista) => {
  const out = [];
  for (const x of lista) {
    const e = f(x);
    if (e.isLeft) return e;
    out.push(e.valor);
  }
  return Either.right(out);
};

export const sequenceEither = (lista) => traverseEither((e) => e, lista);

/** Traverse em objeto: valores com efeito Either -> Either de objeto. */
export const traverseObjeto = (f, obj) => {
  const out = {};
  for (const [k, v] of Object.entries(obj)) {
    const e = f(v, k);
    if (e.isLeft) return e;
    out[k] = e.valor;
  }
  return Either.right(out);
};

/** Traverse genérico para qualquer applicative com `of` e `ap`/`map`: via chain. */
export const traverseChain = (of, f, lista) =>
  lista.reduce(
    (acc, x) => acc.chain((xs) => f(x).map((y) => [...xs, y])),
    of([]),
  );
