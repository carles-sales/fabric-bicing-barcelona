-- 03 · dim_calendari
-- Calendari diari de l'1 de març a l'1 de maig del 2026 (marge sobre les dades d'abril).
-- L'abril del 2026 cau en Setmana Santa: el 3 i el 6 d'abril són festius i del 28 de març
-- al 6 d'abril hi ha vacances escolars. La setmana s'ordena de dilluns (1) a diumenge (7).

CREATE OR REPLACE TABLE dim_calendari AS
SELECT
  data,
  year(data)       AS any,
  month(data)      AS mes,
  day(data)        AS dia,
  dayofweek(data)  AS dia_setmana_num,
  CASE dayofweek(data)
    WHEN 1 THEN 'Diumenge'  WHEN 2 THEN 'Dilluns'  WHEN 3 THEN 'Dimarts'
    WHEN 4 THEN 'Dimecres'  WHEN 5 THEN 'Dijous'   WHEN 6 THEN 'Divendres'
    WHEN 7 THEN 'Dissabte'
  END AS dia_setmana_nom,
  dayofweek(data) IN (1, 7) AS es_cap_de_setmana,
  ((dayofweek(data) + 5) % 7) + 1 AS dia_setmana_ordre,
  CASE WHEN data IN (DATE'2026-04-03', DATE'2026-04-06', DATE'2026-05-01') THEN 'Festiu'
       WHEN dayofweek(data) IN (1, 7) THEN 'Cap de setmana'
       ELSE 'Laborable' END AS tipus_dia,
  CASE WHEN data IN (DATE'2026-04-03', DATE'2026-04-06', DATE'2026-05-01') THEN 3
       WHEN dayofweek(data) IN (1, 7) THEN 2
       ELSE 1 END AS tipus_dia_ordre,
  data BETWEEN DATE'2026-03-28' AND DATE'2026-04-06' AS es_vacances_escolars,
  date_format(data, 'dd/MM') AS data_curta
FROM (
  SELECT explode(sequence(DATE'2026-03-01', DATE'2026-05-01', INTERVAL 1 DAY)) AS data
);
