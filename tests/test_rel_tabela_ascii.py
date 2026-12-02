import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_tabela_ascii import tabela_ascii


class TestTabelaAscii(unittest.TestCase):
    def test_basica(self):
        t = tabela_ascii(["Item", "Qtd"], [["Café", 3], ["Pão", 12]])
        self.assertEqual(t.splitlines(), [
            "+------+-----+",
            "| Item | Qtd |",
            "+------+-----+",
            "| Café |   3 |",
            "| Pão  |  12 |",
            "+------+-----+",
        ])

    def test_truncamento(self):
        t = tabela_ascii(["x"], [["abcdefghij"]], largura_max=5)
        self.assertIn("| abcd… |", t)

    def test_sem_linhas(self):
        self.assertEqual(tabela_ascii(["a"], []).splitlines(), ["+---+", "| a |", "+---+", "+---+"])

    def test_bool_nao_e_numero(self):
        t = tabela_ascii(["ok", "n"], [[True, 1], [False, 22]])
        self.assertIn("| True  |  1 |", t)

    def test_erros(self):
        with self.assertRaises(ValueError):
            tabela_ascii(["a", "b"], [[1]])
        with self.assertRaises(ValueError):
            tabela_ascii(["a"], [], largura_max=1)


if __name__ == "__main__":
    unittest.main()
