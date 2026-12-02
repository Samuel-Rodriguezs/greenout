-- Participação percentual de cada tipo de fonte na geração total (SUM OVER sem partição).
WITH t AS (
  SELECT u.tipo, SUM(m.mwh) AS total_mwh
  FROM usinas u JOIN medicoes m ON m.usina_id = u.id
  GROUP BY u.tipo
)
SELECT tipo, total_mwh, ROUND(100.0 * total_mwh / SUM(total_mwh) OVER (), 1) AS participacao_pct
FROM t
ORDER BY total_mwh DESC;
