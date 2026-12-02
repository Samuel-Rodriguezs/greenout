-- Média móvel de 2 meses do consumo de cada consumidor (AVG com frame de linhas).
SELECT c.nome, k.mes, k.kwh,
       ROUND(AVG(k.kwh) OVER (PARTITION BY c.id ORDER BY k.mes ROWS BETWEEN 1 PRECEDING AND CURRENT ROW), 1) AS media_2m
FROM consumidores c JOIN consumo k ON k.consumidor_id = c.id
ORDER BY c.nome, k.mes;
