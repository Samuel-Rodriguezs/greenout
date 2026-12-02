-- Quem abriu o placar em cada jogo (ROW_NUMBER por jogo, ordenado pelo minuto).
WITH ordenados AS (
  SELECT g.jogo_id, g.jogador_id, g.minuto,
         ROW_NUMBER() OVER (PARTITION BY g.jogo_id ORDER BY g.minuto, g.id) AS ordem
  FROM gols g
)
SELECT o.jogo_id, j.nome AS autor, t.nome AS time, o.minuto
FROM ordenados o
JOIN jogadores j ON j.id = o.jogador_id
JOIN times t ON t.id = j.time_id
WHERE o.ordem = 1
ORDER BY o.jogo_id;
