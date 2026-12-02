import sys
import unittest
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_extenso import extenso, reais_extenso


class TestExtenso(unittest.TestCase):
    def test_basicos(self):
        casos = {0: "zero", 7: "sete", 15: "quinze", 21: "vinte e um", 99: "noventa e nove",
                 100: "cem", 101: "cento e um", 342: "trezentos e quarenta e dois", 900: "novecentos"}
        for n, t in casos.items():
            self.assertEqual(extenso(n), t)

    def test_milhares(self):
        self.assertEqual(extenso(1000), "mil")
        self.assertEqual(extenso(1001), "mil e um")
        self.assertEqual(extenso(2500), "dois mil e quinhentos")
        self.assertEqual(extenso(21345), "vinte e um mil, trezentos e quarenta e cinco")
        self.assertEqual(extenso(100000), "cem mil")

    def test_milhoes(self):
        self.assertEqual(extenso(1_000_000), "um milhão")
        self.assertEqual(extenso(2_000_001), "dois milhões e um")
        self.assertEqual(extenso(1_234_567),
                         "um milhão, duzentos e trinta e quatro mil, quinhentos e sessenta e sete")

    def test_negativo_e_limites(self):
        self.assertEqual(extenso(-3), "menos três")
        self.assertEqual(extenso(999_999_999).split(",")[0], "novecentos e noventa e nove milhões")
        with self.assertRaises(ValueError):
            extenso(1_000_000_000)
        with self.assertRaises(TypeError):
            extenso(1.5)

    def test_reais(self):
        self.assertEqual(reais_extenso("1.00"), "um real")
        self.assertEqual(reais_extenso("2.01"), "dois reais e um centavo")
        self.assertEqual(reais_extenso("0.50"), "cinquenta centavos")
        self.assertEqual(reais_extenso(0), "zero reais")
        self.assertEqual(reais_extenso(1_000_000), "um milhão de reais")
        self.assertEqual(reais_extenso("-3.25"), "menos três reais e vinte e cinco centavos")


if __name__ == "__main__":
    unittest.main()
