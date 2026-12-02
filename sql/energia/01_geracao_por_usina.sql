-- Geração total (MWh) de cada usina no período medido (JOIN + agregação).
SELECT u.nome, SUM(m.mwh) AS total_mwh
FROM usinas u JOIN medicoes m ON m.usina_id = u.id
GROUP BY u.id
ORDER BY total_mwh DESC, u.nome;
