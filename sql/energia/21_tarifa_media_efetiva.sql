-- Tarifa média efetiva (R$/kWh) de 2025-04 por consumidor, do mais caro ao mais barato (CTE + RANK).
WITH f AS (
  SELECT c.id, c.nome, k.kwh,
         SUM((MIN(k.kwh, COALESCE(t.ate_kwh, k.kwh)) - MAX(t.de_kwh - 1, 0)) * t.preco_kwh) AS valor
  FROM consumidores c
  JOIN consumo k ON k.consumidor_id = c.id AND k.mes = '2025-04'
  JOIN faixas_tarifa t ON t.classe = c.classe AND k.kwh >= t.de_kwh
  GROUP BY c.id
)
SELECT nome, kwh, ROUND(valor, 2) AS valor, ROUND(valor / kwh, 4) AS tarifa_media,
       RANK() OVER (ORDER BY valor / kwh DESC) AS posicao
FROM f
ORDER BY posicao, nome;
