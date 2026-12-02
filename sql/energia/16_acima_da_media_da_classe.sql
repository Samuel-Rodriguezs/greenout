-- Registros de consumo acima da média da própria classe (subconsulta correlacionada).
SELECT c.nome, k.mes, k.kwh
FROM consumidores c JOIN consumo k ON k.consumidor_id = c.id
WHERE k.kwh > (
  SELECT AVG(k2.kwh) FROM consumo k2 JOIN consumidores c2 ON c2.id = k2.consumidor_id WHERE c2.classe = c.classe
)
ORDER BY c.nome, k.mes;
