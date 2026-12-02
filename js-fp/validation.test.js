import test from 'node:test';
import assert from 'node:assert/strict';
import { Validation, regra, todasRegras, validaObjeto } from './validation.js';

const naoVazio = regra((s) => typeof s === 'string' && s.trim() !== '', 'obrigatório');
const minimo3 = regra((s) => typeof s === 'string' && s.length >= 3, 'mínimo de 3 caracteres');
const emailOk = regra((s) => typeof s === 'string' && /^[^@\s]+@[^@\s]+\.[^@\s]+$/.test(s), 'e-mail inválido');
const idadeOk = regra((n) => Number.isInteger(n) && n >= 0 && n <= 150, 'idade inválida');

test('regra única', () => {
  assert.ok(naoVazio('a').isValido);
  assert.deepEqual(naoVazio('').erros, ['obrigatório']);
});

test('todasRegras acumula mensagens', () => {
  const nome = todasRegras(naoVazio, minimo3);
  assert.ok(nome('Ana').isValido);
  assert.deepEqual(nome('').erros, ['obrigatório', 'mínimo de 3 caracteres']);
  assert.deepEqual(nome('ab').erros, ['mínimo de 3 caracteres']);
});

test('todos combina validações e acumula erros de todas', () => {
  const cria = (nome, email, idade) => ({ nome, email, idade });
  const ok = Validation.todos(cria, todasRegras(naoVazio, minimo3)('Ana'), emailOk('a@b.com'), idadeOk(30));
  assert.deepEqual(ok.valor, { nome: 'Ana', email: 'a@b.com', idade: 30 });

  const ruim = Validation.todos(cria, todasRegras(naoVazio, minimo3)(''), emailOk('x'), idadeOk(-1));
  assert.ok(!ruim.isValido);
  assert.deepEqual(ruim.erros, ['obrigatório', 'mínimo de 3 caracteres', 'e-mail inválido', 'idade inválida']);
});

test('map só age em válido', () => {
  assert.equal(Validation.valido(2).map((x) => x + 1).valor, 3);
  assert.deepEqual(Validation.invalido('e').map((x) => x + 1).erros, ['e']);
});

test('fold', () => {
  assert.equal(Validation.valido(2).fold(() => 0, (v) => v * 5), 10);
  assert.equal(Validation.invalido('a', 'b').fold((es) => es.length, () => 0), 2);
});

test('validaObjeto prefixa o campo', () => {
  const v = validaObjeto({ nome: todasRegras(naoVazio, minimo3), email: emailOk });
  assert.ok(v({ nome: 'Ana', email: 'a@b.com' }).isValido);
  assert.deepEqual(v({ nome: 'A', email: 'zzz' }).erros, [
    'nome: mínimo de 3 caracteres',
    'email: e-mail inválido',
  ]);
});

test('lista de erros é imutável', () => {
  const r = Validation.invalido('x');
  assert.throws(() => r.erros.push('y'), TypeError);
});
