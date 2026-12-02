import test from 'node:test';
import assert from 'node:assert/strict';
import { Zipper } from './zipper.js';

test('de começa no primeiro elemento', () => {
  const z = Zipper.de([1, 2, 3]);
  assert.equal(z.foco, 1);
  assert.equal(z.posicao, 0);
  assert.deepEqual(z.paraLista(), [1, 2, 3]);
  assert.throws(() => Zipper.de([]), RangeError);
});

test('navegação para direita e esquerda', () => {
  const z = Zipper.de(['a', 'b', 'c']);
  const b = z.direita();
  assert.equal(b.foco, 'b');
  assert.equal(b.posicao, 1);
  assert.equal(b.direita().foco, 'c');
  assert.equal(b.esquerda().foco, 'a');
  assert.deepEqual(b.paraLista(), ['a', 'b', 'c']);
});

test('limites devolvem null', () => {
  const z = Zipper.de([1]);
  assert.equal(z.direita(), null);
  assert.equal(z.esquerda(), null);
});

test('modifica e substitui não alteram o original', () => {
  const z = Zipper.de([1, 2, 3]).direita();
  const m = z.modifica((x) => x * 10);
  assert.deepEqual(m.paraLista(), [1, 20, 3]);
  assert.deepEqual(z.paraLista(), [1, 2, 3]);
  assert.deepEqual(z.substitui(9).paraLista(), [1, 9, 3]);
});

test('inserções preservam o foco', () => {
  const z = Zipper.de([1, 3]);
  const a = z.insereDireita(2);
  assert.equal(a.foco, 1);
  assert.deepEqual(a.paraLista(), [1, 2, 3]);
  const b = z.direita().insereEsquerda(2);
  assert.equal(b.foco, 3);
  assert.deepEqual(b.paraLista(), [1, 2, 3]);
  assert.deepEqual(z.direita().insereDireita(4).paraLista(), [1, 3, 4]);
});

test('remove escolhe vizinho e devolve null quando esvazia', () => {
  const z = Zipper.de([1, 2, 3]);
  assert.deepEqual(z.remove().paraLista(), [2, 3]);
  assert.equal(z.remove().foco, 2);
  const fim = z.fim();
  assert.equal(fim.foco, 3);
  assert.equal(fim.remove().foco, 2);
  assert.equal(Zipper.de([7]).remove(), null);
});

test('inicio e fim', () => {
  const z = Zipper.de([1, 2, 3, 4]).direita().direita();
  assert.equal(z.fim().foco, 4);
  assert.equal(z.inicio().foco, 1);
  assert.equal(z.inicio().posicao, 0);
});

test('edição estilo editor de texto', () => {
  let z = Zipper.de(['h', 'e', 'y']);
  z = z.direita().direita().insereDireita('!');
  assert.deepEqual(z.fim().paraLista(), ['h', 'e', 'y', '!']);
});

test('estrutura é imutável', () => {
  const z = Zipper.de([1, 2]);
  assert.throws(() => z.esq.push(1), TypeError);
  assert.throws(() => { z.foco = 5; }, TypeError);
});
