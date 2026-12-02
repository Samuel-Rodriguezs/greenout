// Memoização: cache por argumentos, com chave customizável, limite LRU e TTL.

const chavePadrao = (args) => (args.length === 1 && typeof args[0] !== 'object' ? args[0] : JSON.stringify(args));

export function memoize(fn, { chave = chavePadrao, max = Infinity, ttl = Infinity, agora = Date.now } = {}) {
  const cache = new Map(); // chave -> { valor, expira }
  const stats = { acertos: 0, erros: 0 };

  function memoizada(...args) {
    const k = chave(args);
    const entrada = cache.get(k);
    if (entrada && entrada.expira > agora()) {
      cache.delete(k); // reinsere para marcar como recente (LRU)
      cache.set(k, entrada);
      stats.acertos += 1;
      return entrada.valor;
    }
    stats.erros += 1;
    const valor = fn.apply(this, args);
    cache.delete(k);
    cache.set(k, { valor, expira: agora() + ttl });
    if (cache.size > max) cache.delete(cache.keys().next().value);
    return valor;
  }

  memoizada.limpa = () => cache.clear();
  memoizada.tamanho = () => cache.size;
  memoizada.stats = () => ({ ...stats });
  return memoizada;
}

/** Fibonacci com recursão passando pela própria versão memoizada. */
export const fibonacci = memoize((n) => (n < 2 ? BigInt(n) : fibonacci(n - 1) + fibonacci(n - 2)));
