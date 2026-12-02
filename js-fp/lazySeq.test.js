import test from 'node:test';
import assert from 'node:assert/strict';
import { Seq, primos, fibonacciSeq } from './lazySeq.js';

test('nada é calculado até consumir', () => {
  let chamadas = 0;
  const s = Seq.intervalo(0).map((x) => { chamadas += 1; return x * 2; }).filter((x) => x % 4 === 0);
  assert.equal(chamadas, 0);
  assert.deepEqual(s.take(3).toArray(), [0, 4, 8]);
  assert.equal(chamadas, 5);
});

test('sequências infinitas com take', () => {
  assert.deepEqual(Seq.itera((x) => x * 2, 1).take(5).toArray(), [1, 2, 4, 8, 16]);
  assert.deepEqual(Seq.gera((i) => i * i).take(4).toArray(), [0, 1, 4, 9]);
  assert.deepEqual(Seq.repete('x').take(3).toArray(), ['x', 'x', 'x']);
});

test('intervalo finito e com passo negativo', () => {
  assert.deepEqual(Seq.intervalo(0, 5).toArray(), [0, 1, 2, 3, 4]);
  assert.deepEqual(Seq.intervalo(5, 0, -2).toArray(), [5, 3, 1]);
});

test('take(0) e drop', () => {
  assert.deepEqual(Seq.intervalo(0).take(0).toArray(), []);
  assert.deepEqual(Seq.intervalo(0).drop(3).take(2).toArray(), [3, 4]);
});

test('takeWhile, flatMap, concat', () => {
  assert.deepEqual(Seq.intervalo(1).takeWhile((x) => x < 4).toArray(), [1, 2, 3]);
  assert.deepEqual(Seq.de([1, 2]).flatMap((x) => [x, x * 10]).toArray(), [1, 10, 2, 20]);
  assert.deepEqual(Seq.de([1]).concat([2, 3]).toArray(), [1, 2, 3]);
});

test('zip para no mais curto; scan', () => {
  assert.deepEqual(Seq.de([1, 2, 3]).zip(Seq.intervalo(10)).toArray(), [[1, 10], [2, 11], [3, 12]]);
  assert.deepEqual(Seq.de([1, 2, 3]).scan((a, x) => a + x, 0).toArray(), [0, 1, 3, 6]);
});

test('terminais com curto-circuito em infinitas', () => {
  const nat = Seq.intervalo(0);
  assert.equal(nat.find((x) => x > 100), 101);
  assert.equal(nat.some((x) => x === 7), true);
  assert.equal(nat.every((x) => x < 10), false);
  assert.equal(nat.first(), 0);
  assert.equal(Seq.de([]).first('vazio'), 'vazio');
  assert.equal(Seq.de([1, 2, 3]).reduce((a, b) => a + b, 0), 6);
});

test('pode ser iterada várias vezes', () => {
  const s = Seq.intervalo(0, 3).map((x) => x + 1);
  assert.deepEqual([...s], [1, 2, 3]);
  assert.deepEqual([...s], [1, 2, 3]);
});

test('primos e fibonacci', () => {
  assert.deepEqual(primos.take(10).toArray(), [2, 3, 5, 7, 11, 13, 17, 19, 23, 29]);
  assert.deepEqual(fibonacciSeq.take(10).toArray(), [0, 1, 1, 2, 3, 5, 8, 13, 21, 34]);
});
