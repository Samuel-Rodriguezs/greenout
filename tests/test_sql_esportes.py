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

    def test_artilharia(self):
        self.assertEqual(consulta(self.con, "02_artilharia.sql"), [('Hugo', 'Boreal', 6), ('Davi', 'Aurora', 3), ('Leo', 'Citadino', 3), ('Abel', 'Furacao', 2),
             ('Caio', 'Aurora', 2), ('Paulo', 'Dragoes', 2), ('Ugo', 'Estrela', 2), ('Vitor', 'Estrela', 2),
             ('Wesley', 'Estrela', 2), ('Zeca', 'Furacao', 2), ('Bruno', 'Furacao', 1), ('Cesar', 'Furacao', 1),
             ('Gil', 'Aurora', 1), ('Iago', 'Boreal', 1), ('Jonas', 'Boreal', 1), ('Marcos', 'Citadino', 1),
             ('Rafa', 'Dragoes', 1), ('Tiago', 'Dragoes', 1)])

    def test_ataque_e_defesa(self):
        self.assertEqual(consulta(self.con, "03_ataque_e_defesa.sql"), [('Boreal', 8, 9), ('Aurora', 6, 3), ('Furacao', 6, 6), ('Estrela', 6, 7), ('Citadino', 4, 4),
             ('Dragoes', 4, 5)])

    def test_maiores_goleadas(self):
        self.assertEqual(consulta(self.con, "04_maiores_goleadas.sql"), [(1, 'Estrela', 3, 1, 'Furacao'), (2, 'Dragoes', 1, 3, 'Furacao'), (3, 'Citadino', 2, 0, 'Estrela'),
             (4, 'Aurora', 2, 0, 'Estrela')])

    def test_jogos_sem_gols(self):
        self.assertEqual(consulta(self.con, "05_jogos_sem_gols.sql"), [(1, 'Citadino', 'Dragoes'), (4, 'Citadino', 'Furacao')])

    def test_pontos_mandante_visitante(self):
        self.assertEqual(consulta(self.con, "06_pontos_mandante_visitante.sql"), [('Aurora', 10, 0), ('Dragoes', 0, 7), ('Estrela', 3, 4), ('Furacao', 0, 6), ('Boreal', 5, 0),
             ('Citadino', 5, 0)])

    def test_pontos_acumulados_por_rodada(self):
        self.assertEqual(consulta(self.con, "07_pontos_acumulados_por_rodada.sql"), [('Aurora', 1, 3), ('Aurora', 2, 6), ('Aurora', 3, 6), ('Aurora', 4, 9), ('Aurora', 5, 10),
             ('Boreal', 1, 0), ('Boreal', 2, 1), ('Boreal', 3, 2), ('Boreal', 4, 2), ('Boreal', 5, 5),
             ('Citadino', 1, 1), ('Citadino', 2, 1), ('Citadino', 3, 4), ('Citadino', 4, 5), ('Citadino', 5, 5),
             ('Dragoes', 1, 1), ('Dragoes', 2, 1), ('Dragoes', 3, 4), ('Dragoes', 4, 7), ('Dragoes', 5, 7),
             ('Estrela', 1, 3), ('Estrela', 2, 4), ('Estrela', 3, 4), ('Estrela', 4, 4), ('Estrela', 5, 7),
             ('Furacao', 1, 0), ('Furacao', 2, 3), ('Furacao', 3, 4), ('Furacao', 4, 5), ('Furacao', 5, 6)])

    def test_lider_por_rodada(self):
        self.assertEqual(consulta(self.con, "08_lider_por_rodada.sql"), [(1, 'Estrela', 3, 2), (2, 'Aurora', 6, 2), (3, 'Aurora', 6, 1), (4, 'Aurora', 9, 3),
             (5, 'Aurora', 10, 3)])

    def test_sequencia_invicta(self):
        self.assertEqual(consulta(self.con, "09_sequencia_invicta.sql"), [('Furacao', 4), ('Aurora', 2), ('Boreal', 2), ('Citadino', 2), ('Dragoes', 2), ('Estrela', 2)])

    def test_maior_sequencia_de_vitorias(self):
        self.assertEqual(consulta(self.con, "10_maior_sequencia_de_vitorias.sql"), [('Aurora', 2, 1, 2), ('Dragoes', 2, 3, 4)])

    def test_artilheiro_por_time(self):
        self.assertEqual(consulta(self.con, "11_artilheiro_por_time.sql"), [('Boreal', 'Hugo', 6), ('Aurora', 'Davi', 3), ('Citadino', 'Leo', 3), ('Dragoes', 'Paulo', 2),
             ('Estrela', 'Ugo', 2), ('Furacao', 'Abel', 2)])

    def test_jogadores_sem_gol(self):
        self.assertEqual(consulta(self.con, "12_jogadores_sem_gol.sql"), [('Enzo', 'Aurora', 'meia'), ('Kleber', 'Boreal', 'zagueiro'), ('Nando', 'Citadino', 'meia'),
             ('Otavio', 'Citadino', 'zagueiro'), ('Sandro', 'Dragoes', 'meia'),
             ('Yuri', 'Estrela', 'zagueiro')])

    def test_gols_por_faixa_de_minuto(self):
        self.assertEqual(consulta(self.con, "13_gols_por_faixa_de_minuto.sql"), [('01-15', 4), ('16-30', 4), ('31-45', 6), ('46-60', 3), ('61-75', 6), ('76-90', 11)])

    def test_dobradinhas(self):
        self.assertEqual(consulta(self.con, "14_dobradinhas.sql"), [('Hugo', 14, 3), ('Hugo', 5, 2), ('Leo', 9, 2)])

    def test_penaltis_por_time(self):
        self.assertEqual(consulta(self.con, "15_penaltis_por_time.sql"), [('Furacao', 3, 6, 50.0), ('Citadino', 1, 4, 25.0)])

    def test_invictos_em_casa(self):
        self.assertEqual(consulta(self.con, "16_invictos_em_casa.sql"), [('Citadino',), ('Estrela',), ('Furacao',)])

    def test_media_de_gols_por_rodada(self):
        self.assertEqual(consulta(self.con, "17_media_de_gols_por_rodada.sql"), [(1, 3, 7, 2.33, 2.33), (2, 3, 9, 3.0, 2.67), (3, 3, 5, 1.67, 2.33), (4, 3, 5, 1.67, 1.67),
             (5, 3, 8, 2.67, 2.17)])

    def test_primeiro_gol_do_jogo(self):
        self.assertEqual(consulta(self.con, "18_primeiro_gol_do_jogo.sql"), [(1, 'Hugo', 'Boreal', 12), (3, 'Ugo', 'Estrela', 23), (4, 'Davi', 'Aurora', 81),
             (5, 'Hugo', 'Boreal', 23), (6, 'Zeca', 'Furacao', 12), (7, 'Tiago', 'Dragoes', 67),
             (8, 'Zeca', 'Furacao', 12), (9, 'Leo', 'Citadino', 58), (10, 'Davi', 'Aurora', 12),
             (11, 'Rafa', 'Dragoes', 23), (13, 'Abel', 'Furacao', 23), (14, 'Marcos', 'Citadino', 34),
             (15, 'Wesley', 'Estrela', 88)])

    def test_gols_nos_minutos_finais(self):
        self.assertEqual(consulta(self.con, "19_gols_nos_minutos_finais.sql"), [(1, 'Davi', 'Aurora', 88), (5, 'Vitor', 'Estrela', 90), (6, 'Abel', 'Furacao', 88),
             (8, 'Iago', 'Boreal', 88), (14, 'Hugo', 'Boreal', 90), (15, 'Wesley', 'Estrela', 88)])

    def test_times_com_mais_empates(self):
        self.assertEqual(consulta(self.con, "20_times_com_mais_empates.sql"), [('Furacao', 3, 5, 60.0), ('Boreal', 2, 5, 40.0), ('Citadino', 2, 5, 40.0), ('Aurora', 1, 5, 20.0),
             ('Dragoes', 1, 5, 20.0), ('Estrela', 1, 5, 20.0)])

    def test_campanha_da_aurora(self):
        self.assertEqual(consulta(self.con, "21_campanha_da_aurora.sql"), [(1, 'Boreal', 2, 1), (2, 'Citadino', 1, 0), (3, 'Dragoes', 0, 1), (4, 'Estrela', 2, 0),
             (5, 'Furacao', 1, 1)])
