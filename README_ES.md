[English](README.md) | **Español**

# Semiconductores I — La industria global de semiconductores (2010–2025)

Las ventas mundiales de semiconductores pasaron de **USD 298 mil millones en 2010 a USD 796 mil millones en 2025**, aproximadamente. ¿Cómo se distribuyó ese crecimiento entre regiones y empresas? En este estudio exploratorio uso **R** para comparar los destinos de los envíos, la evolución de mercados tecnológicos relacionados y el desempeño de cinco empresas en distintas etapas de la cadena de valor.

[Informe completo en español (PDF)](report/semiconductor_industry_2010_2025_ES.pdf) · [Versión en inglés](report/semiconductor_industry_2010_2025.pdf) · [Script en R](R/semiconductor_part_A_analysis.R) · [Las 12 figuras en español](figures/ES/)

## Hallazgos principales

| Dimensión | Resultado |
|---|---|
| Ventas regionales | Japón y Asia Pacífico concentraron la mayor parte de las ventas mundiales durante todo el período. Su participación conjunta bajó de aproximadamente 69% en 2010 a 61% en 2025. |
| Mercados relacionados | Entre 2012 y 2025, las ventas de semiconductores en dólares corrientes crecieron más rápido que la cantidad de teléfonos inteligentes enviados en el mundo. La comparación también incluye los ingresos mundiales por videojuegos. |
| Ingresos empresariales | Entre 2011 y 2025, NVIDIA y TSMC ganaron participación en los ingresos conjuntos de las cinco empresas. La participación de Intel cayó considerablemente. |
| Valoración bursátil | En 2025, la relación entre capitalización bursátil e ingresos anuales varió considerablemente entre empresas. NVIDIA se destacó por su elevada valoración en relación con sus ventas. |

## Gráficos destacados

### Ventas mundiales de semiconductores, 2010–2025

![Ventas mundiales anuales en dólares corrientes](figures/ES/figure_01_global_semiconductor_sales_ES.png)

### Participación en los ingresos de las cinco empresas, 2011 y 2025

![Cambios en la participación de cada empresa en los ingresos del grupo](figures/ES/figure_10_company_revenue_share_ES.png)

### Capitalización bursátil e ingresos anuales, 2025

![Capitalización bursátil e ingresos anuales de las cinco empresas](figures/ES/figure_12_market_cap_vs_revenue_ES.png)

## Empresas analizadas

| Empresa | País o región | Actividad principal |
|---|---|---|
| NVIDIA | Estados Unidos | Diseño de chips |
| AMD | Estados Unidos | Diseño de chips |
| Intel | Estados Unidos | Diseño y fabricación |
| TSMC | Taiwán | Fabricación de semiconductores |
| ASML | Países Bajos | Equipos de litografía |

## Datos y metodología

| Figuras | Fuentes | Análisis |
|---|---|---|
| 1–5 | World Semiconductor Trade Statistics (WSTS) | Ventas mundiales y regionales, participaciones, índices de crecimiento y cambios entre 2010 y 2025. |
| 6–7 | WSTS, Gartner, IDC y Newzoo | Índices de crecimiento (2012 = 100) y gráficos de dispersión para comparar ventas de semiconductores, envíos de teléfonos inteligentes e ingresos por videojuegos. |
| 8–10 | Informes anuales y estados financieros | Índices de ingresos empresariales (2011 = 100), ingresos y participación en el total del grupo en 2011 y 2025. |
| 11–12 | CompaniesMarketCap y estados financieros | Capitalización bursátil y su relación con los ingresos anuales en 2025. |

Agrupé los destinos de envío de WSTS en **Este** (Japón y Asia Pacífico) y **Oeste** (Américas y Europa). Usé índices de base fija para comparar el crecimiento de series expresadas en distintas unidades. Para calcular la participación de cada empresa dividí sus ingresos por la suma de los ingresos de las cinco firmas. El ejercicio fiscal de NVIDIA cierra a fines de enero, así que asigné cada ejercicio al año calendario que cubre casi por completo (2025 = ejercicio 2026); las otras cuatro empresas informan por año calendario.

