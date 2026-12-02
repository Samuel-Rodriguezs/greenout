-- Tabela dinâmica: geração por tipo de fonte nas horas 6, 12 e 18 (pivot com SUM(CASE)).
SELECT u.tipo,
       SUM(CASE WHEN m.hora = 6 THEN m.mwh ELSE 0 END) AS h06,
       SUM(CASE WHEN m.hora = 12 THEN m.mwh ELSE 0 END) AS h12,
       SUM(CASE WHEN m.hora = 18 THEN m.mwh ELSE 0 END) AS h18
FROM usinas u JOIN medicoes m ON m.usina_id = u.id
GROUP BY u.tipo
ORDER BY u.tipo;
