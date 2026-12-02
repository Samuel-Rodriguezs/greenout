import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_justificar import alinhar, justificar_linha


class TestJustificar(unittest.TestCase):
    def test_linha(self):
        self.assertEqual(justificar_linha(["a", "b", "c"], 7), "a  b  c")
        self.assertEqual(justificar_linha(["a", "b", "c"], 8), "a   b  c")
        self.assertEqual(justificar_linha(["so"], 5), "so   ")

    def test_linha_nao_cabe(self):
        with self.assertRaises(ValueError):
            justificar_linha(["abc", "def"], 5)

    def test_justificado(self):
        out = alinhar("um dois tres quatro", 10).splitlines()
        self.assertEqual(out, ["um    dois", "tres      ", "quatro"])

    def test_justificado_exato(self):
        self.assertEqual(alinhar("aa bb cc dd", 7), "aa   bb\ncc dd")

    def test_outros_modos(self):
        self.assertEqual(alinhar("ab cd ef", 5, "esq"), "ab cd\nef")
        self.assertEqual(alinhar("ab cd ef", 5, "dir"), "ab cd\n   ef")
        self.assertEqual(alinhar("ab cd ef", 6, "centro"), "ab cd\n  ef")

    def test_erros(self):
        with self.assertRaises(ValueError):
            alinhar("palavralonga", 4)
        with self.assertRaises(ValueError):
            alinhar("a", 0)
        with self.assertRaises(ValueError):
            alinhar("a", 3, "xx")


if __name__ == "__main__":
    unittest.main()
