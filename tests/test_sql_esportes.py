import sqlite3
import unittest
from pathlib import Path

SQL = Path(__file__).resolve().parent.parent / "sql" / "esportes"


def consulta(con, arquivo):
    return con.execute((SQL / arquivo).read_text()).fetchall()


class TestSQLEsportes(unittest.TestCase):
    def setUp(self):
        self.con = sqlite3.connect(":memory:")
        self.con.executescript((SQL / "00_schema.sql").read_text())

    def test_schema_carregado(self):
        self.assertEqual(self.con.execute("SELECT COUNT(*) FROM times").fetchone()[0], 6)
        self.assertEqual(self.con.execute("SELECT COUNT(*) FROM jogos").fetchone()[0], 15)

    def test_gols_batem_com_placares(self):
        divergentes = self.con.execute(
            "SELECT j.id FROM jogos j WHERE j.gols_mandante + j.gols_visitante <> "
            "(SELECT COUNT(*) FROM gols g WHERE g.jogo_id = j.id)").fetchall()
        self.assertEqual(divergentes, [])

    def test_classificacao(self):
        self.assertEqual(consulta(self.con, "01_classificacao.sql"), [('Aurora', 10, 3, 1, 1, 3), ('Dragoes', 7, 2, 1, 2, -1), ('Estrela', 7, 2, 1, 2, -1),
             ('Furacao', 6, 1, 3, 1, 0), ('Citadino', 5, 1, 2, 2, 0), ('Boreal', 5, 1, 2, 2, -1)])
