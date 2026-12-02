import test from 'node:test';
import assert from 'node:assert/strict';
import {
  cataLista, cataArvore, anaLista, anaArvore, hilo, tamanho, altura, folhas, emOrdemPre, mostra, mergeSort,
} from './catamorfismo.js';

const no = (valor, ...filhos) => ({ valor, filhos });
const arvore = no(1, no(2, no(4), no(5)), no(3));

test('cataLista: soma, comprimento e reconstrução', () => {
  assert.equal(cataLista(0, (x, acc) => x + acc)([1, 2, 3]), 6);
  assert.equal(cataLista(0, (_, acc) => 1 + acc)(['a', 'b']), 2);
  assert.deepEqual(cataLista([], (x, acc) => [x, ...acc])([1, 2, 3]), [1, 2, 3]);
  assert.equal(cataLista('', (x, acc) => acc + x)(['a', 'b', 'c']), 'cba');
});

test('cataArvore: tamanho, altura, folhas, pré-ordem', () => {
  assert.equal(tamanho(arvore), 5);
  assert.equal(altura(arvore), 3);
  assert.deepEqual(folhas(arvore), [4, 5, 3]);
  assert.deepEqual(emOrdemPre(arvore), [1, 2, 4, 5, 3]);
  assert.equal(mostra(arvore), '1(2(4 5) 3)');
});

test('cataArvore com álgebra própria: soma dos valores', () => {
  assert.equal(cataArvore((v, fs) => v + fs.reduce((a, b) => a + b, 0))(arvore), 15);
});

test('anaLista: contagem regressiva e collatz', () => {
  assert.deepEqual(anaLista((n) => (n === 0 ? null : [n, n - 1]), 3), [3, 2, 1]);
  const collatz = (n) => (n === 1 ? null : [n, n % 2 ? 3 * n + 1 : n / 2]);
  assert.deepEqual(anaLista(collatz, 6), [6, 3, 10, 5, 16, 8, 4, 2]);
  assert.deepEqual(anaLista(() => null, 0), []);
});

test('anaArvore: árvore binária de profundidade n', () => {
  const t = anaArvore(([prof, id]) => [id, prof === 0 ? [] : [[prof - 1, id * 2], [prof - 1, id * 2 + 1]]])([2, 1]);
  assert.deepEqual(emOrdemPre(t), [1, 2, 4, 5, 3, 6, 7]);
  assert.equal(tamanho(t), 7);
});

test('cata . ana = hilo: fatorial por produto de uma lista descendente', () => {
  const fat = hilo(
    (n) => [n, n > 1 ? [n - 1] : []],
    (v, fs) => v * (fs[0] ?? 1),
  );
  assert.equal(fat(5), 120);
  assert.equal(fat(1), 1);
});

test('mergeSort via hilomorfismo', () => {
  assert.deepEqual(mergeSort([5, 2, 9, 1, 5, 6, 0]), [0, 1, 2, 5, 5, 6, 9]);
  assert.deepEqual(mergeSort([]), []);
  assert.deepEqual(mergeSort([3]), [3]);
  assert.deepEqual(mergeSort([2, 1]), [1, 2]);
});
