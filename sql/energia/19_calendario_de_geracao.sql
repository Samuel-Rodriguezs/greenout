-- Geração do sistema por dia de 2025-03-01 a 2025-03-05, inclusive dias sem medição (CTE recursiva + LEFT JOIN).
WITH RECURSIVE dias(dia) AS (
  SELECT '2025-03-01'
  UNION ALL
  SELECT date(dia, '+1 day') FROM dias WHERE dia < '2025-03-05'
)
SELECT d.dia, COUNT(m.id) AS medicoes, COALESCE(SUM(m.mwh), 0) AS total_mwh
FROM dias d LEFT JOIN medicoes m ON m.data = d.dia
GROUP BY d.dia
ORDER BY d.dia;
