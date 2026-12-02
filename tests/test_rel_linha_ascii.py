import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_linha_ascii import linha_ascii


class TestLinhaAscii(unittest.TestCase):
    def test_subida(self):
        g = linha_ascii([0, 1, 2], altura=3)
        self.assertEqual(g.splitlines(), [
            "2 |  *",
            "  | *",
            "0 |*",
            "  +---",
        ])

    def test_vale(self):
        g = linha_ascii([2, 0, 2], altura=2).splitlines()
        self.assertEqual(g[0], "2 |* *")
        self.assertEqual(g[1], "0 | *")

    def test_constante_fica_no_meio(self):
        g = linha_ascii([5, 5, 5], altura=5).splitlines()
        self.assertEqual(g[2].split("|")[1], "***")
        self.assertEqual(g[0].split("|")[1], "")

    def test_rotulos_largos(self):
        g = linha_ascii([10, 100], altura=2).splitlines()
        self.assertTrue(g[0].startswith("100 |"))
        self.assertTrue(g[1].startswith(" 10 |"))

    def test_vazio_e_erros(self):
        self.assertEqual(linha_ascii([]), "")
        with self.assertRaises(ValueError):
            linha_ascii([1], altura=1)
        with self.assertRaises(ValueError):
            linha_ascii([1], marca="ab")


if __name__ == "__main__":
    unittest.main()
