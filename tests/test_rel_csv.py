import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_csv import gerar_csv, ler_csv


class TestCsv(unittest.TestCase):
    def test_gerar_simples(self):
        self.assertEqual(gerar_csv(["a", "b"], [[1, 2]]), "a,b\r\n1,2\r\n")

    def test_gerar_com_escape(self):
        csv = gerar_csv(["x"], [['diz "oi", ok'], ["l1\nl2"], [None]])
        self.assertEqual(csv, 'x\r\n"diz ""oi"", ok"\r\n"l1\nl2"\r\n\r\n')

    def test_separador_ponto_e_virgula(self):
        self.assertEqual(gerar_csv(["a", "b"], [["1,5", "x;y"]], sep=";"), 'a;b\r\n1,5;"x;y"\r\n')

    def test_ler(self):
        self.assertEqual(ler_csv('a,b\r\n1,"x,y"\n"he said ""hi""",\n'),
                         [["a", "b"], ["1", "x,y"], ['he said "hi"', ""]])

    def test_ida_e_volta(self):
        linhas = [["a", 'b"c'], ["d,e", "f\ng"], ["", "z"]]
        csv = gerar_csv(["h1", "h2"], linhas)
        self.assertEqual(ler_csv(csv), [["h1", "h2"]] + linhas)

    def test_erros(self):
        with self.assertRaises(ValueError):
            ler_csv('"aberto')
        with self.assertRaises(ValueError):
            gerar_csv(["a"], [[1, 2]])
        with self.assertRaises(ValueError):
            gerar_csv(["a"], [], sep='"')

    def test_vazio(self):
        self.assertEqual(ler_csv(""), [])


if __name__ == "__main__":
    unittest.main()
