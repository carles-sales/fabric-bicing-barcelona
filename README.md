# Bicing Barcelona amb Microsoft Fabric

**On i quan falten bicis o forats a les estacions del Bicing?**

Anàlisi de l’estat de 545 estacions cada cinc minuts durant l’abril del 2026, amb dades obertes de l’Ajuntament de Barcelona (Open Data BCN). Tot el cicle es fa a Microsoft Fabric: Lakehouse, model en estrella en mode Direct Lake i informe de Power BI amb mapes d’Azure Maps per estació i per barri i una pàgina de decisions: quan i on cal reequilibrar.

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
| Places | 14.825 |
| Temps en servei sense bicis | 10,1% |
| Temps en servei sense forats | 3,9% |
| Ocupació mitjana | 37,7% |
| Bicis per estació | 9,4 |
| Temps en servei | 99,7% |

---

## Business Problem

On i quan falten bicis o forats a les estacions de Bicing a Barcelona, i quin impacte té aquest desequilibri per als usuaris del servei.

## Business Value

Saber quan i on es buiden o s’omplen les estacions permet planificar el rebalanceig en lloc de reaccionar: els dies feiners, omplir la part alta abans de les 8 h i buidar el centre i el 22@ entre les 9 i les 12 h. Com que el 20% de les estacions concentra la meitat del problema, una llista curta d’estacions prioritàries ja redueix bona part de la fricció de l’usuari (no trobar bici o forat a l’hora que en necessita).

## Solution Architecture

```mermaid
flowchart LR
    A["Open Data BCN<br/>fitxers mensuals .7z"] --> B["Lakehouse lh_bicing<br/>bronze_estat_captures"]
    B --> C["Model en estrella<br/>fact_estat_hora · dim_estacio<br/>dim_barri · dim_calendari · dim_hora"]
    C --> D["Model semàntic Direct Lake<br/>Bicing Barcelona · 36 mesures"]
    D --> E["Informe Power BI<br/>Resum · Mapa · Barris · Rànquing · Decisions"]
```

Model en estrella (`dim_estacio`, `dim_calendari`, `dim_hora`, `fact_estat_hora`) sobre la Lakehouse `lh_bicing` a Microsoft Fabric, amb dues taules auxiliars: `mesures`, que agrupa les 36 mesures, i `param_indicador`, que tria l’indicador del mapa. La dimensió `dim_barri` (73 barris) penja de `dim_estacio`. El model «Bicing Barcelona» és Direct Lake sobre OneLake, i l’informe «Bicing Barcelona» té cinc pàgines (Resum, Mapa, Barris, Rànquing i Decisions) amb un menú lateral propi. `dim_estat` es manté a la Lakehouse però fora del model, perquè no es relaciona amb el fet.

## Technical Implementation

Microsoft Fabric (workspace Portafoli, capacitat F2) amb dades d’Open Data BCN de l’abril del 2026. La ingesta i les taules base es van fer amb Dataflow Gen2 i SQL de Spark. Els ajustos del model (columnes d’ordre, festius, barri i districte de cada estació segons els límits oficials, carpetes i les mesures) i la creació de l’informe es van aplicar des del notebook `nb_bicing_model_informe` amb semantic-link-labs: és l’única peça del projecte feta amb Python. La franja d’alçada de cada estació es va afegir a la Lakehouse amb SQL de Spark des del mateix notebook, i la pàgina Decisions i les seves 12 mesures, editant la definició del model (TMDL) i de l’informe (PBIR) amb l’API REST de Fabric. L’acabat visual de l’informe es va fer de la mateixa manera i només amb elements propis de Power BI: targetes noves amb barra d’accent, una matriu amb format condicional com a mapa de calor, barres de dades a les taules, un segmentador de botons i pàgines de tooltip.

El codi per reproduir la capa d’anàlisi és al repositori: el SQL de Spark que construeix les taules del model, a [sql/](sql/), i la definició del model semàntic en TMDL amb les 36 mesures DAX, a [model/](model/).

## Decision Making

