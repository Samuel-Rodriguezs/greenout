-- Maior consumidor de cada classe no período (ROW_NUMBER sobre o total).
WITH t AS (
  SELECT c.classe, c.nome, SUM(k.kwh) AS total_kwh
  FROM consumidores c JOIN consumo k ON k.consumidor_id = c.id
  GROUP BY c.id
), r AS (
  SELECT *, ROW_NUMBER() OVER (PARTITION BY classe ORDER BY total_kwh DESC) AS pos FROM t
)
SELECT classe, nome, total_kwh FROM r WHERE pos = 1 ORDER BY classe;
