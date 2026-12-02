import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_ranking import ranquear, relatorio_ranking


class TestRanking(unittest.TestCase):
    def test_ordem_e_empates(self):
        r = ranquear({"b": 5, "a": 5, "c": 9, "d": 1})
        self.assertEqual(r, [(1, "c", 9), (2, "a", 5), (2, "b", 5), (4, "d", 1)])

    def test_top(self):
        self.assertEqual(len(ranquear({"a": 1, "b": 2, "c": 3}, top=2)), 2)

    def test_relatorio(self):
        out = relatorio_ranking({"ana": 30, "bia": 10, "cris": 10}, top=2, largura_barra=6).splitlines()
        self.assertEqual(out, [
            " 1. ana       30  60.0% ######",
            " 2. bia       10  20.0% ##",
        ])

    def test_zeros(self):
        out = relatorio_ranking({"a": 0, "b": 0}, top=1)
        self.assertEqual(out, " 1. a        0   0.0%")

    def test_vazio_e_erros(self):
        self.assertEqual(relatorio_ranking({}), "(sem dados)")
        with self.assertRaises(ValueError):
            relatorio_ranking({"a": 1}, top=0)
        with self.assertRaises(ValueError):
            relatorio_ranking({"a": 1}, largura_barra=0)
        with self.assertRaises(ValueError):
            relatorio_ranking({"a": -1})


if __name__ == "__main__":
    unittest.main()
