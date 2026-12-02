-- Medições feitas durante uma manutenção da usina (JOIN por intervalo de datas).
SELECT u.nome, x.motivo, COUNT(*) AS medicoes, SUM(m.mwh) AS mwh
FROM manutencoes x
JOIN usinas u ON u.id = x.usina_id
JOIN medicoes m ON m.usina_id = x.usina_id AND m.data BETWEEN x.inicio AND x.fim
GROUP BY x.id
ORDER BY u.nome;
