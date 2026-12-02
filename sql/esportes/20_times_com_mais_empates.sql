-- Número de empates por time e proporção sobre os jogos disputados.
WITH partidas AS (
  SELECT mandante_id AS time_id, gols_mandante = gols_visitante AS empate FROM jogos
  UNION ALL
  SELECT visitante_id, gols_mandante = gols_visitante FROM jogos
)
SELECT t.nome, SUM(p.empate) AS empates, COUNT(*) AS jogos,
       ROUND(100.0 * SUM(p.empate) / COUNT(*), 1) AS pct
FROM partidas p JOIN times t ON t.id = p.time_id
GROUP BY t.id
HAVING SUM(p.empate) > 0
ORDER BY empates DESC, t.nome;
