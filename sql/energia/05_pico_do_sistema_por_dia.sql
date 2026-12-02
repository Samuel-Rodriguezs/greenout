-- Hora de maior geração somada do sistema em cada dia (agregação em CTE + RANK).
WITH h AS (
  SELECT data, hora, SUM(mwh) AS total FROM medicoes GROUP BY data, hora
), r AS (
  SELECT data, hora, total, RANK() OVER (PARTITION BY data ORDER BY total DESC) AS pos FROM h
)
SELECT data, hora, total FROM r WHERE pos = 1 ORDER BY data;