- Fitxers mensuals .7z en comptes del token gbfs (evita el registre).
- Capacitat per estació calculada com a moda del mes (evita agafar un valor puntual de manteniment).
- Capçaleres de columna corregides sense tocar les 4,46M files de contingut.
- Només les captures IN_SERVICE compten per a mitjanes i percentatges.
- Al model: percentatges ponderats per captures en servei, no mitjanes de percentatges horaris; mesures en una taula pròpia amb carpetes numerades i sense mesures implícites.
- El 3 i el 6 d’abril marcats com a festius i del 28 de març al 6 d’abril com a vacances escolars, perquè l’abril cau en Setmana Santa.
- Azure Maps en comptes del mapa de Bing, que Microsoft retirarà.
- Pàgines Mapa, Barris i Rànquing ocultes perquè només s’hi arribi des del menú.
- Finestres de 8 a 11 h per a la falta de bicis i de 9 a 12 h per a la falta de forats, els dies feiners, perquè és quan cada problema arriba al màxim.
- Alçada en quatre franges (menys de 20 m, 20–50 m, 50–100 m i 100 m o més) per comparar grups d’estacions prou grans.
- Llistes de prioritat limitades a 10 estacions i ordenades sobre tota la ciutat, no dins de cada districte.
- Mapa de calor per dia i hora fet amb una matriu i format condicional, sense visuals personalitzats: l’escala de color s’adapta als filtres.
- El selector d’indicador dels mapes té sempre una opció triada (falten bicis a Mapa, qualsevol desequilibri a Barris), perquè el títol i els valors no es puguin desquadrar.
- Vermell per a la falta de bicis i gris fosc per a la falta de forats a tot l’informe: línies, barres, targetes i barres de dades.

## Results & Insights

### Preguntes de negoci

| Pregunta | Resposta (abril del 2026) | Decisió |
|---|---|---|
| Quan es buiden les estacions? | Els dies feiners, el temps sense bicis passa del 5,6% a les 6 h al 16,2% a les 9 h. El cap de setmana no hi ha punta al matí: el màxim és a la tarda (12,5% a les 17 h). | Omplir abans de les 8 h els dies feiners i abans de les 16 h el cap de setmana. |
| On es buiden i on s’omplen? | Com més amunt, menys bicis: les estacions a menys de 20 m estan sense bicis el 2,5% del temps; les de 100 m o més, el 25,4%. A baix passa al revés: sense forats el 7,0% del temps. | Les bicis baixen soles: cal pujar-les. Al matí, prioritat a Gràcia, Horta-Guinardó i Nou Barris. |
| El problema es concentra en poques estacions? | Sí. 107 estacions, el 20% de la xarxa, sumen la meitat de les hores sense bici, i 76 (el 14%), la meitat de les hores sense forat. | Treballar amb una llista curta d’estacions prioritàries. |
| És un problema de capacitat? | Poc. Les estacions petites s’omplen una mica més (6,6% del temps sense forats fins a 18 places, 3,0% amb més de 30), però la relació és feble. Una de les més grans, de 52 places, està plena el 54% del temps els dies feiners de 9 a 12 h. | Moure bicis abans que ampliar estacions. |
| Quines estacions cal atendre primer? | Per omplir, els dies feiners de 8 a 11 h: C/ Maignon 31-41 (74% del temps sense bicis), C/ Sardenya 402 (72%), C/ Pau Alsina 54 (69%). Per buidar, de 9 a 12 h: Pl. Catalunya – la Rambla (71% del temps sense forats), C/ Àvila 94 (62%), C/ Bolívia 76 (59%). | Les dues llistes de 10 estacions de la pàgina Decisions. |

### Altres resultats

