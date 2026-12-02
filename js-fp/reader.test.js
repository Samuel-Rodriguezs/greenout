import test from 'node:test';
import assert from 'node:assert/strict';
import { Reader, sequence, rodar } from './reader.js';

const config = { idioma: 'pt', prefixo: '>>', limite: 3 };

test('of ignora o ambiente; ask devolve o ambiente', () => {
  assert.equal(rodar(Reader.of(5), config), 5);
  assert.equal(rodar(Reader.ask(), config), config);
});

test('asks e map', () => {
  const r = Reader.asks((c) => c.prefixo).map((p) => `${p} oi`);
  assert.equal(rodar(r, config), '>> oi');
});

test('chain compartilha o mesmo ambiente', () => {
  const saudacao = Reader.asks((c) => (c.idioma === 'pt' ? 'olá' : 'hello'));
  const decorada = (s) => Reader.asks((c) => `${c.prefixo} ${s}`);
  assert.equal(rodar(saudacao.chain(decorada), config), '>> olá');
  assert.equal(rodar(saudacao.chain(decorada), { idioma: 'en', prefixo: '--' }), '-- hello');
});

test('ap combina dois Readers', () => {
  const soma = Reader.of((a) => (b) => a + b);
  const a = Reader.asks((c) => c.limite);
  const b = Reader.of(10);
  assert.equal(rodar(soma.ap(a).ap(b), config), 13);
});

test('local altera o ambiente só no escopo interno', () => {
  const lim = Reader.asks((c) => c.limite);
  const dobrado = lim.local((c) => ({ ...c, limite: c.limite * 2 }));
  assert.equal(rodar(dobrado, config), 6);
  assert.equal(rodar(lim, config), 3);
});

test('sequence', () => {
  const rs = [Reader.asks((c) => c.idioma), Reader.asks((c) => c.limite), Reader.of('x')];
  assert.deepEqual(rodar(sequence(rs), config), ['pt', 3, 'x']);
});

test('lei: of(a).chain(f) equivale a f(a)', () => {
  const f = (x) => Reader.asks((c) => x + c.limite);
  assert.equal(rodar(Reader.of(1).chain(f), config), rodar(f(1), config));
});

test('injeção de dependência: logger substituível', () => {
  const log = (msg) => Reader.asks((env) => env.logger(msg));
  const linhas = [];
  rodar(log('a').chain(() => log('b')), { logger: (m) => linhas.push(m) });
  assert.deepEqual(linhas, ['a', 'b']);
});
