import test from 'node:test';
import assert from 'node:assert/strict';
import {
  Soma, Produto, Tudo, Algum, Texto, Lista, Max, Min, Primeiro, Ultimo, Endo, Mapa, Tupla,
  mconcat, foldMap, dual,
} from './monoid.js';

test('monoides numéricos e booleanos', () => {
  assert.equal(mconcat(Soma, [1, 2, 3]), 6);
  assert.equal(mconcat(Produto, [2, 3, 4]), 24);
  assert.equal(mconcat(Tudo, [true, false]), false);
  assert.equal(mconcat(Algum, [false, true]), true);
  assert.equal(mconcat(Tudo, []), true);
});

test('vazio é neutro', () => {
  for (const [m, x] of [[Soma, 5], [Texto, 'a'], [Lista, [1]], [Max, 3], [Min, 3]]) {
    assert.deepEqual(m.concat(m.vazio(), x), x);
    assert.deepEqual(m.concat(x, m.vazio()), x);
  }
});

test('associatividade', () => {
  const [a, b, c] = ['x', 'y', 'z'];
  assert.equal(Texto.concat(Texto.concat(a, b), c), Texto.concat(a, Texto.concat(b, c)));
});

test('max, min, primeiro, último', () => {
  assert.equal(mconcat(Max, [3, 9, 2]), 9);
  assert.equal(mconcat(Min, [3, 9, 2]), 2);
  assert.equal(mconcat(Max, []), -Infinity);
  assert.equal(mconcat(Primeiro, [undefined, 'a', 'b']), 'a');
  assert.equal(mconcat(Ultimo, ['a', 'b', undefined]), 'b');
});

test('foldMap mapeia e combina', () => {
  assert.equal(foldMap(Soma, (s) => s.length, ['ab', 'cde']), 5);
  assert.deepEqual(foldMap(Lista, (x) => [x, x], [1, 2]), [1, 1, 2, 2]);
});

test('Endo compõe funções', () => {
  const f = mconcat(Endo, [(x) => x + 1, (x) => x * 2]);
  assert.equal(f(5), 11); // (5*2)+1
  assert.equal(mconcat(Endo, [])(7), 7);
});

test('dual inverte a ordem', () => {
  assert.equal(mconcat(Texto, ['a', 'b']), 'ab');
  assert.equal(mconcat(dual(Texto), ['a', 'b']), 'ba');
});

test('Mapa combina chaves repetidas com o monoide interno', () => {
  const contagem = foldMap(Mapa(Soma), (p) => ({ [p]: 1 }), ['a', 'b', 'a', 'a']);
  assert.deepEqual(contagem, { a: 3, b: 1 });
});

test('Tupla calcula várias agregações numa passada', () => {
  const m = Tupla(Soma, Max, Min);
  assert.deepEqual(foldMap(m, (x) => [x, x, x], [4, 1, 7]), [12, 7, 1]);
});
