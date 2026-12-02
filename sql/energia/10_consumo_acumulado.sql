-- Consumo acumulado ao longo dos meses para cada consumidor (SUM OVER com frame acumulado).
SELECT c.nome, k.mes, k.kwh,
       SUM(k.kwh) OVER (PARTITION BY c.id ORDER BY k.mes ROWS BETWEEN UNBOUNDED PRECEDING AND CURRENT ROW) AS acumulado
FROM consumidores c JOIN consumo k ON k.consumidor_id = c.id
ORDER BY c.nome, k.mes;
