import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_markdown_html import markdown_para_html


class TestMarkdownHtml(unittest.TestCase):
    def test_titulo_e_paragrafo(self):
        self.assertEqual(markdown_para_html("# Olá\n\nlinha um\nlinha dois"),
                         "<h1>Olá</h1>\n<p>linha um linha dois</p>")

    def test_inline(self):
        self.assertEqual(markdown_para_html("**forte**, *itálico*, `a*b*` e [site](http://x.com)"),
                         '<p><strong>forte</strong>, <em>itálico</em>, <code>a*b*</code> e '
                         '<a href="http://x.com">site</a></p>')

    def test_listas(self):
        self.assertEqual(markdown_para_html("- a\n- b\n\n1. x\n2. y"),
                         "<ul><li>a</li><li>b</li></ul>\n<ol><li>x</li><li>y</li></ol>")

    def test_lista_troca_de_tipo_sem_linha_em_branco(self):
        self.assertEqual(markdown_para_html("- a\n1. b"), "<ul><li>a</li></ul>\n<ol><li>b</li></ol>")

    def test_codigo_nao_interpreta(self):
        self.assertEqual(markdown_para_html("```\n# nao titulo <b>\n```"),
                         "<pre><code># nao titulo &lt;b&gt;</code></pre>")

    def test_escape_html(self):
        self.assertEqual(markdown_para_html("a < b & c"), "<p>a &lt; b &amp; c</p>")

    def test_codigo_aberto(self):
        with self.assertRaises(ValueError):
            markdown_para_html("```\nabc")

    def test_vazio(self):
        self.assertEqual(markdown_para_html(""), "")


if __name__ == "__main__":
    unittest.main()
