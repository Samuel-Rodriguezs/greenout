-- Gols marcados a partir dos 85 minutos, com o time autor.
SELECT g.jogo_id, j.nome AS autor, t.nome AS time, g.minuto
FROM gols g
JOIN jogadores j ON j.id = g.jogador_id
JOIN times t ON t.id = j.time_id
WHERE g.minuto >= 85
ORDER BY g.jogo_id, g.minuto, j.nome;
