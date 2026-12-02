-- Ranking das usinas dentro de cada região pela geração total (RANK com PARTITION BY).
SELECT regiao, nome, total_mwh, RANK() OVER (PARTITION BY regiao ORDER BY total_mwh DESC) AS posicao
FROM (
  SELECT u.regiao, u.nome, SUM(m.mwh) AS total_mwh
  FROM usinas u JOIN medicoes m ON m.usina_id = u.id
  GROUP BY u.id
)
ORDER BY regiao, posicao, nome;
