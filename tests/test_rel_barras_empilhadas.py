import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_barras_empilhadas import _repartir, barras_empilhadas


class TestBarrasEmpilhadas(unittest.TestCase):
    def test_repartir_soma_exata(self):
        for vals in ([1, 1, 1], [5, 3, 2], [1, 2], [0, 7]):
            self.assertEqual(sum(_repartir(vals, 10)), 10)
        self.assertEqual(_repartir([1, 1], 10), [5, 5])
        self.assertEqual(_repartir([0, 0], 10), [0, 0])

    def test_grafico(self):
        g = barras_empilhadas({"Q1": [3, 1], "Total2": [1, 1]}, ["A", "B"], largura=8).splitlines()
        self.assertEqual(g, [
            "Q1     |######==| 4",
            "Total2 |####====| 2",
            "",
            "# A  = B",
        ])

    def test_barra_zerada(self):
        g = barras_empilhadas({"x": [0, 0]}, ["a", "b"], largura=4).splitlines()
        self.assertEqual(g[0], "x |    | 0")

    def test_erros(self):
        with self.assertRaises(ValueError):
            barras_empilhadas({"x": [1]}, ["a", "b"])
        with self.assertRaises(ValueError):
            barras_empilhadas({"x": [-1, 1]}, ["a", "b"])
        with self.assertRaises(ValueError):
            barras_empilhadas({}, ["a"], largura=0)
        with self.assertRaises(ValueError):
            barras_empilhadas({}, list("abcdefghi"))


if __name__ == "__main__":
    unittest.main()
