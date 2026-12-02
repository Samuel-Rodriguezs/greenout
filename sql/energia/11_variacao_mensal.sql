-- Variação percentual do consumo em relação ao mês anterior (LAG).
WITH h AS (
  SELECT c.nome, k.mes, k.kwh,
         LAG(k.kwh) OVER (PARTITION BY c.id ORDER BY k.mes) AS anterior
  FROM consumidores c JOIN consumo k ON k.consumidor_id = c.id
)
SELECT nome, mes, kwh, ROUND(100.0 * (kwh - anterior) / anterior, 1) AS variacao_pct
FROM h
WHERE anterior IS NOT NULL
ORDER BY nome, mes;
