import test from 'node:test';
import assert from 'node:assert/strict';
import { pipe, compose, curry, flip, partial, identidade, constante, tap } from './composicao.js';

const inc = (x) => x + 1;
const dobra = (x) => x * 2;

test('pipe aplica da esquerda para a direita', () => {
  assert.equal(pipe(inc, dobra)(3), 8);
});

test('compose aplica da direita para a esquerda', () => {
  assert.equal(compose(inc, dobra)(3), 7);
});

test('pipe e compose sem funções devolvem o valor', () => {
  assert.equal(pipe()(5), 5);
  assert.equal(compose()(5), 5);
});

test('curry aceita argumentos parciais e em bloco', () => {
  const soma3 = curry((a, b, c) => a + b + c);
  assert.equal(soma3(1)(2)(3), 6);
  assert.equal(soma3(1, 2)(3), 6);
  assert.equal(soma3(1)(2, 3), 6);
  assert.equal(soma3(1, 2, 3), 6);
});

test('curry com aridade explícita', () => {
  const f = curry((...xs) => xs.length, 2);
  assert.equal(f(1)(2), 2);
});

test('flip inverte os dois primeiros argumentos', () => {
  assert.equal(flip((a, b) => a - b)(1, 10), 9);
});

test('partial fixa argumentos iniciais', () => {
  assert.equal(partial((a, b, c) => `${a}${b}${c}`, 'x', 'y')('z'), 'xyz');
});

test('identidade, constante e tap', () => {
  assert.equal(identidade(7), 7);
  assert.equal(constante(4)(99), 4);
  const visto = [];
  assert.equal(tap((x) => visto.push(x))(3), 3);
  assert.deepEqual(visto, [3]);
});
