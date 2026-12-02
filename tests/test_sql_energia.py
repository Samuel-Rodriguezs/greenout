import sqlite3
import unittest
from pathlib import Path

SQL = Path(__file__).resolve().parent.parent / "sql" / "energia"


def consulta(con, arquivo):
    return con.execute((SQL / arquivo).read_text()).fetchall()


class TestSQLEnergia(unittest.TestCase):
    def setUp(self):
        self.con = sqlite3.connect(":memory:")
        self.con.executescript((SQL / "00_schema.sql").read_text())

    def test_schema_carregado(self):
        n = self.con.execute("SELECT COUNT(*) FROM usinas").fetchone()[0]
        self.assertEqual(n, 6)
        n = self.con.execute("SELECT COUNT(*) FROM medicoes").fetchone()[0]
        self.assertEqual(n, 54)
        n = self.con.execute("SELECT COUNT(*) FROM consumo").fetchone()[0]
        self.assertEqual(n, 24)

    def test_geracao_por_usina(self):
        self.assertEqual(consulta(self.con, "01_geracao_por_usina.sql"), [
            ('Rio Grande', 6840),
            ('Angra Beta', 5445),
            ('Ventos do Sul', 626),
            ('Biomassa Norte', 381),
            ('Sol do Sertao', 306),
            ('Pampa Solar', 234),
        ])

    def test_geracao_por_tipo(self):
        self.assertEqual(consulta(self.con, "02_geracao_por_tipo.sql"), [
            ('hidreletrica', 1, 6840, 760.0),
            ('nuclear', 1, 5445, 605.0),
            ('eolica', 1, 626, 69.6),
            ('solar', 2, 540, 30.0),
            ('biomassa', 1, 381, 42.3),
        ])

    def test_fator_de_capacidade(self):
        self.assertEqual(consulta(self.con, "03_fator_de_capacidade.sql"), [
            ('Angra Beta', 640, 5445, 94.5),
            ('Rio Grande', 900, 6840, 84.4),
            ('Biomassa Norte', 60, 381, 70.6),
            ('Ventos do Sul', 200, 626, 34.8),
            ('Pampa Solar', 90, 234, 28.9),
            ('Sol do Sertao', 120, 306, 28.3),
        ])

    def test_pico_por_usina(self):
        self.assertEqual(consulta(self.con, "04_pico_por_usina.sql"), [
            ('Rio Grande', '2025-03-01', 12, 820),
            ('Angra Beta', '2025-03-01', 12, 610),
            ('Sol do Sertao', '2025-03-02', 12, 93),
            ('Ventos do Sul', '2025-03-02', 12, 82),
            ('Pampa Solar', '2025-03-01', 12, 74),
            ('Biomassa Norte', '2025-03-03', 12, 50),
        ])

    def test_pico_do_sistema_por_dia(self):
        self.assertEqual(consulta(self.con, "05_pico_do_sistema_por_dia.sql"), [
            ('2025-03-01', 12, 1709),
            ('2025-03-02', 12, 1718),
            ('2025-03-03', 12, 1716),
        ])

    def test_ranking_por_regiao(self):
        self.assertEqual(consulta(self.con, "06_ranking_por_regiao.sql"), [
            ('N', 'Biomassa Norte', 381, 1),
            ('NE', 'Sol do Sertao', 306, 1),
            ('S', 'Ventos do Sul', 626, 1),
            ('S', 'Pampa Solar', 234, 2),
            ('SE', 'Rio Grande', 6840, 1),
            ('SE', 'Angra Beta', 5445, 2),
        ])

    def test_usinas_sem_manutencao(self):
        self.assertEqual(consulta(self.con, "07_usinas_sem_manutencao.sql"), [
            ('Biomassa Norte', 'biomassa'),
            ('Pampa Solar', 'solar'),
        ])

    def test_medicoes_em_manutencao(self):
        self.assertEqual(consulta(self.con, "08_medicoes_em_manutencao.sql"), [
            ('Angra Beta', 'recarga de combustivel', 6, 3630),
            ('Rio Grande', 'troca de turbina', 6, 4560),
            ('Sol do Sertao', 'limpeza de paineis', 3, 101),
            ('Ventos do Sul', 'lubrificacao', 3, 212),
        ])

    def test_consumo_por_classe(self):
        self.assertEqual(consulta(self.con, "09_consumo_por_classe.sql"), [
            ('industrial', 2, 62200, 7775.0),
            ('comercial', 2, 10480, 1310.0),
            ('residencial', 2, 1660, 207.5),
        ])

    def test_consumo_acumulado(self):
        self.assertEqual(consulta(self.con, "10_consumo_acumulado.sql"), [
            ('Casa Lima', '2025-01', 180, 180),
            ('Casa Lima', '2025-02', 210, 390),
            ('Casa Lima', '2025-03', 310, 700),
            ('Casa Lima', '2025-04', 150, 850),
            ('Casa Silva', '2025-01', 90, 90),
            ('Casa Silva', '2025-02', 120, 210),
            ('Casa Silva', '2025-03', 260, 470),
            ('Casa Silva', '2025-04', 340, 810),
            ('Fabrica Textil', '2025-01', 6400, 6400),
            ('Fabrica Textil', '2025-02', 6000, 12400),
            ('Fabrica Textil', '2025-03', 7200, 19600),
            ('Fabrica Textil', '2025-04', 6900, 26500),
            ('Mercado Central', '2025-01', 1500, 1500),
            ('Mercado Central', '2025-02', 1400, 2900),
            ('Mercado Central', '2025-03', 1700, 4600),
            ('Mercado Central', '2025-04', 1650, 6250),
            ('Metalurgica Aco', '2025-01', 8200, 8200),
            ('Metalurgica Aco', '2025-02', 9100, 17300),
            ('Metalurgica Aco', '2025-03', 8800, 26100),
            ('Metalurgica Aco', '2025-04', 9600, 35700),
            ('Padaria Pao Quente', '2025-01', 950, 950),
            ('Padaria Pao Quente', '2025-02', 1100, 2050),
            ('Padaria Pao Quente', '2025-03', 980, 3030),
            ('Padaria Pao Quente', '2025-04', 1200, 4230),
        ])

    def test_variacao_mensal(self):
        self.assertEqual(consulta(self.con, "11_variacao_mensal.sql"), [
            ('Casa Lima', '2025-02', 210, 16.7),
            ('Casa Lima', '2025-03', 310, 47.6),
            ('Casa Lima', '2025-04', 150, -51.6),
            ('Casa Silva', '2025-02', 120, 33.3),
            ('Casa Silva', '2025-03', 260, 116.7),
            ('Casa Silva', '2025-04', 340, 30.8),
            ('Fabrica Textil', '2025-02', 6000, -6.3),
            ('Fabrica Textil', '2025-03', 7200, 20.0),
            ('Fabrica Textil', '2025-04', 6900, -4.2),
            ('Mercado Central', '2025-02', 1400, -6.7),
            ('Mercado Central', '2025-03', 1700, 21.4),
            ('Mercado Central', '2025-04', 1650, -2.9),
            ('Metalurgica Aco', '2025-02', 9100, 11.0),
            ('Metalurgica Aco', '2025-03', 8800, -3.3),
            ('Metalurgica Aco', '2025-04', 9600, 9.1),
            ('Padaria Pao Quente', '2025-02', 1100, 15.8),
            ('Padaria Pao Quente', '2025-03', 980, -10.9),
            ('Padaria Pao Quente', '2025-04', 1200, 22.4),
        ])

    def test_faixa_de_consumo(self):
        self.assertEqual(consulta(self.con, "12_faixa_de_consumo.sql"), [
            ('2025-01', 2, 2, 2),
            ('2025-02', 2, 2, 2),
            ('2025-03', 2, 2, 2),
            ('2025-04', 2, 2, 2),
        ])

    def test_fatura_por_faixa(self):
        self.assertEqual(consulta(self.con, "13_fatura_por_faixa.sql"), [
            ('Metalurgica Aco', 8800, 4970.0),
            ('Fabrica Textil', 7200, 3930.0),
            ('Mercado Central', 1700, 1365.0),
            ('Padaria Pao Quente', 980, 686.0),
            ('Casa Lima', 310, 241.5),
            ('Casa Silva', 260, 196.0),
        ])

    def test_maior_consumidor_por_classe(self):
        self.assertEqual(consulta(self.con, "14_maior_consumidor_por_classe.sql"), [
            ('comercial', 'Mercado Central', 6250),
            ('industrial', 'Metalurgica Aco', 35700),
            ('residencial', 'Casa Lima', 850),
        ])

    def test_media_movel_consumo(self):
        self.assertEqual(consulta(self.con, "15_media_movel_consumo.sql"), [
            ('Casa Lima', '2025-01', 180, 180.0),
            ('Casa Lima', '2025-02', 210, 195.0),
            ('Casa Lima', '2025-03', 310, 260.0),
            ('Casa Lima', '2025-04', 150, 230.0),
            ('Casa Silva', '2025-01', 90, 90.0),
            ('Casa Silva', '2025-02', 120, 105.0),
            ('Casa Silva', '2025-03', 260, 190.0),
            ('Casa Silva', '2025-04', 340, 300.0),
            ('Fabrica Textil', '2025-01', 6400, 6400.0),
            ('Fabrica Textil', '2025-02', 6000, 6200.0),
            ('Fabrica Textil', '2025-03', 7200, 6600.0),
            ('Fabrica Textil', '2025-04', 6900, 7050.0),
            ('Mercado Central', '2025-01', 1500, 1500.0),
            ('Mercado Central', '2025-02', 1400, 1450.0),
            ('Mercado Central', '2025-03', 1700, 1550.0),
            ('Mercado Central', '2025-04', 1650, 1675.0),
            ('Metalurgica Aco', '2025-01', 8200, 8200.0),
            ('Metalurgica Aco', '2025-02', 9100, 8650.0),
            ('Metalurgica Aco', '2025-03', 8800, 8950.0),
            ('Metalurgica Aco', '2025-04', 9600, 9200.0),
            ('Padaria Pao Quente', '2025-01', 950, 950.0),
            ('Padaria Pao Quente', '2025-02', 1100, 1025.0),
            ('Padaria Pao Quente', '2025-03', 980, 1040.0),
            ('Padaria Pao Quente', '2025-04', 1200, 1090.0),
        ])

    def test_acima_da_media_da_classe(self):
        self.assertEqual(consulta(self.con, "16_acima_da_media_da_classe.sql"), [
            ('Casa Lima', '2025-02', 210),
            ('Casa Lima', '2025-03', 310),
            ('Casa Silva', '2025-03', 260),
            ('Casa Silva', '2025-04', 340),
            ('Mercado Central', '2025-01', 1500),
            ('Mercado Central', '2025-02', 1400),
            ('Mercado Central', '2025-03', 1700),
            ('Mercado Central', '2025-04', 1650),
            ('Metalurgica Aco', '2025-01', 8200),
            ('Metalurgica Aco', '2025-02', 9100),
            ('Metalurgica Aco', '2025-03', 8800),
            ('Metalurgica Aco', '2025-04', 9600),
        ])

    def test_geracao_por_hora_por_tipo(self):
        self.assertEqual(consulta(self.con, "17_geracao_por_hora_por_tipo.sql"), [
            ('biomassa', 121, 135, 125),
            ('eolica', 176, 235, 215),
            ('hidreletrica', 2100, 2460, 2280),
            ('nuclear', 1800, 1830, 1815),
            ('solar', 0, 483, 57),
        ])

    def test_consumo_sempre_crescente(self):
        self.assertEqual(consulta(self.con, "18_consumo_sempre_crescente.sql"), [
            ('Casa Silva',),
        ])

    def test_calendario_de_geracao(self):
        self.assertEqual(consulta(self.con, "19_calendario_de_geracao.sql"), [
            ('2025-03-01', 18, 4612),
            ('2025-03-02', 18, 4607),
            ('2025-03-03', 18, 4613),
            ('2025-03-04', 0, 0),
            ('2025-03-05', 0, 0),
        ])

    def test_participacao_por_tipo(self):
        self.assertEqual(consulta(self.con, "20_participacao_por_tipo.sql"), [
            ('hidreletrica', 6840, 49.5),
            ('nuclear', 5445, 39.4),
            ('eolica', 626, 4.5),
            ('solar', 540, 3.9),
            ('biomassa', 381, 2.8),
        ])

    def test_tarifa_media_efetiva(self):
        self.assertEqual(consulta(self.con, "21_tarifa_media_efetiva.sql"), [
            ('Casa Silva', 340, 276.0, 0.8118, 1),
            ('Mercado Central', 1650, 1317.5, 0.7985, 2),
            ('Padaria Pao Quente', 1200, 890.0, 0.7417, 3),
            ('Casa Lima', 150, 102.5, 0.6833, 4),
            ('Metalurgica Aco', 9600, 5490.0, 0.5719, 5),
            ('Fabrica Textil', 6900, 3735.0, 0.5413, 6),
        ])
