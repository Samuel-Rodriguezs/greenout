// Zipper de lista: cursor imutável com navegação e edição local sem mutar.

export class Zipper {
  constructor(esq, foco, dir) {
    this.esq = Object.freeze(esq); // pilha: o topo é o elemento imediatamente à esquerda
    this.foco = foco;
    this.dir = Object.freeze(dir); // pilha: o topo é o elemento imediatamente à direita
    Object.freeze(this);
  }

  /** Cria zipper com foco no primeiro elemento; lista vazia lança. */
  static de(lista) {
    if (lista.length === 0) throw new RangeError('lista vazia');
    const [foco, ...resto] = lista;
    return new Zipper([], foco, resto.reverse());
  }

  get temEsq() { return this.esq.length > 0; }
  get temDir() { return this.dir.length > 0; }
  get posicao() { return this.esq.length; }

  /** Move o foco para a direita; null se já está no fim. */
  direita() {
    if (!this.temDir) return null;
    return new Zipper([...this.esq, this.foco], this.dir[this.dir.length - 1], this.dir.slice(0, -1));
  }

  esquerda() {
    if (!this.temEsq) return null;
    return new Zipper(this.esq.slice(0, -1), this.esq[this.esq.length - 1], [...this.dir, this.foco]);
  }

  modifica(f) { return new Zipper(this.esq, f(this.foco), this.dir); }
  substitui(valor) { return this.modifica(() => valor); }

  insereDireita(valor) { return new Zipper(this.esq, this.foco, [...this.dir, valor]); }
  insereEsquerda(valor) { return new Zipper([...this.esq, valor], this.foco, this.dir); }

  /** Remove o foco; o novo foco é o vizinho da direita (ou da esquerda). null se ficar vazio. */
  remove() {
    if (this.temDir) return new Zipper(this.esq, this.dir[this.dir.length - 1], this.dir.slice(0, -1));
    if (this.temEsq) return new Zipper(this.esq.slice(0, -1), this.esq[this.esq.length - 1], this.dir);
    return null;
  }

  inicio() {
    let z = this;
    while (z.temEsq) z = z.esquerda();
    return z;
  }

  fim() {
    let z = this;
    while (z.temDir) z = z.direita();
    return z;
  }

  paraLista() { return [...this.esq, this.foco, ...[...this.dir].reverse()]; }
}
