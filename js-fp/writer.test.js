import test from 'node:test';
import assert from 'node:assert/strict';
import { Writer, comLog, monoideTexto, monoideSoma } from './writer.js';

test('of começa com log vazio', () => {
  assert.deepEqual(Writer.of(3).run(), [3, []]);
});

test('chain concatena logs em ordem', () => {
  const dobra = (x) => comLog(x * 2, `dobrou ${x}`);
  const inc = (x) => comLog(x + 1, `incrementou ${x}`);
  const [v, log] = comLog(5, 'início').chain(dobra).chain(inc).run();
  assert.equal(v, 11);
  assert.deepEqual(log, ['início', 'dobrou 5', 'incrementou 10']);
});

test('map não altera o log', () => {
  assert.deepEqual(comLog(2, 'a').map((x) => x * 5).run(), [10, ['a']]);
});

test('tell registra sem valor', () => {
  const [v, log] = Writer.tell(['x']).chain(() => Writer.of(1)).run();
  assert.equal(v, 1);
  assert.deepEqual(log, ['x']);
});

test('fatorial com rastro de chamadas', () => {
  const fat = (n) =>
    n <= 1
      ? comLog(1, 'fat(1) = 1')
      : fat(n - 1).chain((r) => comLog(n * r, `fat(${n}) = ${n * r}`));
  const [v, log] = fat(4).run();
  assert.equal(v, 24);
  assert.deepEqual(log, ['fat(1) = 1', 'fat(2) = 2', 'fat(3) = 6', 'fat(4) = 24']);
});

test('monoide de texto', () => {
  const w = Writer.tell('a', monoideTexto).chain(() => Writer.tell('b', monoideTexto)).chain(() => Writer.of(0, monoideTexto));
  assert.deepEqual(w.run(), [0, 'ab']);
});

test('monoide de soma conta operações', () => {
  const passo = (x) => new Writer(x + 1, 1, monoideSoma);
  const [v, ops] = passo(0).chain(passo).chain(passo).run();
  assert.equal(v, 3);
  assert.equal(ops, 3);
});

test('ap combina valor e logs', () => {
  const f = comLog((x) => x + 1, 'f');
  const x = comLog(1, 'x');
  assert.deepEqual(f.ap(x).run(), [2, ['f', 'x']]);
});

test('lei de identidade à esquerda', () => {
  const f = (x) => comLog(x + 1, 'f');
  assert.deepEqual(Writer.of(1).chain(f).run(), f(1).run());
});
