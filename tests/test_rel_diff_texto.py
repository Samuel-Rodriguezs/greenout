import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_diff_texto import diff_linhas, estatisticas, relatorio_diff


class TestDiffTexto(unittest.TestCase):
    def test_diff_basico(self):
        self.assertEqual(diff_linhas(["a", "b", "c"], ["a", "x", "c"]),
                         [(" ", "a"), ("-", "b"), ("+", "x"), (" ", "c")])

    def test_insercao_e_remocao_nas_pontas(self):
        self.assertEqual(diff_linhas([], ["a"]), [("+", "a")])
        self.assertEqual(diff_linhas(["a"], []), [("-", "a")])
        self.assertEqual(diff_linhas(["a", "b"], ["b", "c"]), [("-", "a"), (" ", "b"), ("+", "c")])

    def test_reconstrucao(self):
        a = "l1 l2 l3 l4 l5".split()
        b = "l1 l3 l4 novo l5 fim".split()
        d = diff_linhas(a, b)
        self.assertEqual([l for m, l in d if m != "+"], a)
        self.assertEqual([l for m, l in d if m != "-"], b)

    def test_relatorio_com_contexto(self):
        antes = "\n".join(f"linha{i}" for i in range(10))
        depois = antes.replace("linha5", "LINHA5")
        self.assertEqual(relatorio_diff(antes, depois).splitlines(), [
            "...", "  linha4", "- linha5", "+ LINHA5", "  linha6", "..."])

    def test_sem_diferencas(self):
        self.assertEqual(relatorio_diff("a\nb", "a\nb"), "(sem diferenças)")

    def test_estatisticas(self):
        self.assertEqual(estatisticas("a\nb\nc", "a\nc\nd"), {"adicionadas": 1, "removidas": 1, "iguais": 2})

    def test_contexto_negativo(self):
        with self.assertRaises(ValueError):
            relatorio_diff("a", "b", -1)


if __name__ == "__main__":
    unittest.main()
