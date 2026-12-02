import test from 'node:test';
import assert from 'node:assert/strict';
import {
  caractere, satisfaz, texto, regex, eof, mapP, seq, alt, muitos, muitos1, opcional, sepPor,
  entre, ignoraEsq, ignoraDir, lazy, token, parse,
} from './parser.js';

const digito = satisfaz((c) => c >= '0' && c <= '9', 'dígito');
const inteiro = mapP(muitos1(digito), (ds) => Number(ds.join('')));

test('primitivas', () => {
  assert.deepEqual(caractere('a')('abc', 0), { ok: true, valor: 'a', pos: 1 });
  assert.equal(caractere('a')('xbc', 0).ok, false);
  assert.equal(texto('foo')('xfoo', 1).pos, 4);
  assert.equal(regex(/[a-z]+/)('abc1', 0).valor, 'abc');
  assert.equal(regex(/[a-z]+/)('1abc', 0).ok, false);
  assert.equal(eof('', 0).ok, true);
  assert.equal(eof('x', 0).ok, false);
});

test('seq, alt e mapP', () => {
  const p = seq(caractere('a'), caractere('b'));
  assert.deepEqual(p('abc', 0).valor, ['a', 'b']);
  assert.equal(p('ac', 0).ok, false);
  const q = alt(texto('gato'), texto('gata'));
  assert.equal(q('gata', 0).valor, 'gata');
  assert.equal(mapP(inteiro, (n) => n * 2)('21', 0).valor, 42);
});

test('muitos, muitos1, opcional', () => {
  assert.deepEqual(muitos(caractere('a'))('aaab', 0).valor, ['a', 'a', 'a']);
  assert.deepEqual(muitos(caractere('a'))('b', 0).valor, []);
  assert.equal(muitos1(caractere('a'))('b', 0).ok, false);
  assert.equal(opcional(caractere('-'), '')('5', 0).valor, '');
  assert.equal(opcional(caractere('-'), '')('-5', 0).pos, 1);
});

test('muitos não entra em laço infinito com parser que não consome', () => {
  assert.deepEqual(muitos(opcional(caractere('a')))('b', 0).valor, []);
});

test('sepPor', () => {
  const lista = sepPor(inteiro, caractere(','));
  assert.deepEqual(lista('1,22,333', 0).valor, [1, 22, 333]);
  assert.deepEqual(lista('', 0).valor, []);
  assert.deepEqual(lista('7', 0).valor, [7]);
});

test('entre, ignoraEsq, ignoraDir', () => {
  assert.equal(entre(caractere('('), inteiro, caractere(')'))('(12)', 0).valor, 12);
  assert.equal(ignoraEsq(caractere('#'), inteiro)('#5', 0).valor, 5);
  assert.equal(ignoraDir(inteiro, caractere(';'))('5;', 0).valor, 5);
});

test('lazy permite gramática recursiva: parênteses aninhados', () => {
  const nivel = lazy(() => alt(mapP(entre(caractere('('), nivel, caractere(')')), (n) => n + 1), mapP(texto(''), () => 0)));
  assert.equal(parse(nivel, '((()))').valor, 3);
  assert.equal(parse(nivel, '(()').ok, false);
});

test('parse exige consumir tudo e ignora espaços finais', () => {
  assert.equal(parse(inteiro, '42  ').valor, 42);
  const r = parse(inteiro, '42x');
  assert.equal(r.ok, false);
  assert.equal(r.pos, 2);
  assert.match(r.erro, /posição 2/);
});

test('token ignora espaços à esquerda', () => {
  const lista = sepPor(token(inteiro), token(caractere(',')));
  assert.deepEqual(parse(lista, ' 1 , 2 ,3 ').valor, [1, 2, 3]);
});

test('alt reporta a falha mais avançada', () => {
  const p = alt(seq(texto('ab'), texto('c')), texto('x'));
  const r = p('abd', 0);
  assert.equal(r.ok, false);
  assert.equal(r.pos, 2);
});
