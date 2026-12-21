-- 05 · Estació de proves
-- Les dades obertes inclouen una «Estación de TESTING (no usuarios)», que sortia primera
-- del rànquing sense forats. Es treu de la dimensió i del fet.

DELETE FROM fact_estat_hora
WHERE station_id IN (SELECT station_id FROM dim_estacio WHERE lower(name) LIKE '%testing%');

DELETE FROM dim_estacio
WHERE lower(name) LIKE '%testing%';
