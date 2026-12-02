-- Dia e hora do pico de geração de cada usina (ROW_NUMBER em CTE; desempate pela data mais antiga).
WITH r AS (
  SELECT u.nome, m.data, m.hora, m.mwh,
         ROW_NUMBER() OVER (PARTITION BY u.id ORDER BY m.mwh DESC, m.data, m.hora) AS pos
  FROM usinas u JOIN medicoes m ON m.usina_id = u.id
)
SELECT nome, data, hora, mwh FROM r WHERE pos = 1 ORDER BY mwh DESC, nome;
