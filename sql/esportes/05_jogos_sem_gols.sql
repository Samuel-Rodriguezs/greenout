-- Jogos sem nenhum gol (NOT EXISTS na tabela de gols).
SELECT j.rodada, m.nome AS mandante, v.nome AS visitante
FROM jogos j
JOIN times m ON m.id = j.mandante_id
JOIN times v ON v.id = j.visitante_id
WHERE NOT EXISTS (SELECT 1 FROM gols g WHERE g.jogo_id = j.id)
ORDER BY j.rodada, m.nome;
