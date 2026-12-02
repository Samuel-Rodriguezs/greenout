-- Sequências de 2 ou mais vitórias consecutivas, com rodadas de início e fim (ilhas).
WITH partidas AS (
  SELECT rodada, mandante_id AS time_id, gols_mandante > gols_visitante AS venceu FROM jogos
  UNION ALL
  SELECT rodada, visitante_id, gols_visitante > gols_mandante FROM jogos
), ilhas AS (
  SELECT time_id, rodada,
         rodada - ROW_NUMBER() OVER (PARTITION BY time_id ORDER BY rodada) AS grupo
  FROM partidas WHERE venceu = 1
), blocos AS (
  SELECT time_id, COUNT(*) AS vitorias, MIN(rodada) AS inicio, MAX(rodada) AS fim
  FROM ilhas GROUP BY time_id, grupo
)
SELECT t.nome, b.vitorias, b.inicio, b.fim
FROM blocos b JOIN times t ON t.id = b.time_id
WHERE b.vitorias >= 2
ORDER BY b.vitorias DESC, t.nome;
