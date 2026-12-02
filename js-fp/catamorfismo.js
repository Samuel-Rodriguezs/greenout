// Catamorfismos (folds) e anamorfismos (unfolds) sobre listas e árvores, por esquemas de recursão.

/** Fold de lista: cata(vazio, cons). */
export const cataLista = (vazio, cons) => (lista) => lista.reduceRight((acc, x) => cons(x, acc), vazio);

/** Árvore: { valor, filhos: [] }. Fold: f(valor, resultadosDosFilhos). */
export const cataArvore = (f) => {
  const rec = (no) => f(no.valor, no.filhos.map(rec));
  return rec;
};

/** Unfold de lista: dado semente, f devolve null (fim) ou [elemento, próximaSemente]. */
export function anaLista(f, semente) {
  const out = [];
  for (let r = f(semente); r !== null; r = f(r[1])) out.push(r[0]);
  return out;
}

/** Unfold de árvore: f(semente) -> [valor, sementesFilhos]. */
export const anaArvore = (f) => {
  const rec = (s) => {
    const [valor, filhos] = f(s);
    return { valor, filhos: filhos.map(rec) };
  };
  return rec;
};

/** Hilomorfismo: constrói com ana e consome com cata, sem expor a estrutura. */
export const hilo = (f, g) => (s) => cataArvore(g)(anaArvore(f)(s));

// Algumas álgebras prontas
export const tamanho = cataArvore((_, filhos) => 1 + filhos.reduce((a, b) => a + b, 0));
export const altura = cataArvore((_, filhos) => 1 + Math.max(0, ...filhos));
export const folhas = cataArvore((v, filhos) => (filhos.length === 0 ? [v] : filhos.flat()));
export const emOrdemPre = cataArvore((v, filhos) => [v, ...filhos.flat()]);
export const mostra = cataArvore((v, filhos) => (filhos.length ? `${v}(${filhos.join(' ')})` : String(v)));

/** Merge sort: ana divide a lista ao meio, cata mescla as metades ordenadas. */
export const mergeSort = (lista) =>
  hilo(
    (xs) => (xs.length <= 1 ? [xs, []] : [null, [xs.slice(0, xs.length >> 1), xs.slice(xs.length >> 1)]]),
    (xs, [esq, dir]) => (xs === null ? mescla(esq, dir) : xs),
  )(lista);

function mescla(a, b) {
  const out = [];
  let i = 0;
  let j = 0;
  while (i < a.length && j < b.length) out.push(a[i] <= b[j] ? a[i++] : b[j++]);
  return out.concat(a.slice(i), b.slice(j));
}
