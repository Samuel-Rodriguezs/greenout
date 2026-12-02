import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_sparkline import resumo_sparkline, sparkline, tendencia


class TestSparkline(unittest.TestCase):
    def test_escala_completa(self):
        self.assertEqual(sparkline(list(range(8))), "▁▂▃▄▅▆▇█")

    def test_extremos(self):
        self.assertEqual(sparkline([1, 5, 1]), "▁█▁")

    def test_constante_e_vazio(self):
        self.assertEqual(sparkline([3, 3, 3]), "▁▁▁")
        self.assertEqual(sparkline([]), "")

    def test_limites_fixos_com_clamp(self):
        self.assertEqual(sparkline([-10, 0, 5, 100], minimo=0, maximo=5), "▁▁██")
        with self.assertRaises(ValueError):
            sparkline([1], minimo=5, maximo=1)

    def test_tendencia(self):
        self.assertEqual(tendencia([1, 2, 3, 4]), "alta")
        self.assertEqual(tendencia([4, 3, 2, 1]), "baixa")
        self.assertEqual(tendencia([2, 2, 2]), "estável")
        self.assertEqual(tendencia([9]), "estável")

    def test_resumo(self):
        self.assertEqual(resumo_sparkline("cpu", [0, 7]), "cpu: ▁█ min=0 max=7 (alta)")
        self.assertEqual(resumo_sparkline("x", []), "x: (sem dados)")


if __name__ == "__main__":
    unittest.main()
