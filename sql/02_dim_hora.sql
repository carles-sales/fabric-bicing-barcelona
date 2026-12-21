-- 02 · dim_hora
-- Les 24 hores del dia, amb l'etiqueta «07:00» i la franja horària.
-- franja_ordre serveix per ordenar les franges al model (sortByColumn).

CREATE OR REPLACE TABLE dim_hora AS
SELECT
  h AS hora,
  CASE WHEN h BETWEEN 7 AND 9   THEN 'Punta matí'
       WHEN h BETWEEN 10 AND 12 THEN 'Matí'
       WHEN h BETWEEN 13 AND 15 THEN 'Migdia'
       WHEN h BETWEEN 16 AND 19 THEN 'Punta tarda'
       WHEN h BETWEEN 20 AND 23 THEN 'Vespre'
       ELSE 'Matinada' END AS franja_horaria,
  concat(lpad(CAST(h AS STRING), 2, '0'), ':00') AS hora_text,
  CASE WHEN h BETWEEN 7 AND 9   THEN 2
       WHEN h BETWEEN 10 AND 12 THEN 3
       WHEN h BETWEEN 13 AND 15 THEN 4
       WHEN h BETWEEN 16 AND 19 THEN 5
       WHEN h BETWEEN 20 AND 23 THEN 6
       ELSE 1 END AS franja_ordre
FROM (SELECT explode(sequence(0, 23)) AS h);
