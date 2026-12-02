import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_agrupar_resumo import agrupar, relatorio_texto, total_geral

VENDAS = [
    {"regiao": "Sul", "valor": 10},
    {"regiao": "Norte", "valor": 5},
    {"regiao": "Sul", "valor": 30},
    {"regiao": "Norte", "valor": 7},
    {"regiao": "Leste", "valor": 4},
]


class TestAgruparResumo(unittest.TestCase):
    def test_agrupar(self):
        r = agrupar(VENDAS, "regiao", "valor")
        self.assertEqual(list(r), ["Leste", "Norte", "Sul"])
        self.assertEqual(r["Sul"], {"soma": 40, "media": 20, "contagem": 2})
        self.assertEqual(r["Norte"]["soma"], 12)

    def test_outras_agregacoes(self):
        r = agrupar(VENDAS, "regiao", "valor", ("min", "max"))
        self.assertEqual(r["Sul"], {"min": 10, "max": 30})

    def test_total(self):
        r = agrupar(VENDAS, "regiao", "valor")
        self.assertEqual(total_geral(r), 56)
        self.assertEqual(total_geral(r, "contagem"), 5)

    def test_agregacao_invalida(self):
        with self.assertRaises(ValueError):
            agrupar(VENDAS, "regiao", "valor", ("mediana",))

    def test_relatorio(self):
        r = agrupar(VENDAS, "regiao", "valor", ("soma", "contagem"))
        self.assertEqual(relatorio_texto(r, "região").splitlines(), [
            "região  soma  contagem",
            "------  ----  --------",
            "Leste      4         1",
            "Norte     12         2",
            "Sul       40         2",
        ])

    def test_vazio(self):
        self.assertEqual(agrupar([], "a", "b"), {})
        self.assertEqual(relatorio_texto({}), "(sem dados)")


if __name__ == "__main__":
    unittest.main()
