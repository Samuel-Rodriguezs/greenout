-- Fatura de 2025-03 com tarifa progressiva: cada faixa cobra apenas os kWh que cabem nela.
SELECT c.nome, k.kwh,
       ROUND(SUM((MIN(k.kwh, COALESCE(f.ate_kwh, k.kwh)) - MAX(f.de_kwh - 1, 0)) * f.preco_kwh), 2) AS fatura
FROM consumidores c
JOIN consumo k ON k.consumidor_id = c.id AND k.mes = '2025-03'
JOIN faixas_tarifa f ON f.classe = c.classe AND k.kwh >= f.de_kwh
GROUP BY c.id
ORDER BY fatura DESC, c.nome;
