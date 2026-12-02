import test from 'node:test';
import assert from 'node:assert/strict';
import { Either } from './either.js';

const { left, right } = Either;

test('map age só em Right', () => {
  assert.equal(right(2).map((x) => x + 1).valor, 3);
  assert.equal(left('e').map((x) => x + 1).valor, 'e');
  assert.ok(left('e').map((x) => x).isLeft);
});

test('mapLeft age só em Left', () => {
  assert.equal(left('e').mapLeft((s) => s.toUpperCase()).valor, 'E');
  assert.equal(right(1).mapLeft(() => 'x').valor, 1);
});

test('chain interrompe no primeiro erro', () => {
  const positivo = (x) => (x > 0 ? right(x) : left('não positivo'));
  const par = (x) => (x % 2 === 0 ? right(x) : left('ímpar'));
  assert.equal(right(4).chain(positivo).chain(par).valor, 4);
  assert.equal(right(3).chain(positivo).chain(par).valor, 'ímpar');
  assert.equal(right(-2).chain(positivo).chain(par).valor, 'não positivo');
});

test('fold, getOrElse, orElse', () => {
  assert.equal(left('a').fold((e) => `erro ${e}`, (v) => v), 'erro a');
  assert.equal(right(5).fold(() => 0, (v) => v * 2), 10);
  assert.equal(left('a').getOrElse(7), 7);
  assert.equal(right(1).getOrElse(7), 1);
  assert.equal(left('a').orElse((e) => right(e + 'b')).valor, 'ab');
  assert.equal(right(1).orElse(() => right(2)).valor, 1);
});

test('ap aplica função em Right', () => {
  assert.equal(right((x) => x * 2).ap(right(4)).valor, 8);
  assert.equal(left('f').ap(right(4)).valor, 'f');
});

test('swap troca os lados', () => {
  assert.ok(right(1).swap().isLeft);
  assert.ok(left(1).swap().isRight);
});

test('tente captura exceção como Left', () => {
  assert.equal(Either.tente(() => JSON.parse('[1]')).valor[0], 1);
  const r = Either.tente(() => JSON.parse('{'));
  assert.ok(r.isLeft);
  assert.ok(r.valor instanceof SyntaxError);
});

test('deNullable', () => {
  assert.equal(Either.deNullable(0, 'x').valor, 0);
  assert.equal(Either.deNullable(null, 'faltou').valor, 'faltou');
});

test('sequence e particiona', () => {
  assert.deepEqual(Either.sequence([right(1), right(2)]).valor, [1, 2]);
  assert.equal(Either.sequence([right(1), left('a'), left('b')]).valor, 'a');
  assert.deepEqual(Either.particiona([right(1), left('a'), right(2)]), { lefts: ['a'], rights: [1, 2] });
});

test('toString e isEither', () => {
  assert.equal(String(right(1)), 'Right(1)');
  assert.equal(String(left('x')), 'Left("x")');
  assert.ok(Either.isEither(left(1)));
  assert.ok(!Either.isEither({}));
});
