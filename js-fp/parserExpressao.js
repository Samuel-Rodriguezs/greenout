// Calculadora de expressões aritméticas construída com os combinadores de parser.js.
// Gramática: expr = termo (('+'|'-') termo)* ; termo = potencia (('*'|'/') potencia)* ;
//            potencia = unario ('^' potencia)? ; unario = '-' unario | atomo ; atomo = número | '(' expr ')' | id '(' args ')'

import { alt, entre, lazy, mapP, muitos, parse, regex, seq, sepPor, token, caractere, opcional } from './parser.js';

const numero = token(mapP(regex(/\d+(\.\d+)?/, 'número'), Number));
const simbolo = (c) => token(caractere(c));
const ident = token(regex(/[a-z]+/, 'identificador'));

const FUNCOES = {
  sqrt: Math.sqrt, abs: Math.abs, max: Math.max, min: Math.min, round: Math.round,
};

const aplicaOps = ([primeiro, resto]) =>
  resto.reduce((acc, [op, dir]) => ({ tipo: 'bin', op, esq: acc, dir }), primeiro);

const expr = lazy(() => mapP(seq(termo, muitos(seq(alt(simbolo('+'), simbolo('-')), termo))), aplicaOps));
const termo = lazy(() => mapP(seq(potencia, muitos(seq(alt(simbolo('*'), simbolo('/')), potencia))), aplicaOps));
const potencia = lazy(() =>
  mapP(seq(unario, opcional(seq(simbolo('^'), potencia), null)), ([base, exp]) =>
    exp ? { tipo: 'bin', op: '^', esq: base, dir: exp[1] } : base,
  ),
);
const unario = lazy(() =>
  alt(mapP(seq(simbolo('-'), unario), ([, e]) => ({ tipo: 'neg', e })), atomo),
);
const chamada = mapP(
  seq(ident, entre(simbolo('('), sepPor(expr, simbolo(',')), simbolo(')'))),
  ([nome, args]) => ({ tipo: 'chamada', nome, args }),
);
const atomo = lazy(() =>
  alt(
    mapP(numero, (valor) => ({ tipo: 'num', valor })),
    chamada,
    entre(simbolo('('), expr, simbolo(')')),
  ),
);

export const analisa = (texto) => parse(expr, texto);

export function avalia(no) {
  switch (no.tipo) {
    case 'num': return no.valor;
    case 'neg': return -avalia(no.e);
    case 'chamada': {
      const f = FUNCOES[no.nome];
      if (!f) throw new Error(`função desconhecida: ${no.nome}`);
      return f(...no.args.map(avalia));
    }
    case 'bin': {
      const a = avalia(no.esq);
      const b = avalia(no.dir);
      switch (no.op) {
        case '+': return a + b;
        case '-': return a - b;
        case '*': return a * b;
        case '/':
          if (b === 0) throw new RangeError('divisão por zero');
          return a / b;
        case '^': return a ** b;
        default: throw new Error(`operador desconhecido: ${no.op}`);
      }
    }
    default: throw new Error(`nó inválido: ${no.tipo}`);
  }
}

/** Analisa e avalia; lança Error com mensagem de sintaxe se inválida. */
export function calcula(texto) {
  const r = analisa(texto);
  if (!r.ok) throw new SyntaxError(r.erro);
  return avalia(r.valor);
}
