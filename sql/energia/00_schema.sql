-- Energia: usinas, medições horárias de geração, consumidores, consumo mensal, faixas de tarifa e manutenções.
CREATE TABLE usinas (id INTEGER PRIMARY KEY, nome TEXT NOT NULL, tipo TEXT NOT NULL, regiao TEXT NOT NULL, capacidade_mw INTEGER NOT NULL);
CREATE TABLE medicoes (id INTEGER PRIMARY KEY, usina_id INTEGER REFERENCES usinas(id), data TEXT NOT NULL, hora INTEGER NOT NULL, mwh INTEGER NOT NULL);
CREATE TABLE consumidores (id INTEGER PRIMARY KEY, nome TEXT NOT NULL, classe TEXT NOT NULL, regiao TEXT NOT NULL);
CREATE TABLE consumo (id INTEGER PRIMARY KEY, consumidor_id INTEGER REFERENCES consumidores(id), mes TEXT NOT NULL, kwh INTEGER NOT NULL);
CREATE TABLE faixas_tarifa (id INTEGER PRIMARY KEY, classe TEXT NOT NULL, de_kwh INTEGER NOT NULL, ate_kwh INTEGER, preco_kwh REAL NOT NULL);
CREATE TABLE manutencoes (id INTEGER PRIMARY KEY, usina_id INTEGER REFERENCES usinas(id), inicio TEXT NOT NULL, fim TEXT NOT NULL, motivo TEXT);

INSERT INTO usinas VALUES
 (1, 'Sol do Sertao', 'solar', 'NE', 120),
 (2, 'Ventos do Sul', 'eolica', 'S', 200),
 (3, 'Rio Grande', 'hidreletrica', 'SE', 900),
 (4, 'Biomassa Norte', 'biomassa', 'N', 60),
 (5, 'Angra Beta', 'nuclear', 'SE', 640),
 (6, 'Pampa Solar', 'solar', 'S', 90);
INSERT INTO medicoes VALUES
 (1, 1, '2025-03-01', 6, 0),(2, 1, '2025-03-01', 12, 88),(3, 1, '2025-03-01', 18, 15),(4, 2, '2025-03-01', 6, 61),
 (5, 2, '2025-03-01', 12, 77),(6, 2, '2025-03-01', 18, 74),(7, 3, '2025-03-01', 6, 700),(8, 3, '2025-03-01', 12, 820),
 (9, 3, '2025-03-01', 18, 760),(10, 4, '2025-03-01', 6, 39),(11, 4, '2025-03-01', 12, 40),(12, 4, '2025-03-01', 18, 44),
 (13, 5, '2025-03-01', 6, 600),(14, 5, '2025-03-01', 12, 610),(15, 5, '2025-03-01', 18, 605),(16, 6, '2025-03-01', 6, 0),
 (17, 6, '2025-03-01', 12, 74),(18, 6, '2025-03-01', 18, 5),(19, 1, '2025-03-02', 6, 0),(20, 1, '2025-03-02', 12, 93),
 (21, 1, '2025-03-02', 18, 9),(22, 2, '2025-03-02', 6, 55),(23, 2, '2025-03-02', 12, 82),(24, 2, '2025-03-02', 18, 68),
 (25, 3, '2025-03-02', 6, 700),(26, 3, '2025-03-02', 12, 820),(27, 3, '2025-03-02', 18, 760),(28, 4, '2025-03-02', 6, 44),
 (29, 4, '2025-03-02', 12, 45),(30, 4, '2025-03-02', 18, 38),(31, 5, '2025-03-02', 6, 600),(32, 5, '2025-03-02', 12, 610),
 (33, 5, '2025-03-02', 18, 605),(34, 6, '2025-03-02', 6, 0),(35, 6, '2025-03-02', 12, 68),(36, 6, '2025-03-02', 18, 10),
 (37, 1, '2025-03-03', 6, 0),(38, 1, '2025-03-03', 12, 87),(39, 1, '2025-03-03', 18, 14),(40, 2, '2025-03-03', 6, 60),
 (41, 2, '2025-03-03', 12, 76),(42, 2, '2025-03-03', 18, 73),(43, 3, '2025-03-03', 6, 700),(44, 3, '2025-03-03', 12, 820),
 (45, 3, '2025-03-03', 18, 760),(46, 4, '2025-03-03', 6, 38),(47, 4, '2025-03-03', 12, 50),(48, 4, '2025-03-03', 18, 43),
 (49, 5, '2025-03-03', 6, 600),(50, 5, '2025-03-03', 12, 610),(51, 5, '2025-03-03', 18, 605),(52, 6, '2025-03-03', 6, 0),
 (53, 6, '2025-03-03', 12, 73),(54, 6, '2025-03-03', 18, 4);
INSERT INTO consumidores VALUES
 (1, 'Casa Silva', 'residencial', 'SE'),
 (2, 'Casa Lima', 'residencial', 'NE'),
 (3, 'Padaria Pao Quente', 'comercial', 'SE'),
 (4, 'Mercado Central', 'comercial', 'S'),
 (5, 'Metalurgica Aco', 'industrial', 'SE'),
 (6, 'Fabrica Textil', 'industrial', 'NE');
INSERT INTO consumo VALUES
 (1, 1, '2025-01', 90),(2, 1, '2025-02', 120),(3, 1, '2025-03', 260),(4, 1, '2025-04', 340),
 (5, 2, '2025-01', 180),(6, 2, '2025-02', 210),(7, 2, '2025-03', 310),(8, 2, '2025-04', 150),
 (9, 3, '2025-01', 950),(10, 3, '2025-02', 1100),(11, 3, '2025-03', 980),(12, 3, '2025-04', 1200),
 (13, 4, '2025-01', 1500),(14, 4, '2025-02', 1400),(15, 4, '2025-03', 1700),(16, 4, '2025-04', 1650),
 (17, 5, '2025-01', 8200),(18, 5, '2025-02', 9100),(19, 5, '2025-03', 8800),(20, 5, '2025-04', 9600),
 (21, 6, '2025-01', 6400),(22, 6, '2025-02', 6000),(23, 6, '2025-03', 7200),(24, 6, '2025-04', 6900);
INSERT INTO faixas_tarifa VALUES
 (1,'residencial',0,100,0.60),(2,'residencial',101,300,0.85),(3,'residencial',301,NULL,1.15),
 (4,'comercial',0,1000,0.70),(5,'comercial',1001,NULL,0.95),
 (6,'industrial',0,5000,0.50),(7,'industrial',5001,NULL,0.65);
INSERT INTO manutencoes VALUES
 (1,3,'2025-03-02','2025-03-03','troca de turbina'),(2,2,'2025-03-01','2025-03-01','lubrificacao'),
 (3,5,'2025-02-20','2025-03-02','recarga de combustivel'),(4,1,'2025-03-03','2025-03-05','limpeza de paineis');
