-- Artilharia do campeonato: gols por jogador, com o time (JOIN + agregação).
SELECT j.nome, t.nome AS time, COUNT(*) AS gols
FROM gols g
JOIN jogadores j ON j.id = g.jogador_id
JOIN times t ON t.id = j.time_id
GROUP BY j.id
ORDER BY gols DESC, j.nome;
