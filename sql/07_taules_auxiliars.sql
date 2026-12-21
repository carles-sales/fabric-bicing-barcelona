-- 07 · Taules auxiliars del model
-- mesures: una fila sense ús, només per agrupar les mesures DAX en una taula pròpia.
-- param_indicador: taula desconnectada per triar l'indicador del mapa.

CREATE OR REPLACE TABLE mesures AS
SELECT 1 AS id;

CREATE OR REPLACE TABLE param_indicador AS
SELECT * FROM VALUES
  (1, 'Falten bicis'),
  (2, 'Falten forats'),
  (3, 'Qualsevol desequilibri')
AS t(indicador_ordre, indicador);