[Datos originales](data/raw/) · [Artículos académicos e informes sectoriales](references/) · [Figuras en inglés](figures/EN/)

## Cómo reproducir el análisis

Desde la raíz del repositorio, instalá una vez los paquetes de R que te falten y ejecutá el script.

```r
install.packages(c("tidyverse", "readxl", "scales", "patchwork", "ggrepel", "ragg", "systemfonts"))
source("R/semiconductor_part_A_analysis.R")
```

Dos variables de entorno opcionales, definidas antes de `source()`, eligen qué exportar:

```r
Sys.setenv(SEMICON_FIG_LANGUAGE = "es")   # "en", "es" o "both" (predeterminado)
Sys.setenv(SEMICON_FIG_FORMAT = "both")   # "png" (predeterminado), "svg" o "both"
source("R/semiconductor_part_A_analysis.R")
```

Para exportar SVG hace falta un paquete más: `install.packages("svglite")`. Los SVG se guardan en `figures/EN/svg/` y `figures/ES/svg/`. Mantienen el texto como texto con un ancho fijo, así que el diseño se conserva en navegadores que no tienen la fuente. El SVG de la figura 10 carga Barlow Condensed desde Google Fonts cuando se inserta dentro de la página; como `<img>`, usa Arial Narrow u otra sans serif. Para volver a los valores predeterminados, ejecutá `Sys.unsetenv(c("SEMICON_FIG_LANGUAGE", "SEMICON_FIG_FORMAT"))`.

El script importa archivos Excel y CSV desde `data/raw/`, homogeneiza unidades y formatos y guarda las 12 figuras en inglés en `figures/EN/` y en español en `figures/ES/`. Las dos versiones salen del mismo código; solo cambian los textos y el formato de los números. Al ejecutarlo de nuevo sobrescribe esos archivos. La figura 10 usa la fuente Barlow Condensed si está instalada. Antes de exportar, los controles verifican que cada serie tenga una fila completa por año y sin valores faltantes (también después de unir las tablas), que las cinco empresas aparezcan en todos los años de 2011 a 2025, las sumas regionales, las bases de los índices, las participaciones en los ingresos y los datos de capitalización bursátil.

## Alcance y limitaciones

El análisis es descriptivo y no permite establecer causalidad. WSTS clasifica las ventas por destino de envío, por lo que los cambios de participación regional por sí solos no permiten identificar traslados de producción. La agrupación también oculta diferencias dentro de Asia Pacífico.

Las cinco empresas cumplen funciones distintas en la cadena de valor y pueden aplicar criterios contables diferentes. Las participaciones en los ingresos describen únicamente al grupo seleccionado. La capitalización bursátil refleja tanto las expectativas de los inversores como el desempeño actual.

La serie de smartphones combina ventas a usuarios finales de Gartner (2010–2021) con datos de envíos (estimaciones de Gartner para 2022–2023 e IDC para 2025). El dato de 2024 no pudo verificarse contra una publicación original. Las columnas `source`, `measure` y `reference` del archivo de datos lo registran año por año.

## De las tendencias regionales a Semiconductores II

La comparación regional dejó una pregunta abierta. ¿Cómo cambió la posición de China dentro de Asia Pacífico al intensificarse la rivalidad comercial y tecnológica con Estados Unidos? En [Semiconductores II](https://github.com/SantiagoCMarsicano/semiconductor-trade-policy-analysis/blob/main/README_ES.md) reconstruí series trimestrales separadas para China y el resto de Asia Pacífico y estudié quiebres estructurales, crecimiento relativo y cointegración. Las pruebas trimestrales aportaron evidencia insuficiente para confirmar un quiebre del crecimiento en 2018.

---

**[Santiago Castillo Marsicano](https://github.com/SantiagoCMarsicano)** · Economista y sociólogo · Análisis de datos · [Licencia](LICENSE)
