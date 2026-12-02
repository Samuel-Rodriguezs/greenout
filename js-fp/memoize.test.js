import test from 'node:test';
import assert from 'node:assert/strict';
import { memoize, fibonacci } from './memoize.js';

test('chama a função original uma vez por argumento', () => {
  let chamadas = 0;
  const f = memoize((x) => { chamadas += 1; return x * 2; });
  assert.equal(f(2), 4);
  assert.equal(f(2), 4);
  assert.equal(f(3), 6);
  assert.equal(chamadas, 2);
  assert.deepEqual(f.stats(), { acertos: 1, erros: 2 });
});

test('múltiplos argumentos e objetos usam JSON como chave', () => {
  let chamadas = 0;
  const f = memoize((a, b) => { chamadas += 1; return a + b; });
  f(1, 2); f(1, 2); f(2, 1);
  assert.equal(chamadas, 2);
  const g = memoize((o) => { chamadas += 1; return o.x; });
  g({ x: 1 }); g({ x: 1 });
  assert.equal(chamadas, 3);
});

test('valores undefined e falsy também são cacheados', () => {
  let chamadas = 0;
  const f = memoize(() => { chamadas += 1; return undefined; });
  f(); f();
  assert.equal(chamadas, 1);
});

test('chave customizada', () => {
  let chamadas = 0;
  const f = memoize((s) => { chamadas += 1; return s.length; }, { chave: ([s]) => s.toLowerCase() });
  f('Abc'); f('aBC');
  assert.equal(chamadas, 1);
});

test('limite LRU descarta o menos recente', () => {
  let chamadas = 0;
  const f = memoize((x) => { chamadas += 1; return x; }, { max: 2 });
  f(1); f(2); f(1); // 2 é o menos recente
  f(3); // descarta 2
  assert.equal(f.tamanho(), 2);
  f(1); // ainda em cache
  assert.equal(chamadas, 3);
  f(2); // recalcula
  assert.equal(chamadas, 4);
});

test('TTL expira entradas', () => {
  let t = 0;
  let chamadas = 0;
  const f = memoize((x) => { chamadas += 1; return x; }, { ttl: 10, agora: () => t });
  f(1);
  t = 5; f(1);
  assert.equal(chamadas, 1);
  t = 10; f(1);
  assert.equal(chamadas, 2);
});

test('limpa esvazia o cache', () => {
  let chamadas = 0;
  const f = memoize((x) => { chamadas += 1; return x; });
  f(1); f.limpa(); f(1);
  assert.equal(chamadas, 2);
  assert.equal(f.tamanho(), 1);
});

test('fibonacci memoizado é linear', () => {
  assert.equal(fibonacci(10), 55n);
  assert.equal(fibonacci(90), 2880067194370816120n);
});
