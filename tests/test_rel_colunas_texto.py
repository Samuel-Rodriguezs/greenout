import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_colunas_texto import colunas_texto


class TestColunasTexto(unittest.TestCase):
    def test_duas_colunas(self):
        out = colunas_texto("aa bb cc dd ee ff", 2, 5, espaco=2)
        self.assertEqual(out.splitlines(), ["aa bb  ee ff", "cc dd"])

    def test_separador(self):
        out = colunas_texto("a b c d", 2, 1, espaco=1, separador="|")
        self.assertEqual(out.splitlines(), ["a | c", "b | d"])

    def test_uma_coluna_equivale_a_quebra(self):
        self.assertEqual(colunas_texto("um dois tres", 1, 8), "um dois\ntres")

    def test_mais_colunas_que_linhas(self):
        self.assertEqual(colunas_texto("a b", 5, 1, espaco=1), "a b")

    def test_largura_respeitada(self):
        out = colunas_texto("palavra " * 12, 3, 10)
        for l in out.splitlines():
            self.assertLessEqual(len(l), 3 * 10 + 2 * 3)

    def test_vazio_e_erros(self):
        self.assertEqual(colunas_texto("", 2, 5), "")
        with self.assertRaises(ValueError):
            colunas_texto("a", 0, 5)
        with self.assertRaises(ValueError):
            colunas_texto("a", 2, 5, espaco=-1)


if __name__ == "__main__":
    unittest.main()
