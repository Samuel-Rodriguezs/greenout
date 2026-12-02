-- Fator de capacidade (%): geração medida dividida pela capacidade em cada medição amostrada.
SELECT u.nome, u.capacidade_mw, SUM(m.mwh) AS total_mwh,
       ROUND(100.0 * SUM(m.mwh) / (u.capacidade_mw * COUNT(*)), 1) AS fator_pct
FROM usinas u JOIN medicoes m ON m.usina_id = u.id
GROUP BY u.id
ORDER BY fator_pct DESC, u.nome;
