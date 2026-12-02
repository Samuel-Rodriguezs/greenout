-- Times que nunca perderam como mandantes (NOT EXISTS correlacionado).
SELECT t.nome
FROM times t
WHERE NOT EXISTS (
  SELECT 1 FROM jogos j WHERE j.mandante_id = t.id AND j.gols_mandante < j.gols_visitante)
ORDER BY t.nome;
