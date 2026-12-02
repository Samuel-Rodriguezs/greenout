-- Jogadores que não marcaram nenhum gol (LEFT JOIN ... IS NULL).
SELECT j.nome, t.nome AS time, j.posicao
FROM jogadores j
JOIN times t ON t.id = j.time_id
LEFT JOIN gols g ON g.jogador_id = j.id
WHERE g.id IS NULL
ORDER BY t.nome, j.nome;
