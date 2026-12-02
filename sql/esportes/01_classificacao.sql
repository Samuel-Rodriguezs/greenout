-- Tabela de classificação: pontos, vitórias, empates, derrotas e saldo (CTE + UNION ALL).
WITH partidas AS (
  SELECT mandante_id AS time_id, gols_mandante AS pro, gols_visitante AS contra FROM jogos
  UNION ALL
  SELECT visitante_id, gols_visitante, gols_mandante FROM jogos
)
SELECT t.nome,
       SUM(CASE WHEN p.pro > p.contra THEN 3 WHEN p.pro = p.contra THEN 1 ELSE 0 END) AS pontos,
       SUM(p.pro > p.contra) AS vitorias,
       SUM(p.pro = p.contra) AS empates,
       SUM(p.pro < p.contra) AS derrotas,
       SUM(p.pro) - SUM(p.contra) AS saldo
FROM partidas p JOIN times t ON t.id = p.time_id
GROUP BY t.id
ORDER BY pontos DESC, vitorias DESC, saldo DESC, t.nome;
