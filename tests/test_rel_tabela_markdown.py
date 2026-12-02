import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_tabela_markdown import tabela_markdown


class TestTabelaMarkdown(unittest.TestCase):
    def test_basica(self):
        t = tabela_markdown(["Nome", "Qtd"], [["Maçã", 3], ["Uva", 12]], ["esq", "dir"])
        self.assertEqual(t.splitlines(), [
            "| Nome | Qtd |",
            "| :--- | --: |",
            "| Maçã |   3 |",
            "| Uva  |  12 |",
        ])

    def test_centro(self):
        t = tabela_markdown(["Título"], [["a"]], ["centro"])
        self.assertEqual(t.splitlines()[1], "| :----: |")
        self.assertEqual(t.splitlines()[2], "|   a    |")

    def test_escapa_pipe(self):
        self.assertIn("a\\|b", tabela_markdown(["x"], [["a|b"]]))

    def test_erros(self):
        with self.assertRaises(ValueError):
            tabela_markdown(["a", "b"], [[1]])
        with self.assertRaises(ValueError):
            tabela_markdown(["a"], [], ["meio"])
        with self.assertRaises(ValueError):
            tabela_markdown(["a"], [], ["esq", "dir"])

    def test_sem_linhas(self):
        self.assertEqual(len(tabela_markdown(["a", "b"], []).splitlines()), 2)


if __name__ == "__main__":
    unittest.main()
