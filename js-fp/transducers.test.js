import test from 'node:test';
import assert from 'node:assert/strict';
import {
  mapT, filterT, takeT, dropT, takeWhileT, flatMapT, dedupeT, compoeT, transduz, paraArray, paraSoma,
} from './transducers.js';

test('map e filter compostos', () => {
  const xf = compoeT(filterT((x) => x % 2 === 1), mapT((x) => x * 10));
  assert.deepEqual(paraArray(xf, [1, 2, 3, 4, 5]), [10, 30, 50]);
});

test('ordem: o primeiro transducer atua primeiro', () => {
  const a = compoeT(mapT((x) => x + 1), filterT((x) => x > 2));
  const b = compoeT(filterT((x) => x > 2), mapT((x) => x + 1));
  assert.deepEqual(paraArray(a, [1, 2, 3]), [3, 4]);
  assert.deepEqual(paraArray(b, [1, 2, 3]), [4]);
});

test('take para cedo, mesmo com iterável infinito', () => {
  function* naturais() { let i = 0; while (true) yield i++; }
  assert.deepEqual(paraArray(compoeT(mapT((x) => x * x), takeT(5)), naturais()), [0, 1, 4, 9, 16]);
});

test('take(0) devolve vazio', () => {
  assert.deepEqual(paraArray(takeT(0), [1, 2]), []);
});

test('drop e takeWhile', () => {
  assert.deepEqual(paraArray(dropT(2), [1, 2, 3, 4]), [3, 4]);
  assert.deepEqual(paraArray(takeWhileT((x) => x < 3), [1, 2, 3, 1]), [1, 2]);
});

test('flatMap achata e respeita take', () => {
  assert.deepEqual(paraArray(flatMapT((x) => [x, x]), [1, 2]), [1, 1, 2, 2]);
  assert.deepEqual(paraArray(compoeT(flatMapT((x) => [x, x]), takeT(3)), [1, 2, 3]), [1, 1, 2]);
});

test('dedupe remove repetições consecutivas', () => {
  assert.deepEqual(paraArray(dedupeT(), [1, 1, 2, 2, 1, 1, 3]), [1, 2, 1, 3]);
  assert.deepEqual(paraArray(dedupeT(), [NaN, NaN]), [NaN]);
});

test('transduz com reducers diferentes', () => {
  const xf = compoeT(filterT((x) => x > 1), mapT((x) => x * 2));
  assert.equal(paraSoma(xf, [1, 2, 3]), 10);
  assert.equal(transduz(xf, (s, x) => s + String(x), '', [1, 2, 3]), '46');
});

test('transducers são reutilizáveis (estado não vaza)', () => {
  const xf = takeT(2);
  assert.deepEqual(paraArray(xf, [1, 2, 3]), [1, 2]);
  assert.deepEqual(paraArray(xf, [4, 5, 6]), [4, 5]);
});

test('uma única passada: efeitos ocorrem uma vez por item', () => {
  const visto = [];
  const xf = compoeT(mapT((x) => { visto.push(`m${x}`); return x; }), filterT((x) => { visto.push(`f${x}`); return true; }));
  paraArray(xf, [1, 2]);
  assert.deepEqual(visto, ['m1', 'f1', 'm2', 'f2']);
});
