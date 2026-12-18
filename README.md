**English** | [Español](README_ES.md)

# Semiconductors I — The global semiconductor industry (2010–2025)

Worldwide semiconductor sales rose from about **USD 298 billion in 2010 to USD 796 billion in 2025**. How did that growth vary across regions and companies? In this exploratory study, I use **R** to compare shipment destinations, related technology markets and five firms at different stages of the semiconductor value chain.

[Full report (PDF)](report/semiconductor_industry_2010_2025.pdf) · [Spanish version](report/semiconductor_industry_2010_2025_ES.pdf) · [R script](R/semiconductor_part_A_analysis.R) · [All 12 figures in English](figures/EN/)

## Key findings

| Dimension | Finding |
|---|---|
| Regional sales | Japan and Asia Pacific together accounted for the largest share of worldwide sales throughout the period. Their combined share fell from about 69% in 2010 to 61% in 2025. |
| Related markets | From 2012 to 2025, semiconductor sales in current dollars grew faster than the number of smartphones shipped worldwide. The comparison also tracks global video game revenue. |
| Company revenue | NVIDIA and TSMC increased their shares of the five firms’ combined revenue between 2011 and 2025. Intel’s share fell sharply. |
| Valuation | The relationship between market capitalization and annual revenue varied widely across firms in 2025. NVIDIA stood out for its high valuation relative to sales. |

## Selected figures

### Worldwide semiconductor sales, 2010–2025

![Annual worldwide sales in current US dollars](figures/EN/figure_01_global_semiconductor_sales_EN.png)

### Share of the five firms’ combined revenue, 2011 and 2025

![Changes in each firm’s share of combined revenue](figures/EN/figure_10_company_revenue_share_EN.png)

### Market capitalization and annual revenue, 2025

![Market capitalization and annual revenue for the five firms](figures/EN/figure_12_market_cap_vs_revenue_EN.png)

## Companies in the study

| Company | Country or region | Main activity |
|---|---|---|
| NVIDIA | United States | Chip design |
| AMD | United States | Chip design |
| Intel | United States | Design and manufacturing |
| TSMC | Taiwan | Semiconductor manufacturing |
| ASML | Netherlands | Lithography equipment |

## Data and methods

| Figures | Sources | Analysis |
|---|---|---|
| 1–5 | World Semiconductor Trade Statistics (WSTS) | Worldwide sales, regional sales and shares, indexed growth and changes between 2010 and 2025. |
| 6–7 | WSTS, Gartner, IDC and Newzoo | Growth indices (2012 = 100) and scatterplots comparing semiconductor sales, smartphone shipments and video game revenue. |
| 8–10 | Annual reports and financial statements | Company revenue indices (2011 = 100), revenue levels and shares of the group total in 2011 and 2025. |
| 11–12 | CompaniesMarketCap and company financial statements | Market capitalization and its relationship to annual revenue in 2025. |

I grouped WSTS shipment destinations into **East** (Japan and Asia Pacific) and **West** (the Americas and Europe). I used fixed-base indices to compare growth across series measured in different units. Each company’s revenue share uses the combined revenue of the five firms as its denominator. NVIDIA’s fiscal year ends in late January, so each fiscal year is assigned to the calendar year it mostly covers (2025 = fiscal 2026); the other four firms report by calendar year.

[Raw data](data/raw/) · [Academic papers and industry reports](references/) · [Figures in Spanish](figures/ES/)

## Reproducing the analysis

From the repository root, install any missing R packages once, then run the script.

```r
install.packages(c("tidyverse", "readxl", "scales", "patchwork", "ggrepel", "ragg", "systemfonts"))
source("R/semiconductor_part_A_analysis.R")
```

Two optional environment variables, set before `source()`, choose what to export:

```r
Sys.setenv(SEMICON_FIG_LANGUAGE = "es")   # "en", "es" or "both" (default)
Sys.setenv(SEMICON_FIG_FORMAT = "both")   # "png" (default), "svg" or "both"
source("R/semiconductor_part_A_analysis.R")
```

SVG export needs one more package: `install.packages("svglite")`. SVG files go to `figures/EN/svg/` and `figures/ES/svg/`. They keep text as text with a fixed width, so the layout holds in browsers that lack the font. The figure 10 SVG loads Barlow Condensed from Google Fonts when the SVG is inlined in a page; as an `<img>`, it falls back to Arial Narrow or another sans-serif. To reset the variables, run `Sys.unsetenv(c("SEMICON_FIG_LANGUAGE", "SEMICON_FIG_FORMAT"))`.

The script imports Excel and CSV files from `data/raw/`, standardizes units and formats, and writes all 12 figures in English to `figures/EN/` and in Spanish to `figures/ES/`. Both versions come from the same code; only the text and number formats change. Running it again overwrites those files. Figure 10 uses the Barlow Condensed font if it is installed. Before exporting anything, it checks that each series has one complete row per year with no missing values (including after the joins), that all five firms appear in every year from 2011 to 2025, regional totals, index base values, company revenue shares and market capitalization observations.

## Scope and limitations

This descriptive analysis cannot establish causality. WSTS classifies sales by shipment destination, so changes in regional shares alone cannot establish where production moved. The regional grouping also hides differences within Asia Pacific.

The five firms play different roles in the supply chain and may follow different reporting conventions. Their revenue shares describe this group alone. Market capitalization reflects investor expectations as well as current performance.

The smartphone series combines Gartner sales to end users (2010–2021) with shipment figures (Gartner estimates for 2022–2023, IDC for 2025). The 2024 value could not be matched to a published source. The `source`, `measure` and `reference` columns of the data file record this year by year.

## From regional trends to Semiconductors II

The regional comparison leaves an open question. How did China’s position within Asia Pacific change as trade and technology tensions with the United States intensified? In [Semiconductors II](https://github.com/SantiagoCMarsicano/semiconductor-trade-policy-analysis), I reconstructed separate quarterly series for China and the rest of Asia Pacific and examined structural breaks, relative growth and cointegration. The quarterly tests found insufficient evidence to confirm a growth break in 2018.

---

**[Santiago Castillo Marsicano](https://github.com/SantiagoCMarsicano)** · Economist and sociologist · Data analytics · [License](LICENSE)
