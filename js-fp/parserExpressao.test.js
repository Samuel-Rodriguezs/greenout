import test from 'node:test';
import assert from 'node:assert/strict';
import { analisa, avalia, calcula } from './parserExpressao.js';

test('números e precedência', () => {
  assert.equal(calcula('42'), 42);
  assert.equal(calcula('1 + 2 * 3'), 7);
  assert.equal(calcula('(1 + 2) * 3'), 9);
  assert.equal(calcula('2.5 * 4'), 10);
});

test('associatividade à esquerda de - e /', () => {
  assert.equal(calcula('10 - 3 - 2'), 5);
  assert.equal(calcula('100 / 10 / 5'), 2);
});

test('potência é associativa à direita', () => {
  assert.equal(calcula('2 ^ 3 ^ 2'), 512);
  assert.equal(calcula('(2 ^ 3) ^ 2'), 64);
});

test('menos unário', () => {
  assert.equal(calcula('-5 + 2'), -3);
  assert.equal(calcula('--5'), 5);
  assert.equal(calcula('3 * -2'), -6);
});

test('funções', () => {
  assert.equal(calcula('sqrt(16) + abs(-3)'), 7);
  assert.equal(calcula('max(1, 9, 4)'), 9);
  assert.equal(calcula('min(2 * 3, 5)'), 5);
});

test('AST de uma soma simples', () => {
  const r = analisa('1+2');
  assert.deepEqual(r.valor, { tipo: 'bin', op: '+', esq: { tipo: 'num', valor: 1 }, dir: { tipo: 'num', valor: 2 } });
  assert.equal(avalia(r.valor), 3);
});

test('erros de sintaxe trazem a posição', () => {
  const r = analisa('1 + * 2');
  assert.equal(r.ok, false);
  assert.match(r.erro, /posição/);
  assert.throws(() => calcula('(1 + 2'), SyntaxError);
  assert.throws(() => calcula(''), SyntaxError);
});

test('erros de avaliação', () => {
  assert.throws(() => calcula('1 / 0'), RangeError);
  assert.throws(() => calcula('foo(1)'), /desconhecida/);
});

test('espaços livres', () => {
  assert.equal(calcula('  ( 1+2 )*  3 '), 9);
});
