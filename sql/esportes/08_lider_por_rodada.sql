-- Líder do campeonato ao fim de cada rodada, desempate por saldo e nome (CTEs + ROW_NUMBER).
WITH partidas AS (
  SELECT rodada, mandante_id AS time_id, gols_mandante AS pro, gols_visitante AS contra FROM jogos
  UNION ALL
  SELECT rodada, visitante_id, gols_visitante, gols_mandante FROM jogos
), por_rodada AS (
  SELECT time_id, rodada,
         CASE WHEN pro > contra THEN 3 WHEN pro = contra THEN 1 ELSE 0 END AS pts, pro - contra AS saldo
  FROM partidas
), acum AS (
  SELECT time_id, rodada,
         SUM(pts) OVER (PARTITION BY time_id ORDER BY rodada) AS pontos,
         SUM(saldo) OVER (PARTITION BY time_id ORDER BY rodada) AS saldo
  FROM por_rodada
), pos AS (
  SELECT a.*, ROW_NUMBER() OVER (PARTITION BY a.rodada ORDER BY a.pontos DESC, a.saldo DESC, t.nome) AS posicao
  FROM acum a JOIN times t ON t.id = a.time_id
)
SELECT p.rodada, t.nome, p.pontos, p.saldo
FROM pos p JOIN times t ON t.id = p.time_id
WHERE p.posicao = 1
ORDER BY p.rodada;
