-- Geração por tipo de fonte, com número de usinas e média por medição (GROUP BY + HAVING).
SELECT u.tipo, COUNT(DISTINCT u.id) AS usinas, SUM(m.mwh) AS total_mwh, ROUND(AVG(m.mwh), 1) AS media_mwh
FROM usinas u JOIN medicoes m ON m.usina_id = u.id
GROUP BY u.tipo
HAVING SUM(m.mwh) > 0
ORDER BY total_mwh DESC;
