-- Maior sequência de jogos sem perder por time (lacunas e ilhas com ROW_NUMBER).
WITH partidas AS (
  SELECT rodada, mandante_id AS time_id, gols_mandante >= gols_visitante AS invicto FROM jogos
  UNION ALL
  SELECT rodada, visitante_id, gols_visitante >= gols_mandante FROM jogos
), ilhas AS (
  SELECT time_id, rodada,
         rodada - ROW_NUMBER() OVER (PARTITION BY time_id ORDER BY rodada) AS grupo
  FROM partidas WHERE invicto = 1
), blocos AS (
  SELECT time_id, COUNT(*) AS jogos FROM ilhas GROUP BY time_id, grupo
)
SELECT t.nome, MAX(b.jogos) AS maior_sequencia
FROM blocos b JOIN times t ON t.id = b.time_id
GROUP BY b.time_id
ORDER BY maior_sequencia DESC, t.nome;
