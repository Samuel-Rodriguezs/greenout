-- Artilheiro de cada time (ROW_NUMBER por time; desempate pelo nome).
WITH totais AS (
  SELECT j.time_id, j.nome, COUNT(g.id) AS gols
  FROM jogadores j LEFT JOIN gols g ON g.jogador_id = j.id
  GROUP BY j.id
), ranque AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY time_id ORDER BY gols DESC, nome) AS pos FROM totais
)
SELECT t.nome AS time, r.nome AS artilheiro, r.gols
FROM ranque r JOIN times t ON t.id = r.time_id
WHERE r.pos = 1
ORDER BY r.gols DESC, t.nome;
