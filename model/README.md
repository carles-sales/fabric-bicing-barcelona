# Model semàntic «Bicing Barcelona»

Definició del model semàntic en format TMDL (Tabular Model Definition Language), tal com la retorna l’API REST de Fabric. És un model Direct Lake sobre OneLake que llegeix les taules de la Lakehouse `lh_bicing`.

| Fitxer | Contingut |
|---|---|
| [mesures.dax](mesures.dax) | Les 36 mesures DAX en un sol fitxer, per carpetes, amb la descripció i el format de cadascuna |
| [definition/tables/](definition/tables/) | Una taula per fitxer: columnes, ordenacions, carpetes i, a `mesures.tmdl`, les mesures |
| [definition/relationships.tmdl](definition/relationships.tmdl) | Les quatre relacions del model en estrella |
| [definition/expressions.tmdl](definition/expressions.tmdl) | La connexió Direct Lake amb la Lakehouse |
| [definition/model.tmdl](definition/model.tmdl), [definition/database.tmdl](definition/database.tmdl), [definition.pbism](definition.pbism) | Propietats del model |

A `expressions.tmdl`, l’adreça de OneLake porta `<workspace-id>` i `<lakehouse-id>` en lloc dels identificadors reals. Per reutilitzar el model cal posar-hi els d’una Lakehouse amb les mateixes taules, que es poden crear amb els scripts de [sql/](../sql/).

## Mesures per carpeta

| Carpeta | Mesures | Per a què |
|---|---|---|
| 01 Volum | 4 | Captures, estacions i places |
| 02 Disponibilitat | 4 | Bicis i forats mitjans, ocupació i temps en servei |
| 03 Desequilibri | 7 | Temps i hores sense bicis o sense forats |
| 04 Rànquing | 2 | Posició de cada estació |
| 05 Mapa | 4 | Indicador i títols dinàmics dels mapes |
| 06 Decisions | 12 | Finestres de reequilibri, concentració del problema i les 10 estacions prioritàries |
| 09 Qualitat de dades | 3 | Estacions sense captures o sense districte i captures sense estació |

Els percentatges es ponderen per captures en servei, no són mitjanes de percentatges horaris, i el model no admet mesures implícites.
