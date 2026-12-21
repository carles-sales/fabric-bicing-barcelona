-- 06 · Franja d'alçada de cada estació
-- altitude arriba com a text a les dades obertes; cinc estacions no en tenen.
-- Quatre franges prou grans per comparar grups d'estacions, i «Sense dada» al final.

ALTER TABLE dim_estacio ADD COLUMNS (franja_altitud STRING, franja_altitud_ordre INT);

UPDATE dim_estacio SET
  franja_altitud = CASE
    WHEN TRY_CAST(altitude AS DOUBLE) IS NULL OR isnan(TRY_CAST(altitude AS DOUBLE)) THEN 'Sense dada'
    WHEN TRY_CAST(altitude AS DOUBLE) < 20  THEN 'Menys de 20 m'
    WHEN TRY_CAST(altitude AS DOUBLE) < 50  THEN '20–50 m'
    WHEN TRY_CAST(altitude AS DOUBLE) < 100 THEN '50–100 m'
    ELSE '100 m o més' END,
  franja_altitud_ordre = CASE
    WHEN TRY_CAST(altitude AS DOUBLE) IS NULL OR isnan(TRY_CAST(altitude AS DOUBLE)) THEN 9
    WHEN TRY_CAST(altitude AS DOUBLE) < 20  THEN 1
    WHEN TRY_CAST(altitude AS DOUBLE) < 50  THEN 2
    WHEN TRY_CAST(altitude AS DOUBLE) < 100 THEN 3
    ELSE 4 END;
