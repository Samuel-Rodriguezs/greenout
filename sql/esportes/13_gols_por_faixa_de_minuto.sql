-- Distribuição dos gols por faixa de minutos (CASE + GROUP BY).
SELECT CASE WHEN minuto <= 15 THEN '01-15'
            WHEN minuto <= 30 THEN '16-30'
            WHEN minuto <= 45 THEN '31-45'
            WHEN minuto <= 60 THEN '46-60'
            WHEN minuto <= 75 THEN '61-75'
            ELSE '76-90' END AS faixa,
       COUNT(*) AS gols
FROM gols
GROUP BY faixa
ORDER BY faixa;
