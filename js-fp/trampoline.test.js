import test from 'node:test';
import assert from 'node:assert/strict';
import { salto, trampolim, soma, fatorial, par, impar, mdc } from './trampoline.js';

test('soma 1..n com n enorme não estoura a pilha', () => {
  assert.equal(soma(1_000_000), 500000500000);
});

test('a recursão ingênua estouraria a pilha', () => {
  const ingenua = (n) => (n === 0 ? 0 : n + ingenua(n - 1));
  assert.throws(() => ingenua(1_000_000), RangeError);
});

test('fatorial com BigInt', () => {
  assert.equal(fatorial(1), 1n);
  assert.equal(fatorial(20), 2432902008176640000n);
  assert.equal(fatorial(25), 15511210043330985984000000n);
});

test('recursão mútua par/ímpar', () => {
  assert.equal(par(10), true);
  assert.equal(par(7), false);
  assert.equal(impar(7), true);
  assert.equal(par(200_000), true);
});

test('mdc', () => {
  assert.equal(mdc(48, 18), 6);
  assert.equal(mdc(-12, 8), 4);
  assert.equal(mdc(7, 0), 7);
});

test('trampolim aceita função própria', () => {
  const contagem = trampolim(function c(n, acc = []) {
    return n === 0 ? acc : salto(() => c(n - 1, [...acc, n]));
  });
  assert.deepEqual(contagem(3), [3, 2, 1]);
});

test('valores que parecem objetos não são confundidos com salto', () => {
  const f = trampolim(() => ({ thunk: () => 1 }));
  assert.equal(typeof f().thunk, 'function');
});