- A l’abril del 2026, amb 545 estacions amb dades i 14.825 places, les estacions van passar el 10,1% del temps en servei sense bicis i el 3,9% sense forats (ocupació mitjana del 37,7%, 9,4 bicis per estació). Sumant totes les estacions, són 37.434 hores sense bici i 14.581 sense forat.
- El pitjor moment de la setmana és dimarts a les 9 h (18,6% del temps sense bicis) i el millor, dilluns a les 6 h (4,5%).
- La part alta es buida: Sarrià-Sant Gervasi, Gràcia, Horta-Guinardó i Les Corts encapçalen el % sense bicis, amb l’Av. Diagonal 652 (41,1%) i 680 (38,9%) al capdamunt.
- Ciutat Vella i el front marítim s’omplen: el Pg. de Colom / Via Laietana està el 29% del temps sense forats.
- Per barris, el desequilibri més alt (sense bicis o sense forats) és a Sant Gervasi - la Bonanova (30,3% del temps), la Vall d’Hebron (28,7%) i Sarrià (28,6%).
- Qualitat de dades: 99,7% del temps en servei i 2 estacions sense captures. L’«Estación de TESTING (no usuarios)», primera del rànquing sense forats, s’ha exclòs del model. El barri i el districte de cada estació surten de la seva posició sobre els límits oficials.

## Limitations

- Un sol mes, l’abril del 2026, amb Setmana Santa: les conclusions valen per a aquest mes.
- Les dades són l’estat de cada estació cada cinc minuts, no viatges: diuen on falten bicis, no d’on venen ni on van.
- Cinc estacions no tenen alçada a les dades obertes i queden fora del gràfic per alçada.

## Future Improvements

- Publicar l’informe interactiu amb un enllaç públic.
- Comparar bicis mecàniques i elèctriques: les dades en tenen el detall.
- Ampliar a més mesos per veure l’estacionalitat.
- Automatitzar la refresca mensual.

---

## L’informe

Cinc pàgines amb un menú lateral propi. Les cinc en un sol fitxer: [informe en PDF](docs/bicing_barcelona_informe.pdf). En passar el ratolí per una estació o un barri, un tooltip en mostra els indicadors i el perfil per hora.

| Pàgina | Què mostra |
|---|---|
| [Resum](docs/01_resum.jpg) | Indicadors clau del mes, perfil per hora, mapa de calor per dia i hora, districtes i qualitat de les dades |
| [Mapa](docs/02_mapa.jpg) | Cada estació sobre el mapa de Barcelona, pintada segons l’indicador triat, i les estacions més afectades |
| [Barris](docs/03_barris.jpg) | Els 73 barris pintats segons l’indicador, amb els més afectats |
| [Rànquing](docs/04_ranquing.jpg) | Les estacions amb més temps sense bicis i sense forats, amb barres de dades |
| [Decisions](docs/05_decisions.jpg) | Quan i on cal reequilibrar: feiners i cap de setmana, alçada, les 10 estacions prioritàries per omplir i per buidar i quantes estacions concentren la meitat del problema |

![Pàgina Decisions de l’informe](docs/05_decisions.jpg)

## Dades i llicències

- **Estat i informació de les estacions:** [Open Data BCN](https://opendata-ajuntament.barcelona.cat), dataset `informacio-estacions-bicing`, fitxers mensuals de l’abril del 2026. Llicència CC BY 4.0. Sense dades personals.
- **Límits dels barris** (`data/barris.geojson`): Ajuntament de Barcelona / CartoBCN (CC BY), convertits a GeoJSON per Martín González al repositori [martgnz/bcn-geodata](https://github.com/martgnz/bcn-geodata) (MIT). L’informe llegeix el fitxer directament d’aquest repositori. Detalls a [data/README.md](data/README.md).

## Contingut del repositori

```
README.md                           Aquest document
sql/01_dim_estat.sql … 07_*.sql     SQL de Spark que construeix les taules del model, en ordre d’execució
sql/README.md                       Què fa cada script i de quines taules parteix
model/mesures.dax                   Les 36 mesures DAX, per carpetes
model/definition/                   Definició del model semàntic en TMDL (taules, relacions i connexió)
model/README.md                     Guia del model i de les mesures
data/barris.geojson                 Límits dels 73 barris (GeoJSON, WGS84) per a la pàgina Barris
data/README.md                      Origen i llicència dels límits dels barris
docs/01_resum.jpg … 05_decisions.jpg Captures de les cinc pàgines de l’informe
docs/bicing_barcelona_informe.pdf   Les cinc pàgines en PDF
```

## Autor

**Carles Sales** · [carlessales.com](https://carlessales.com) · [LinkedIn](https://www.linkedin.com/in/carlessanchosales/)
