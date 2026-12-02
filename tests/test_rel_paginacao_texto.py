import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_paginacao_texto import paginar, paginar_texto, quebrar_linhas


class TestPaginacaoTexto(unittest.TestCase):
    def test_quebrar(self):
        self.assertEqual(quebrar_linhas("um dois tres quatro", 9), ["um dois", "tres", "quatro"])

    def test_paragrafos_preservados(self):
        self.assertEqual(quebrar_linhas("a b\n\nc", 10), ["a b", "", "c"])

    def test_palavra_longa_cortada(self):
        self.assertEqual(quebrar_linhas("abcdefgh x", 3), ["abc", "def", "gh", "x"])

    def test_nunca_excede_largura(self):
        texto = "o rato roeu a roupa do rei de Roma " * 5
        for l in quebrar_linhas(texto, 12):
            self.assertLessEqual(len(l), 12)

    def test_paginar(self):
        self.assertEqual(paginar(list("abcde"), 2), [["a", "b"], ["c", "d"], ["e"]])
        self.assertEqual(paginar([], 3), [])

    def test_paginar_texto(self):
        ps = paginar_texto("a b c d e f", largura=3, linhas_por_pagina=1, cabecalho="T")
        self.assertEqual(len(ps), 3)
        self.assertEqual(ps[0].splitlines(), [" T", "---", "a b", "---", "Página 1/3"])

    def test_rodape(self):
        ps = paginar_texto("x " * 30, largura=20, linhas_por_pagina=2)
        self.assertTrue(ps[-1].endswith(f"Página {len(ps)}/{len(ps)}"))
        self.assertIn("Página 1/", ps[0])

    def test_texto_vazio_uma_pagina(self):
        self.assertEqual(len(paginar_texto("", 10, 5)), 1)

    def test_erros(self):
        with self.assertRaises(ValueError):
            quebrar_linhas("a", 0)
        with self.assertRaises(ValueError):
            paginar(["a"], 0)


if __name__ == "__main__":
    unittest.main()
