import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_template import renderizar


class TestTemplate(unittest.TestCase):
    def test_variaveis(self):
        self.assertEqual(renderizar("Olá, {{ nome }}!", {"nome": "Ana"}), "Olá, Ana!")

    def test_caminho_e_indice(self):
        ctx = {"u": {"end": {"cidade": "Recife"}}, "l": [10, 20]}
        self.assertEqual(renderizar("{{u.end.cidade}} {{l.1}}", ctx), "Recife 20")

    def test_filtros(self):
        self.assertEqual(renderizar("{{ n | upper }}-{{ l | len }}", {"n": "ab", "l": [1, 2, 3]}), "AB-3")

    def test_for(self):
        t = "{% for x in xs %}[{{x}}]{% endfor %}"
        self.assertEqual(renderizar(t, {"xs": [1, 2, 3]}), "[1][2][3]")

    def test_for_aninhado(self):
        t = "{% for l in m %}{% for c in l %}{{c}}{% endfor %};{% endfor %}"
        self.assertEqual(renderizar(t, {"m": [[1, 2], [3]]}), "12;3;")

    def test_if_else(self):
        t = "{% if ok %}sim{% else %}não{% endif %}"
        self.assertEqual(renderizar(t, {"ok": 1}), "sim")
        self.assertEqual(renderizar(t, {"ok": 0}), "não")
        self.assertEqual(renderizar("{% if not ok %}x{% endif %}", {"ok": 0}), "x")

    def test_linhas_de_relatorio(self):
        t = "{% for i in itens %}{{ i.nome }}: {{ i.qtd }}\n{% endfor %}"
        out = renderizar(t, {"itens": [{"nome": "a", "qtd": 1}, {"nome": "b", "qtd": 2}]})
        self.assertEqual(out, "a: 1\nb: 2\n")

    def test_erros(self):
        with self.assertRaises(KeyError):
            renderizar("{{ falta }}", {})
        with self.assertRaises(ValueError):
            renderizar("{{ a | nada }}", {"a": 1})
        with self.assertRaises(ValueError):
            renderizar("{% for x in xs %}", {"xs": []})
        with self.assertRaises(ValueError):
            renderizar("{% foo %}", {})


if __name__ == "__main__":
    unittest.main()
