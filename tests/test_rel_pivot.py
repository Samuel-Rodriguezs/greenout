import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_pivot import com_totais, pivot, pivot_texto

DADOS = [
    {"mes": "jan", "prod": "A", "qtd": 3},
    {"mes": "jan", "prod": "B", "qtd": 4},
    {"mes": "fev", "prod": "A", "qtd": 5},
    {"mes": "jan", "prod": "A", "qtd": 2},
]


class TestPivot(unittest.TestCase):
    def test_pivot(self):
        ls, cs, m = pivot(DADOS, "mes", "prod", "qtd")
        self.assertEqual(ls, ["fev", "jan"])
        self.assertEqual(cs, ["A", "B"])
        self.assertEqual(m, [[5, 0], [5, 4]])

    def test_totais(self):
        ls, cs, m = com_totais(*pivot(DADOS, "mes", "prod", "qtd"))
        self.assertEqual(ls, ["fev", "jan", "Total"])
        self.assertEqual(cs, ["A", "B", "Total"])
        self.assertEqual(m, [[5, 0, 5], [5, 4, 9], [10, 4, 14]])

    def test_texto(self):
        self.assertEqual(pivot_texto(DADOS, "mes", "prod", "qtd").splitlines(), [
            "mes\\prod   A  B  Total",
            "fev        5  0      5",
            "jan        5  4      9",
            "Total     10  4     14",
        ])

    def test_sem_totais_e_vazio(self):
        self.assertEqual(len(pivot_texto(DADOS, "mes", "prod", "qtd", totais=False).splitlines()), 3)
        self.assertEqual(pivot_texto([], "a", "b", "c"), "(sem dados)")
        self.assertEqual(pivot([], "a", "b", "c"), ([], [], []))


if __name__ == "__main__":
    unittest.main()
