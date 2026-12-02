-- Campanha da Aurora jogo a jogo, vista sempre do ponto de vista dela (CASE em JOIN duplo).
SELECT j.rodada,
       CASE WHEN j.mandante_id = 1 THEN v.nome ELSE m.nome END AS adversario,
       CASE WHEN j.mandante_id = 1 THEN j.gols_mandante ELSE j.gols_visitante END AS gols_aurora,
       CASE WHEN j.mandante_id = 1 THEN j.gols_visitante ELSE j.gols_mandante END AS gols_adversario
FROM jogos j
JOIN times m ON m.id = j.mandante_id
JOIN times v ON v.id = j.visitante_id
WHERE 1 IN (j.mandante_id, j.visitante_id)
ORDER BY j.rodada;
