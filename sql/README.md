# SQL de Spark de la capa d’anàlisi

Scripts que construeixen les taules del model a la Lakehouse `lh_bicing`. Són SQL de Spark i s’executen des d’un notebook de Fabric amb `lh_bicing` com a Lakehouse predeterminada, per això els noms de taula no porten prefix.

## Abans dels scripts

Quan comencen els scripts, la Lakehouse ja té aquestes dues taules:

- `bronze_estat_captures`: les 4,46 milions de captures de l’abril del 2026 (una fila per estació cada cinc minuts), carregades tal com arriben als fitxers mensuals d’Open Data BCN. Només se’n van corregir les capçaleres de columna.
- `dim_estacio`: el catàleg d’estacions del fitxer d’informació d’Open Data BCN, amb la capacitat calculada com a moda del mes. El barri i el districte de cada estació, i la taula `dim_barri` (73 barris), surten de creuar la posició de cada estació amb els límits de [data/barris.geojson](../data/barris.geojson). Aquest pas de geoprocessament es va fer al notebook del projecte i no forma part d’aquests scripts.

## Ordre d’execució

| Script | Què fa |
|---|---|
| [01_dim_estat.sql](01_dim_estat.sql) | Els tres estats possibles d’una estació. Queda a la Lakehouse, fora del model |
| [02_dim_hora.sql](02_dim_hora.sql) | Les 24 hores, amb l’etiqueta «07:00», la franja horària i l’ordre de les franges |
| [03_dim_calendari.sql](03_dim_calendari.sql) | Calendari diari de l’1 de març a l’1 de maig del 2026, amb festius de Setmana Santa i vacances escolars |
| [04_fact_estat_hora.sql](04_fact_estat_hora.sql) | Agrega les captures per estació, data i hora local. Només les captures en servei compten per a mitjanes i percentatges |
| [05_estacio_testing.sql](05_estacio_testing.sql) | Treu l’estació de proves de les dades obertes, del fet i de la dimensió |
| [06_dim_estacio_franja_altitud.sql](06_dim_estacio_franja_altitud.sql) | Afegeix a `dim_estacio` la franja d’alçada i el seu ordre |
| [07_taules_auxiliars.sql](07_taules_auxiliars.sql) | La taula `mesures`, que agrupa les mesures DAX, i el paràmetre `param_indicador` del mapa |

## Comprovació

Executats sobre `bronze_estat_captures` i `dim_estacio`, els scripts tornen exactament les mateixes files que les taules actuals de la Lakehouse (comparació amb `EXCEPT ALL` en els dos sentits). La definició del model i les 36 mesures DAX són a [model/](../model/).
