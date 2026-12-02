import test from 'node:test';
import assert from 'node:assert/strict';
import { State, sequence, mapM, repetir, proximoAleatorio } from './state.js';

test('of, get, put', () => {
  assert.deepEqual(State.of(1).run('s'), [1, 's']);
  assert.deepEqual(State.get().run(7), [7, 7]);
  assert.deepEqual(State.put(9).run(7), [undefined, 9]);
});

test('modify e gets', () => {
  assert.equal(State.modify((x) => x + 1).execState(1), 2);
  assert.equal(State.gets((x) => x * 2).evalState(4), 8);
});

test('chain encadeia estado: contador', () => {
  const tick = State.get().chain((n) => State.put(n + 1).map(() => n));
  const tres = tick.chain((a) => tick.chain((b) => tick.map((c) => [a, b, c])));
  assert.deepEqual(tres.run(10), [[10, 11, 12], 13]);
});

test('sequence e mapM', () => {
  const tick = State.get().chain((n) => State.put(n + 1).map(() => n));
  assert.deepEqual(sequence([tick, tick, tick]).run(0), [[0, 1, 2], 3]);
  assert.deepEqual(mapM((x) => State.modify((s) => s + x).map(() => x * 2), [1, 2, 3]).run(0), [[2, 4, 6], 6]);
});

test('repetir', () => {
  const [vs, fim] = repetir(3, State.modify((s) => s * 2).chain(() => State.get())).run(1);
  assert.deepEqual(vs, [2, 4, 8]);
  assert.equal(fim, 8);
});

test('pilha com State', () => {
  const push = (x) => State.modify((p) => [x, ...p]);
  const pop = new State(([topo, ...resto]) => [topo, resto]);
  const prog = push(1).chain(() => push(2)).chain(() => pop).chain((a) => pop.map((b) => [a, b]));
  assert.deepEqual(prog.run([]), [[2, 1], []]);
});

test('aleatório puro é determinístico e em [0,1)', () => {
  const [xs, seedFinal] = repetir(5, proximoAleatorio).run(42);
  const [ys, seedFinal2] = repetir(5, proximoAleatorio).run(42);
  assert.deepEqual(xs, ys);
  assert.equal(seedFinal, seedFinal2);
  assert.ok(xs.every((x) => x >= 0 && x < 1));
  assert.notDeepEqual(xs, repetir(5, proximoAleatorio).evalState(43));
});

test('lei: chain(of) é identidade', () => {
  const m = State.gets((s) => s + 1);
  assert.deepEqual(m.chain(State.of).run(1), m.run(1));
});
