import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_tabela_paginada import tabela_paginada

LINHAS = [["ana", 10], ["bruno", 200], ["carla", 3], ["davi", 45], ["eva", 7]]


class TestTabelaPaginada(unittest.TestCase):
    def test_paginas(self):
        ps = tabela_paginada(["nome", "pts"], LINHAS, linhas_por_pagina=2)
        self.assertEqual(len(ps), 3)
        self.assertEqual(ps[0].splitlines(), [
            "nome   pts",
            "-----  ---",
            "ana     10",
            "bruno  200",
            "-----  ---",
            "Página 1/3",
        ])

    def test_cabecalho_repetido_e_larguras_iguais(self):
        ps = tabela_paginada(["nome", "pts"], LINHAS, linhas_por_pagina=2, titulo="Placar")
        for p in ps:
            ls = p.splitlines()
            self.assertEqual(ls[0], "Placar")
            self.assertEqual(ls[1], "nome   pts")
        self.assertEqual(ps[2].splitlines()[3], "eva      7")

    def test_sem_linhas(self):
        ps = tabela_paginada(["a"], [])
        self.assertEqual(ps, ["a\n-\n-\nPágina 1/1"])

    def test_pagina_unica(self):
        self.assertEqual(len(tabela_paginada(["nome", "pts"], LINHAS, linhas_por_pagina=10)), 1)

    def test_erros(self):
        with self.assertRaises(ValueError):
            tabela_paginada(["a", "b"], [[1]])
        with self.assertRaises(ValueError):
            tabela_paginada(["a"], [[1]], linhas_por_pagina=0)


if __name__ == "__main__":
    unittest.main()
