import test from 'node:test';
import assert from 'node:assert/strict';
import { traverseMaybe, sequenceMaybe, traverseEither, sequenceEither, traverseObjeto, traverseChain } from './traverse.js';
import { Maybe, Nada } from './maybe.js';
import { Either } from './either.js';

const parseInteiro = (s) => (/^-?\d+$/.test(s) ? Maybe.just(Number(s)) : Nada);
const parseOuErro = (s) => (/^-?\d+$/.test(s) ? Either.right(Number(s)) : Either.left(`inválido: ${s}`));

test('traverseMaybe: todos válidos', () => {
  assert.deepEqual(traverseMaybe(parseInteiro, ['1', '2', '-3']).valor, [1, 2, -3]);
});

test('traverseMaybe: um inválido derruba tudo', () => {
  assert.equal(traverseMaybe(parseInteiro, ['1', 'x', '3']), Nada);
});

test('lista vazia', () => {
  assert.deepEqual(traverseMaybe(parseInteiro, []).valor, []);
  assert.deepEqual(traverseEither(parseOuErro, []).valor, []);
});

test('sequenceMaybe', () => {
  assert.deepEqual(sequenceMaybe([Maybe.just(1), Maybe.just(2)]).valor, [1, 2]);
  assert.equal(sequenceMaybe([Maybe.just(1), Nada]), Nada);
});

test('traverseEither devolve o primeiro erro', () => {
  assert.deepEqual(traverseEither(parseOuErro, ['10', '20']).valor, [10, 20]);
  const r = traverseEither(parseOuErro, ['10', 'a', 'b']);
  assert.ok(r.isLeft);
  assert.equal(r.valor, 'inválido: a');
});

test('traverse para no primeiro erro (curto-circuito)', () => {
  let chamadas = 0;
  traverseEither((s) => { chamadas += 1; return parseOuErro(s); }, ['a', '1', '2']);
  assert.equal(chamadas, 1);
});

test('sequenceEither', () => {
  assert.deepEqual(sequenceEither([Either.right(1), Either.right(2)]).valor, [1, 2]);
  assert.equal(sequenceEither([Either.right(1), Either.left('e')]).valor, 'e');
});

test('traverseObjeto passa a chave ao callback', () => {
  const r = traverseObjeto((v, k) => (v > 0 ? Either.right(v * 2) : Either.left(`${k} negativo`)), { a: 1, b: 2 });
  assert.deepEqual(r.valor, { a: 2, b: 4 });
  const e = traverseObjeto((v, k) => (v > 0 ? Either.right(v) : Either.left(`${k} negativo`)), { a: 1, b: -2 });
  assert.equal(e.valor, 'b negativo');
});

test('traverseChain funciona com qualquer mônada com of/chain/map', () => {
  assert.deepEqual(traverseChain(Maybe.just, parseInteiro, ['4', '5']).valor, [4, 5]);
  assert.equal(traverseChain(Maybe.just, parseInteiro, ['4', 'z']), Nada);
  assert.deepEqual(traverseChain(Either.right, parseOuErro, ['7']).valor, [7]);
});
