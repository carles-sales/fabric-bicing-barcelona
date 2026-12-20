# Bicing Barcelona amb Microsoft Fabric

**On i quan falten bicis o forats a les estacions del Bicing?**

Anàlisi de l’estat de 545 estacions cada cinc minuts durant l’abril del 2026, amb dades obertes de l’Ajuntament de Barcelona (Open Data BCN). Tot el cicle es fa a Microsoft Fabric: Lakehouse, model en estrella en mode Direct Lake i informe de Power BI amb mapes d’Azure Maps per estació i per barri.

![Microsoft Fabric](https://img.shields.io/badge/Microsoft%20Fabric-117865?style=for-the-badge)
![Direct Lake](https://img.shields.io/badge/Direct%20Lake-512BD4?style=for-the-badge)
![Power BI](https://img.shields.io/badge/Power%20BI-F2C811?style=for-the-badge)
![DAX](https://img.shields.io/badge/DAX-FE7E02?style=for-the-badge)
![Azure Maps](https://img.shields.io/badge/Azure%20Maps-0078D4?style=for-the-badge)
![Open Data BCN](https://img.shields.io/badge/Open%20Data%20BCN-c8451f?style=for-the-badge)

![Pàgina Resum de l’informe](docs/01_resum.jpg)

## Xifres clau · abril 2026

| Indicador | Valor |
|---|---|
| Estacions amb dades | 545 |
| Places | ~15.000 |
| Temps en servei sense bicis | 10,1% |
| Temps en servei sense forats | 3,9% |
| Ocupació mitjana | 37,7% |
| Bicis per estació | 9,4 |
| Temps en servei | 99,7% |

---

## Business Problem

On i quan falten bicis o forats a les estacions de Bicing a Barcelona, i quin impacte té aquest desequilibri per als usuaris del servei.

## Business Value

Detectar patrons d’estacions amb dèficit crònic permetria prioritzar els rebalanceigs operatius i reduir la fricció de l’usuari (no trobar bici o forat disponible a l’hora que en necessita).

## Solution Architecture

```mermaid
flowchart LR
    A["Open Data BCN<br/>fitxers mensuals .7z"] --> B["Lakehouse lh_bicing<br/>bronze_estat_captures"]
    B --> C["Model en estrella<br/>fact_estat_hora · dim_estacio<br/>dim_barri · dim_calendari · dim_hora"]
    C --> D["Model semàntic Direct Lake<br/>Bicing Barcelona · 24 mesures"]
    D --> E["Informe Power BI<br/>Resum · Mapa · Barris · Rànquing"]
```

Model en estrella (`dim_estacio`, `dim_calendari`, `dim_hora`, `fact_estat_hora`) sobre la Lakehouse `lh_bicing` a Microsoft Fabric, amb dues taules auxiliars: `mesures`, que agrupa les 24 mesures, i `param_indicador`, que tria l’indicador del mapa. La dimensió `dim_barri` (73 barris) penja de `dim_estacio`. El model «Bicing Barcelona» és Direct Lake sobre OneLake, i l’informe «Bicing Barcelona» té quatre pàgines (Resum, Mapa, Barris i Rànquing) amb un menú lateral propi. `dim_estat` es manté a la Lakehouse però fora del model, perquè no es relaciona amb el fet.

## Technical Implementation

Microsoft Fabric (workspace Portafoli, capacitat F2) amb dades d’Open Data BCN de l’abril del 2026. La ingesta i les taules base es van fer amb Dataflow Gen2 i SQL de Spark. Els ajustos del model (columnes d’ordre, festius, barri i districte de cada estació segons els límits oficials, carpetes i les mesures) i la creació de l’informe es van aplicar des del notebook `nb_bicing_model_informe` amb semantic-link-labs: és l’única peça del projecte feta amb Python.

## Decision Making

- Fitxers mensuals .7z en comptes del token gbfs (evita el registre).
- Capacitat per estació calculada com a moda del mes (evita agafar un valor puntual de manteniment).
- Capçaleres de columna corregides sense tocar les 4,46M files de contingut.
- Només les captures IN_SERVICE compten per a mitjanes i percentatges.
- Al model: percentatges ponderats per captures en servei, no mitjanes de percentatges horaris; mesures en una taula pròpia amb carpetes numerades i sense mesures implícites.
- El 3 i el 6 d’abril marcats com a festius i del 28 de març al 6 d’abril com a vacances escolars, perquè l’abril cau en Setmana Santa.
- Azure Maps en comptes del mapa de Bing, que Microsoft retirarà.
- Pàgines Mapa, Barris i Rànquing ocultes perquè només s’hi arribi des del menú.

## Results & Insights

- A l’abril del 2026, amb 545 estacions amb dades i unes 15.000 places, les estacions van passar el 10,1% del temps en servei sense bicis i el 3,9% sense forats (ocupació mitjana del 37,7%, 9,4 bicis per estació).
- La manca de bicis es dispara a partir de les 8 h i torna a pujar cap a les 18 h.
- La part alta es buida: Sarrià-Sant Gervasi, Gràcia, Horta-Guinardó i Les Corts encapçalen el % sense bicis, amb l’Av. Diagonal 652 (41,1%) i 680 (38,9%) al capdamunt.
- Ciutat Vella i el front marítim s’omplen: el Pg. de Colom / Via Laietana està el 29% del temps sense forats.
- Per barris, el desequilibri més alt és a Sant Gervasi - la Bonanova (30,1% del temps), la Vall d’Hebron (28,7%) i Sarrià (27,7%).
- Qualitat de dades: 99,7% del temps en servei i 2 estacions sense captures. L’«Estación de TESTING (no usuarios)», primera del rànquing sense forats, s’ha exclòs del model. El barri i el districte de cada estació surten de la seva posició sobre els límits oficials.

## Future Improvements

- Publicar l’informe interactiu amb un enllaç públic.
- Respondre preguntes de negoci concretes: on i quan rebalancejar, hores punta per barri.
- Ampliar a més mesos per veure l’estacionalitat.
- Automatitzar la refresca mensual.

---

## L’informe

Quatre pàgines amb un menú lateral propi. Les quatre en un sol fitxer: [informe en PDF](docs/bicing_barcelona_informe.pdf).

| Pàgina | Què mostra |
|---|---|
| [Resum](docs/01_resum.jpg) | Indicadors clau del mes i qualitat de les dades |
| [Mapa](docs/02_mapa.jpg) | Cada estació sobre el mapa de Barcelona, pintada segons l’indicador triat |
| [Barris](docs/03_barris.jpg) | Els 73 barris pintats segons l’indicador, amb els més afectats |
| [Rànquing](docs/04_ranquing.jpg) | Les estacions amb més temps sense bicis i sense forats |

![Pàgina Barris de l’informe](docs/03_barris.jpg)

## Dades i llicències

- **Estat i informació de les estacions:** [Open Data BCN](https://opendata-ajuntament.barcelona.cat), dataset `informacio-estacions-bicing`, fitxers mensuals de l’abril del 2026. Llicència CC BY 4.0. Sense dades personals.
- **Límits dels barris** (`data/barris.geojson`): Ajuntament de Barcelona / CartoBCN (CC BY), convertits a GeoJSON per Martín González al repositori [martgnz/bcn-geodata](https://github.com/martgnz/bcn-geodata) (MIT). L’informe llegeix el fitxer directament d’aquest repositori. Detalls a [data/README.md](data/README.md).

## Contingut del repositori

```
README.md                           Aquest document
data/barris.geojson                 Límits dels 73 barris (GeoJSON, WGS84) per a la pàgina Barris
data/README.md                      Origen i llicència dels límits dels barris
docs/01_resum.jpg … 04_ranquing.jpg Captures de les quatre pàgines de l’informe
docs/bicing_barcelona_informe.pdf   Les quatre pàgines en PDF
```

## Autor

**Carles Sales** · [carlessales.com](https://carlessales.com) · [LinkedIn](https://www.linkedin.com/in/carlessanchosales/)
