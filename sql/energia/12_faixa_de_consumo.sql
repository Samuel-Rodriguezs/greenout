-- Quantos consumidores caem em cada faixa de consumo (CASE) em cada mês.
SELECT mes,
       SUM(CASE WHEN kwh < 500 THEN 1 ELSE 0 END) AS baixo,
       SUM(CASE WHEN kwh >= 500 AND kwh < 5000 THEN 1 ELSE 0 END) AS medio,
       SUM(CASE WHEN kwh >= 5000 THEN 1 ELSE 0 END) AS alto
FROM consumo
GROUP BY mes
ORDER BY mes;
