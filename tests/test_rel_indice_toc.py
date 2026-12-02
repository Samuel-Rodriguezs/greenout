import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_indice_toc import ancora, extrair_titulos, gerar_toc

DOC = """# Relatório
texto
## Introdução
### Contexto
## Resultados
```
# comentário, não é título
```
## Introdução
"""


class TestIndiceToc(unittest.TestCase):
    def test_ancora(self):
        self.assertEqual(ancora("Introdução ao Tema!"), "introducao-ao-tema")
        self.assertEqual(ancora("  A  B "), "a-b")

    def test_extrair_ignora_codigo(self):
        self.assertEqual(extrair_titulos(DOC), [
            (1, "Relatório"), (2, "Introdução"), (3, "Contexto"), (2, "Resultados"), (2, "Introdução")])

    def test_toc(self):
        self.assertEqual(gerar_toc(DOC).splitlines(), [
            "- [Relatório](#relatorio)",
            "  - [Introdução](#introducao)",
            "    - [Contexto](#contexto)",
            "  - [Resultados](#resultados)",
            "  - [Introdução](#introducao-1)",
        ])

    def test_numerado(self):
        linhas = gerar_toc(DOC, numerar=True).splitlines()
        self.assertEqual(linhas[0], "- 1. [Relatório](#relatorio)")
        self.assertEqual(linhas[2], "    - 1.1.1. [Contexto](#contexto)")
        self.assertEqual(linhas[4], "  - 1.3. [Introdução](#introducao-1)")

    def test_nivel_max_e_vazio(self):
        self.assertNotIn("Contexto", gerar_toc(DOC, nivel_max=2))
        self.assertEqual(gerar_toc("sem títulos"), "")

    def test_base_nao_comeca_em_1(self):
        self.assertEqual(gerar_toc("## A\n### B").splitlines(), ["- [A](#a)", "  - [B](#b)"])


if __name__ == "__main__":
    unittest.main()
