-- Pontos conquistados em casa e fora, por time (agregação condicional).
WITH partidas AS (
  SELECT mandante_id AS time_id, 'casa' AS local,
         CASE WHEN gols_mandante > gols_visitante THEN 3 WHEN gols_mandante = gols_visitante THEN 1 ELSE 0 END AS pts FROM jogos
  UNION ALL
  SELECT visitante_id, 'fora',
         CASE WHEN gols_visitante > gols_mandante THEN 3 WHEN gols_visitante = gols_mandante THEN 1 ELSE 0 END FROM jogos
)
SELECT t.nome,
       SUM(CASE WHEN p.local = 'casa' THEN p.pts ELSE 0 END) AS pontos_casa,
       SUM(CASE WHEN p.local = 'fora' THEN p.pts ELSE 0 END) AS pontos_fora
FROM partidas p JOIN times t ON t.id = p.time_id
GROUP BY t.id
ORDER BY SUM(p.pts) DESC, t.nome;
