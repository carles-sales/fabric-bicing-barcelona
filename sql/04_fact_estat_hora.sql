-- 04 · fact_estat_hora
-- Agrega les captures de cinc minuts per estació, data i hora local.
-- last_updated és un epoch en UTC: es passa a l'hora de Barcelona (Europe/Madrid).
-- Només les captures amb l'estació en servei (IN_SERVICE) compten per a les mitjanes
-- i els percentatges; captures_totals les compta totes.

CREATE OR REPLACE TABLE fact_estat_hora AS
SELECT
  station_id,
  date(ts_local) AS data,
  hour(ts_local) AS hora,
  count(*) AS captures_totals,
  sum(CASE WHEN status = 'IN_SERVICE' THEN 1 ELSE 0 END) AS captures_valides,
  avg(CASE WHEN status = 'IN_SERVICE' THEN num_bikes_available END) AS mitjana_bicis,
  avg(CASE WHEN status = 'IN_SERVICE' THEN num_docks_available END) AS mitjana_forats,
  sum(CASE WHEN status = 'IN_SERVICE' AND num_bikes_available = 0 THEN 1 ELSE 0 END)
    / nullif(sum(CASE WHEN status = 'IN_SERVICE' THEN 1 ELSE 0 END), 0) AS pct_buida,
  sum(CASE WHEN status = 'IN_SERVICE' AND num_docks_available = 0 THEN 1 ELSE 0 END)
    / nullif(sum(CASE WHEN status = 'IN_SERVICE' THEN 1 ELSE 0 END), 0) AS pct_plena
FROM (
  SELECT *, from_utc_timestamp(from_unixtime(last_updated), 'Europe/Madrid') AS ts_local
  FROM bronze_estat_captures
)
GROUP BY station_id, date(ts_local), hour(ts_local);
