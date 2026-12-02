-- Gols pró e contra por time (UNION ALL de mandante e visitante).
SELECT t.nome, SUM(p.pro) AS gols_pro, SUM(p.contra) AS gols_contra
FROM (
  SELECT mandante_id AS time_id, gols_mandante AS pro, gols_visitante AS contra FROM jogos
  UNION ALL
  SELECT visitante_id, gols_visitante, gols_mandante FROM jogos
) p JOIN times t ON t.id = p.time_id
GROUP BY t.id
ORDER BY gols_pro DESC, gols_contra, t.nome;
