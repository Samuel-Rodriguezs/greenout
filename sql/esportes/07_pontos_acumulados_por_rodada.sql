-- Pontos acumulados de cada time a cada rodada (SUM OVER com frame).
WITH partidas AS (
  SELECT rodada, mandante_id AS time_id,
         CASE WHEN gols_mandante > gols_visitante THEN 3 WHEN gols_mandante = gols_visitante THEN 1 ELSE 0 END AS pts FROM jogos
  UNION ALL
  SELECT rodada, visitante_id,
         CASE WHEN gols_visitante > gols_mandante THEN 3 WHEN gols_visitante = gols_mandante THEN 1 ELSE 0 END FROM jogos
)
SELECT t.nome, p.rodada,
       SUM(p.pts) OVER (PARTITION BY p.time_id ORDER BY p.rodada ROWS UNBOUNDED PRECEDING) AS acumulado
FROM partidas p JOIN times t ON t.id = p.time_id
ORDER BY t.nome, p.rodada;
