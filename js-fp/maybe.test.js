import test from 'node:test';
import assert from 'node:assert/strict';
import { Maybe, Nada, Just, propriedade } from './maybe.js';

test('of trata null e undefined como Nada, mas mantém 0 e ""', () => {
  assert.equal(Maybe.of(null), Nada);
  assert.equal(Maybe.of(undefined), Nada);
  assert.equal(Maybe.of(0).valor, 0);
  assert.equal(Maybe.of('').valor, '');
});

test('map transforma e colapsa para Nada', () => {
  assert.equal(Maybe.just(2).map((x) => x * 3).valor, 6);
  assert.equal(Maybe.just(2).map(() => null), Nada);
  assert.equal(Nada.map((x) => x + 1), Nada);
});

test('chain encadeia', () => {
  const raiz = (x) => (x >= 0 ? Maybe.just(Math.sqrt(x)) : Nada);
  assert.equal(Maybe.just(16).chain(raiz).valor, 4);
  assert.equal(Maybe.just(-1).chain(raiz), Nada);
});

test('getOrElse e orElse', () => {
  assert.equal(Nada.getOrElse(9), 9);
  assert.equal(Maybe.just(1).getOrElse(9), 1);
  assert.equal(Nada.orElse(() => Maybe.just(5)).valor, 5);
  assert.equal(Maybe.just(1).orElse(Maybe.just(5)).valor, 1);
});

test('filter', () => {
  assert.equal(Maybe.just(4).filter((x) => x > 3).valor, 4);
  assert.equal(Maybe.just(2).filter((x) => x > 3), Nada);
});

test('ap e lift2', () => {
  const soma = Maybe.lift2((a, b) => a + b);
  assert.equal(soma(Maybe.just(1), Maybe.just(2)).valor, 3);
  assert.equal(soma(Maybe.just(1), Nada), Nada);
  assert.equal(Maybe.just((x) => x + 1).ap(Maybe.just(1)).valor, 2);
});

test('fold e toString', () => {
  assert.equal(Nada.fold(() => 'vazio', (v) => v), 'vazio');
  assert.equal(Maybe.just(3).fold(() => 'vazio', (v) => v * 2), 6);
  assert.equal(String(Maybe.just('a')), 'Just("a")');
  assert.equal(String(Nada), 'Nada');
});

test('tente captura exceções', () => {
  assert.equal(Maybe.tente(() => JSON.parse('{"a":1}')).valor.a, 1);
  assert.equal(Maybe.tente(() => JSON.parse('{')), Nada);
});

test('propriedade navega com segurança', () => {
  const o = { a: { b: { c: 7 } } };
  assert.equal(propriedade(o, 'a', 'b', 'c').valor, 7);
  assert.equal(propriedade(o, 'a', 'x', 'c'), Nada);
  assert.ok(Maybe.isMaybe(new Just(1)));
});
