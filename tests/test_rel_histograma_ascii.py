import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_histograma_ascii import contar_faixas, histograma_ascii


class TestHistogramaAscii(unittest.TestCase):
    def test_contagem(self):
        faixas = contar_faixas([1, 2, 3, 4, 5, 6, 7, 8, 9, 10], 3)
        self.assertEqual([c for _, _, c in faixas], [3, 3, 4])
        self.assertEqual(faixas[0][0], 1)
        self.assertEqual(faixas[-1][1], 10)

    def test_maximo_na_ultima_faixa(self):
        self.assertEqual([c for *_, c in contar_faixas([0, 10], 2)], [1, 1])

    def test_valores_iguais(self):
        faixas = contar_faixas([4, 4, 4], 2)
        self.assertEqual([c for *_, c in faixas], [3, 0])

    def test_desenho(self):
        h = histograma_ascii([0, 0, 0, 0, 10], faixas=2, largura=8).splitlines()
        self.assertEqual(h, ["[0, 5)  ######## 4", "[5, 10] ## 1"])

    def test_erros(self):
        with self.assertRaises(ValueError):
            contar_faixas([], 3)
        with self.assertRaises(ValueError):
            contar_faixas([1], 0)
        with self.assertRaises(ValueError):
            histograma_ascii([1], largura=0)


if __name__ == "__main__":
    unittest.main()
