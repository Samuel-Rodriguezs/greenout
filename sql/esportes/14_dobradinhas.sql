-- Jogadores com 2 ou mais gols no mesmo jogo (HAVING).
SELECT j.nome, g.jogo_id, COUNT(*) AS gols
FROM gols g JOIN jogadores j ON j.id = g.jogador_id
GROUP BY g.jogador_id, g.jogo_id
HAVING COUNT(*) >= 2
ORDER BY gols DESC, j.nome, g.jogo_id;
