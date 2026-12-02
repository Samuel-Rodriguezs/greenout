import sys
import unittest
from datetime import date, datetime
from pathlib import Path

sys.path.insert(0, str(Path(__file__).resolve().parent.parent / "python"))

from rel_data_ptbr import data_curta, data_extenso, formatar, ler_data, mes_ano


class TestDataPtBr(unittest.TestCase):
    def test_curta(self):
        self.assertEqual(data_curta(date(2024, 3, 5)), "05/03/2024")

    def test_extenso(self):
        self.assertEqual(data_extenso(date(2024, 3, 5)), "terça-feira, 5 de março de 2024")
        self.assertEqual(data_extenso(date(2023, 12, 31), False), "31 de dezembro de 2023")
        self.assertEqual(data_extenso(date(2024, 2, 29))[:6], "quinta")

    def test_mes_ano(self):
        self.assertEqual(mes_ano(date(2024, 1, 20)), "Janeiro/2024")

    def test_ler(self):
        self.assertEqual(ler_data("05/03/2024"), date(2024, 3, 5))
        self.assertEqual(ler_data(" 2024-03-05 "), date(2024, 3, 5))
        for ruim in ("31/02/2024", "abc", "2024/03/05"):
            with self.assertRaises(ValueError):
                ler_data(ruim)

    def test_formatar(self):
        d = date(2024, 3, 5)
        self.assertEqual(formatar(d, "dd/mm/aa"), "05/03/24")
        self.assertEqual(formatar(d, "dia, dd de mes de aaaa"), "terça-feira, 05 de março de 2024")
        self.assertEqual(formatar(d, "Mes"), "Março")

    def test_formatar_hora(self):
        dt = datetime(2024, 3, 5, 14, 7, 9)
        self.assertEqual(formatar(dt, "dd/mm/aaaa HH:MM:SS"), "05/03/2024 14:07:09")
        self.assertEqual(formatar(date(2024, 3, 5), "HH"), "HH")

    def test_ida_e_volta(self):
        d = date(1999, 12, 31)
        self.assertEqual(ler_data(data_curta(d)), d)


if __name__ == "__main__":
    unittest.main()
