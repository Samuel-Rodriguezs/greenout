-- Consumidores cujo consumo cresceu em todos os meses consecutivos (LAG em CTE + HAVING).
WITH h AS (
  SELECT c.nome, k.kwh, LAG(k.kwh) OVER (PARTITION BY c.id ORDER BY k.mes) AS anterior
  FROM consumidores c JOIN consumo k ON k.consumidor_id = c.id
)
SELECT nome
FROM h
WHERE anterior IS NOT NULL
GROUP BY nome
HAVING MIN(kwh > anterior) = 1
ORDER BY nome;
