import sys
import unittest
from decimal import Decimal
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_numero_ptbr import abreviar, formatar_moeda, formatar_numero, formatar_percentual, ler_numero


class TestNumeroPtBr(unittest.TestCase):
    def test_formatar(self):
        self.assertEqual(formatar_numero(1234567.891), "1.234.567,89")
        self.assertEqual(formatar_numero(0.5), "0,50")
        self.assertEqual(formatar_numero(1000, 0), "1.000")
        self.assertEqual(formatar_numero(-1234.5), "-1.234,50")
        self.assertEqual(formatar_numero(999), "999,00")

    def test_arredondamento_half_up(self):
        self.assertEqual(formatar_numero(2.675, 2), "2,68")
        self.assertEqual(formatar_numero(0.005, 2), "0,01")

    def test_moeda(self):
        self.assertEqual(formatar_moeda(1234.5), "R$ 1.234,50")
        self.assertEqual(formatar_moeda(-10), "-R$ 10,00")
        self.assertEqual(formatar_moeda(3, "US$"), "US$ 3,00")

    def test_percentual(self):
        self.assertEqual(formatar_percentual(0.1234), "12,3%")
        self.assertEqual(formatar_percentual(1, 0), "100%")

    def test_ler(self):
        self.assertEqual(ler_numero("R$ 1.234,56"), Decimal("1234.56"))
        self.assertEqual(ler_numero("12,5%"), Decimal("12.5"))
        self.assertEqual(ler_numero("-7"), Decimal("-7"))
        with self.assertRaises(ValueError):
            ler_numero("abc")
        with self.assertRaises(ValueError):
            ler_numero("  ")

    def test_ida_e_volta(self):
        self.assertEqual(ler_numero(formatar_numero(9876543.21)), Decimal("9876543.21"))

    def test_abreviar(self):
        self.assertEqual(abreviar(1500), "1,5 mil")
        self.assertEqual(abreviar(2300000), "2,3 mi")
        self.assertEqual(abreviar(4_000_000_000), "4 bi")
        self.assertEqual(abreviar(950), "950")

    def test_casas_negativas(self):
        with self.assertRaises(ValueError):
            formatar_numero(1, -1)


if __name__ == "__main__":
    unittest.main()
