-- Média de gols por jogo em cada rodada e média móvel de duas rodadas.
WITH r AS (
  SELECT rodada, COUNT(*) AS jogos, SUM(gols_mandante + gols_visitante) AS gols,
         1.0 * SUM(gols_mandante + gols_visitante) / COUNT(*) AS media
  FROM jogos GROUP BY rodada
)
SELECT rodada, jogos, gols, ROUND(media, 2) AS media,
       ROUND(AVG(media) OVER (ORDER BY rodada ROWS BETWEEN 1 PRECEDING AND CURRENT ROW), 2) AS media_movel
FROM r ORDER BY rodada;
