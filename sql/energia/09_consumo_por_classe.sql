-- Consumo total, média mensal e número de consumidores por classe.
SELECT c.classe, COUNT(DISTINCT c.id) AS consumidores, SUM(k.kwh) AS total_kwh, ROUND(1.0 * SUM(k.kwh) / COUNT(*), 1) AS media_mensal
FROM consumidores c JOIN consumo k ON k.consumidor_id = c.id
GROUP BY c.classe
ORDER BY total_kwh DESC;
