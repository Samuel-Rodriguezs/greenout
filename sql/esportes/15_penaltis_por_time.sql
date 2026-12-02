-- Gols de pênalti e participação no total de gols de cada time.
SELECT t.nome, SUM(g.penalti) AS penaltis, COUNT(*) AS gols,
       ROUND(100.0 * SUM(g.penalti) / COUNT(*), 1) AS pct_penalti
FROM gols g
JOIN jogadores j ON j.id = g.jogador_id
JOIN times t ON t.id = j.time_id
GROUP BY t.id
HAVING SUM(g.penalti) > 0
ORDER BY penaltis DESC, t.nome;
