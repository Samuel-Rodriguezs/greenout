import test from 'node:test';
import assert from 'node:assert/strict';
import { lens, prop, indice, view, set, over, compoe, caminho } from './lens.js';

const pessoa = { nome: 'Ana', endereco: { cidade: 'Recife', cep: ['50', '000'] }, tags: ['a', 'b'] };

test('view e set em propriedade sem mutar', () => {
  const nome = prop('nome');
  assert.equal(view(nome, pessoa), 'Ana');
  const nova = set(nome, 'Bia', pessoa);
  assert.equal(nova.nome, 'Bia');
  assert.equal(pessoa.nome, 'Ana');
  assert.equal(nova.endereco, pessoa.endereco);
});

test('over aplica função ao foco', () => {
  assert.equal(over(prop('nome'), (s) => s.toUpperCase(), pessoa).nome, 'ANA');
});

test('lente de índice', () => {
  assert.equal(view(indice(1), pessoa.tags), 'b');
  const novo = set(indice(0), 'z', pessoa.tags);
  assert.deepEqual(novo, ['z', 'b']);
  assert.deepEqual(pessoa.tags, ['a', 'b']);
});

test('composição foca em profundidade', () => {
  const cidade = compoe(prop('endereco'), prop('cidade'));
  assert.equal(view(cidade, pessoa), 'Recife');
  const nova = set(cidade, 'Olinda', pessoa);
  assert.equal(nova.endereco.cidade, 'Olinda');
  assert.equal(pessoa.endereco.cidade, 'Recife');
  assert.equal(nova.tags, pessoa.tags);
});

test('caminho mistura chaves e índices', () => {
  const l = caminho('endereco', 'cep', 1);
  assert.equal(view(l, pessoa), '000');
  assert.deepEqual(set(l, '111', pessoa).endereco.cep, ['50', '111']);
});

test('leis das lentes: get-set, set-get, set-set', () => {
  const l = caminho('endereco', 'cidade');
  assert.deepEqual(set(l, view(l, pessoa), pessoa), pessoa);
  assert.equal(view(l, set(l, 'X', pessoa)), 'X');
  assert.deepEqual(set(l, 'Y', set(l, 'X', pessoa)), set(l, 'Y', pessoa));
});

test('lente personalizada (celsius <-> kelvin)', () => {
  const kelvin = lens((c) => c + 273.15, (k) => k - 273.15);
  assert.equal(view(kelvin, 0), 273.15);
  assert.equal(set(kelvin, 300.15, 0), 27);
});

test('view em caminho inexistente devolve undefined', () => {
  assert.equal(view(prop('x'), undefined), undefined);
});
