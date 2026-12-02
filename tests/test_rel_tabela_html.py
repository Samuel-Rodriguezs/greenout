import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_tabela_html import tabela_html


class TestTabelaHtml(unittest.TestCase):
    def test_estrutura(self):
        h = tabela_html(["A", "B"], [[1, 2]])
        self.assertEqual(h.splitlines()[0], "<table>")
        self.assertIn("  <thead>", h)
        self.assertIn("      <th>A</th>", h)
        self.assertIn("      <td>2</td>", h)
        self.assertTrue(h.endswith("</table>"))

    def test_escape(self):
        h = tabela_html(["<b>"], [["a & b"]])
        self.assertIn("&lt;b&gt;", h)
        self.assertIn("a &amp; b", h)

    def test_legenda_classe_alinhamento(self):
        h = tabela_html(["N"], [[1]], legenda="Vendas", classe='t"x', alinhamentos=["dir"])
        self.assertIn("<caption>Vendas</caption>", h)
        self.assertIn('class="t&quot;x"', h)
        self.assertIn('<td style="text-align: right">1</td>', h)

    def test_erros(self):
        with self.assertRaises(ValueError):
            tabela_html(["a"], [[1, 2]])
        with self.assertRaises(ValueError):
            tabela_html(["a"], [], alinhamentos=["x"])
        with self.assertRaises(ValueError):
            tabela_html(["a"], [], alinhamentos=["esq", "dir"])


if __name__ == "__main__":
    unittest.main()
