-- Esportes: campeonato de pontos corridos com 6 times, 5 rodadas, jogadores e gols.
CREATE TABLE times (id INTEGER PRIMARY KEY, nome TEXT NOT NULL, cidade TEXT NOT NULL);
CREATE TABLE jogadores (id INTEGER PRIMARY KEY, nome TEXT NOT NULL, time_id INTEGER NOT NULL REFERENCES times(id), posicao TEXT NOT NULL);
CREATE TABLE jogos (id INTEGER PRIMARY KEY, rodada INTEGER NOT NULL, data TEXT NOT NULL,
  mandante_id INTEGER NOT NULL REFERENCES times(id), visitante_id INTEGER NOT NULL REFERENCES times(id),
  gols_mandante INTEGER NOT NULL, gols_visitante INTEGER NOT NULL);
CREATE TABLE gols (id INTEGER PRIMARY KEY, jogo_id INTEGER NOT NULL REFERENCES jogos(id),
  jogador_id INTEGER NOT NULL REFERENCES jogadores(id), minuto INTEGER NOT NULL, penalti INTEGER NOT NULL DEFAULT 0);

INSERT INTO times VALUES
 (1,'Aurora','Recife'),(2,'Boreal','Natal'),(3,'Citadino','Curitiba'),(4,'Dragoes','Manaus'),(5,'Estrela','Salvador'),(6,'Furacao','Belem');
INSERT INTO jogadores VALUES
 (1,'Caio',1,'atacante'),(2,'Davi',1,'atacante'),(3,'Enzo',1,'meia'),(4,'Gil',1,'zagueiro'),
 (5,'Hugo',2,'atacante'),(6,'Iago',2,'atacante'),(7,'Jonas',2,'meia'),(8,'Kleber',2,'zagueiro'),
 (9,'Leo',3,'atacante'),(10,'Marcos',3,'atacante'),(11,'Nando',3,'meia'),(12,'Otavio',3,'zagueiro'),
 (13,'Paulo',4,'atacante'),(14,'Rafa',4,'atacante'),(15,'Sandro',4,'meia'),(16,'Tiago',4,'zagueiro'),
 (17,'Ugo',5,'atacante'),(18,'Vitor',5,'atacante'),(19,'Wesley',5,'meia'),(20,'Yuri',5,'zagueiro'),
 (21,'Zeca',6,'atacante'),(22,'Abel',6,'atacante'),(23,'Bruno',6,'meia'),(24,'Cesar',6,'zagueiro');
INSERT INTO jogos VALUES
 (1,1,'2025-03-02',1,2,2,1),(2,1,'2025-03-02',3,4,0,0),(3,1,'2025-03-02',5,6,3,1),
 (4,2,'2025-03-09',1,3,1,0),(5,2,'2025-03-09',2,5,2,2),(6,2,'2025-03-09',4,6,1,3),
 (7,3,'2025-03-16',1,4,0,1),(8,3,'2025-03-16',2,6,1,1),(9,3,'2025-03-16',3,5,2,0),
 (10,4,'2025-03-23',1,5,2,0),(11,4,'2025-03-23',2,4,1,2),(12,4,'2025-03-23',3,6,0,0),
 (13,5,'2025-03-30',1,6,1,1),(14,5,'2025-03-30',2,3,3,2),(15,5,'2025-03-30',4,5,0,1);
INSERT INTO gols VALUES
 (1,1,1,67,0),(2,1,2,88,0),(3,1,5,12,0),(4,3,19,58,0),(5,3,18,81,0),
 (6,3,17,23,0),(7,3,24,45,1),(8,4,2,81,0),(9,5,5,23,0),(10,5,5,45,0),
 (11,5,17,73,0),(12,5,18,90,0),(13,6,13,34,0),(14,6,23,67,1),(15,6,22,88,0),
 (16,6,21,12,0),(17,7,16,67,0),(18,8,6,88,0),(19,8,21,12,0),(20,9,9,58,0),
 (21,9,9,81,1),(22,10,2,12,0),(23,10,1,58,0),(24,11,7,81,0),(25,11,14,23,0),
 (26,11,13,45,0),(27,13,4,81,0),(28,13,22,23,1),(29,14,5,45,0),(30,14,5,73,0),
 (31,14,5,90,0),(32,14,10,34,0),(33,14,9,67,0),(34,15,19,88,0);
