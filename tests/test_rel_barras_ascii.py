import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_barras_ascii import barras_ascii


class TestBarrasAscii(unittest.TestCase):
    def test_proporcional(self):
        g = barras_ascii({"a": 10, "bb": 5}, largura=10)
        self.assertEqual(g.splitlines(), [
            "a  | ########## 10",
            "bb | #####      5",
        ])

    def test_sem_valor_e_char(self):
        g = barras_ascii({"x": 2, "y": 1}, largura=4, char="*", mostrar_valor=False)
        self.assertEqual(g.splitlines(), ["x | ****", "y | **"])

    def test_minimo_uma_barra(self):
        g = barras_ascii({"a": 1000, "b": 1}, largura=10, mostrar_valor=False)
        self.assertEqual(g.splitlines()[1], "b | #")

    def test_zeros_e_vazio(self):
        self.assertEqual(barras_ascii({"a": 0}, largura=5, mostrar_valor=False), "a |")
        self.assertEqual(barras_ascii({}), "")

    def test_erros(self):
        with self.assertRaises(ValueError):
            barras_ascii({"a": -1})
        with self.assertRaises(ValueError):
            barras_ascii({"a": 1}, largura=0)
        with self.assertRaises(ValueError):
            barras_ascii({"a": 1}, char="ab")


if __name__ == "__main__":
    unittest.main()
