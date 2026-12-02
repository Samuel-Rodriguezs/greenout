-- Jogos com a maior diferença de gols (subconsulta com MAX).
SELECT j.rodada, m.nome AS mandante, j.gols_mandante, j.gols_visitante, v.nome AS visitante
FROM jogos j
JOIN times m ON m.id = j.mandante_id
JOIN times v ON v.id = j.visitante_id
WHERE ABS(j.gols_mandante - j.gols_visitante) = (SELECT MAX(ABS(gols_mandante - gols_visitante)) FROM jogos)
ORDER BY j.rodada, m.nome;
