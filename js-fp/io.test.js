import test from 'node:test';
import assert from 'node:assert/strict';
import { IO, sequence, repetir, captura, finalmente } from './io.js';

test('descrever não executa', () => {
  let n = 0;
  const io = IO.de(() => ++n).map((x) => x * 2);
  assert.equal(n, 0);
  assert.equal(io.executar(), 2);
  assert.equal(n, 1);
});

test('cada execução repete o efeito', () => {
  let n = 0;
  const io = IO.de(() => ++n);
  io.executar();
  io.executar();
  assert.equal(n, 2);
});

test('chain executa em ordem', () => {
  const log = [];
  const a = IO.de(() => { log.push('a'); return 1; });
  const b = (x) => IO.de(() => { log.push('b'); return x + 1; });
  assert.equal(a.chain(b).executar(), 2);
  assert.deepEqual(log, ['a', 'b']);
});

test('entao descarta o primeiro resultado', () => {
  const log = [];
  const r = IO.de(() => log.push(1)).entao(IO.de(() => log.push(2) && 'fim')).executar();
  assert.equal(r, 'fim');
  assert.deepEqual(log, [1, 2]);
});

test('ap', () => {
  assert.equal(IO.of((x) => x + 1).ap(IO.of(1)).executar(), 2);
});

test('sequence e repetir', () => {
  let n = 0;
  const tick = IO.de(() => ++n);
  assert.deepEqual(sequence([tick, tick]).executar(), [1, 2]);
  assert.deepEqual(repetir(3, tick).executar(), [3, 4, 5]);
  assert.deepEqual(repetir(0, tick).executar(), []);
});

test('captura trata exceções', () => {
  const falha = IO.de(() => { throw new Error('boom'); });
  assert.equal(captura(falha, (e) => IO.of(e.message)).executar(), 'boom');
  assert.equal(captura(IO.of(1), () => IO.of(2)).executar(), 1);
});

test('finalmente roda a limpeza com e sem erro', () => {
  const log = [];
  const limpa = IO.de(() => log.push('limpou'));
  finalmente(IO.of(1), limpa).executar();
  assert.throws(() => finalmente(IO.de(() => { throw new Error('x'); }), limpa).executar(), /x/);
  assert.deepEqual(log, ['limpou', 'limpou']);
});

test('lei: of(a).chain(f) = f(a)', () => {
  const f = (x) => IO.of(x * 3);
  assert.equal(IO.of(2).chain(f).executar(), f(2).executar());
});
