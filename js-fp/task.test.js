import test from 'node:test';
import assert from 'node:assert/strict';
import { Task, todas, emSerie } from './task.js';

const espera = (ms) => new Promise((r) => setTimeout(r, ms));

test('é preguiçosa: não roda até executar', async () => {
  let n = 0;
  const t = Task.de(() => ++n);
  assert.equal(n, 0);
  assert.deepEqual(await t.executar(), { ok: true, valor: 1 });
  assert.equal(n, 1);
});

test('map e chain', async () => {
  const r = await Task.of(2).map((x) => x + 1).chain((x) => Task.of(x * 10)).executar();
  assert.deepEqual(r, { ok: true, valor: 30 });
});

test('erro vira resultado sem rejeitar', async () => {
  const r = await Task.rejeita(new Error('x')).map((v) => v + 1).executar();
  assert.equal(r.ok, false);
  assert.equal(r.erro.message, 'x');
});

test('exceção síncrona em map vira erro', async () => {
  const r = await Task.of(1).map(() => { throw new Error('boom'); }).executar();
  assert.equal(r.erro.message, 'boom');
});

test('mapErro e recupera', async () => {
  const r1 = await Task.rejeita('a').mapErro((e) => `${e}!`).executar();
  assert.equal(r1.erro, 'a!');
  const r2 = await Task.rejeita('a').recupera((e) => Task.of(`ok ${e}`)).executar();
  assert.deepEqual(r2, { ok: true, valor: 'ok a' });
});

test('tentar repete até dar certo', async () => {
  let n = 0;
  const instavel = Task.de(() => { if (++n < 3) throw new Error(`falha ${n}`); return 'ok'; });
  assert.deepEqual(await instavel.tentar(5).executar(), { ok: true, valor: 'ok' });
  assert.equal(n, 3);
  n = -10;
  const r = await instavel.tentar(2).executar();
  assert.equal(r.ok, false);
  assert.equal(r.erro.message, 'falha -8');
});

test('timeout', async () => {
  const lenta = Task.de(() => espera(50).then(() => 'tarde'));
  const r = await lenta.timeout(5).executar();
  assert.equal(r.erro.message, 'timeout');
  assert.deepEqual(await Task.of(1).timeout(50).executar(), { ok: true, valor: 1 });
});

test('todas roda em paralelo, emSerie em ordem', async () => {
  const log = [];
  const mk = (nome, ms) => Task.de(async () => { await espera(ms); log.push(nome); return nome; });
  const par = await todas([mk('a', 20), mk('b', 1)]).executar();
  assert.deepEqual(par.valor, ['a', 'b']);
  assert.deepEqual(log, ['b', 'a']);
  log.length = 0;
  const serie = await emSerie([mk('a', 10), mk('b', 1)]).executar();
  assert.deepEqual(serie.valor, ['a', 'b']);
  assert.deepEqual(log, ['a', 'b']);
});

test('todas falha no primeiro erro', async () => {
  const r = await todas([Task.of(1), Task.rejeita(new Error('z'))]).executar();
  assert.equal(r.ok, false);
  assert.equal(r.erro.message, 'z');
});
