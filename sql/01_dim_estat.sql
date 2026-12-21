-- 01 · dim_estat
-- Estats possibles d'una estació. Es queda a la Lakehouse, però no entra al model
-- semàntic perquè no es relaciona amb el fet.

CREATE OR REPLACE TABLE dim_estat AS
SELECT estat_codi, estat_desc
FROM VALUES
  ('IN_SERVICE',     'En servei'),
  ('MAINTENANCE',    'En manteniment'),
  ('NOT_IN_SERVICE', 'Fora de servei')
AS t(estat_codi, estat_desc);
