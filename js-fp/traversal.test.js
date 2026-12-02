import test from 'node:test';
import assert from 'node:assert/strict';
import { cada, filtrado, valores, campo, compoeT, toList, overT, setT, soma } from './traversal.js';

const loja = {
  produtos: [
    { nome: 'a', preco: 10, estoque: 0 },
    { nome: 'b', preco: 20, estoque: 5 },
    { nome: 'c', preco: 30, estoque: 2 },
  ],
};

test('cada foca todos os elementos', () => {
  assert.deepEqual(toList(cada, [1, 2, 3]), [1, 2, 3]);
  assert.deepEqual(overT(cada, (x) => x * 2, [1, 2, 3]), [2, 4, 6]);
});

test('filtrado altera só os que passam no predicado', () => {
  const pares = filtrado((x) => x % 2 === 0);
  assert.deepEqual(toList(pares, [1, 2, 3, 4]), [2, 4]);
  assert.deepEqual(overT(pares, (x) => -x, [1, 2, 3, 4]), [1, -2, 3, -4]);
});

test('valores atua sobre os valores de objeto', () => {
  assert.deepEqual(overT(valores, (v) => v + 1, { a: 1, b: 2 }), { a: 2, b: 3 });
  assert.deepEqual(toList(valores, { a: 1, b: 2 }), [1, 2]);
});

test('campo é opcional: ausente não altera', () => {
  assert.deepEqual(toList(campo('x'), { x: 1 }), [1]);
  assert.deepEqual(toList(campo('x'), { y: 1 }), []);
  assert.deepEqual(overT(campo('x'), (v) => v + 1, { y: 1 }), { y: 1 });
});

test('composição: preço de todos os produtos', () => {
  const precos = compoeT(campo('produtos'), cada, campo('preco'));
  assert.deepEqual(toList(precos, loja), [10, 20, 30]);
  assert.equal(soma(precos, loja), 60);
  const com10 = overT(precos, (p) => p * 1.1, loja);
  assert.equal(com10.produtos[0].preco, 11);
  assert.equal(loja.produtos[0].preco, 10);
});

test('composição com filtro: promoção só em itens com estoque', () => {
  const emEstoque = compoeT(campo('produtos'), filtrado((p) => p.estoque > 0), campo('preco'));
  const nova = setT(emEstoque, 1, loja);
  assert.deepEqual(nova.produtos.map((p) => p.preco), [10, 1, 1]);
});

test('traversal vazio', () => {
  assert.equal(soma(cada, []), 0);
  assert.deepEqual(overT(cada, (x) => x, []), []);
});
