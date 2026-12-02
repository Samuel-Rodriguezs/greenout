-- Usinas que nunca tiveram manutenção registrada (NOT EXISTS).
SELECT u.nome, u.tipo
FROM usinas u
WHERE NOT EXISTS (SELECT 1 FROM manutencoes x WHERE x.usina_id = u.id)
ORDER BY u.nome;
