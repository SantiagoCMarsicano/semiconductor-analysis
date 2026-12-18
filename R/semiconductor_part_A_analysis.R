# Semiconductor Industry 2010–2025 — Part A
# Bilingual figure script (English and Spanish)
#
# IMPORTANT:
# Run this script with the repository root as your working directory.
# Raw data expected in: data/raw/
#
# Every figure is built once from the data and exported in both languages.
# Only the text changes between versions: titles, axis labels, notes,
# legends and number formats (English: 62.4%, 4,638; Spanish: 62,4 %, 4.638).
#
# Output:
#   figures/EN/figure_XX_<name>_EN.png
#   figures/ES/figure_XX_<name>_ES.png
#
# Optional SVG copies for the web (same figures, vector format):
#   figures/EN/svg/figure_XX_<name>_EN.svg
#   figures/ES/svg/figure_XX_<name>_ES.svg
#
# Two environment variables control the export. Set them before running:
#   Sys.setenv(SEMICON_FIG_LANGUAGE = "es")   # "en", "es" or "both" (default)
#   Sys.setenv(SEMICON_FIG_FORMAT = "both")   # "png" (default), "svg" or "both"
#
# Figure 10 uses the Barlow Condensed font when it is installed
# (https://fonts.google.com/specimen/Barlow+Condensed). Otherwise it falls back
# to the default sans-serif font; the data and layout are the same.
# SVG files keep text as text. Each text element has a fixed length, so a
# browser without the font keeps the layout, and the figure 10 SVG asks the
# browser to load Barlow Condensed from Google Fonts when it can.

# Install once if needed:
# install.packages(c(
#   "tidyverse", "readxl", "scales", "patchwork", "ggrepel", "ragg", "systemfonts"
# ))
# For SVG export also: install.packages("svglite")

library(tidyverse)
library(readxl)
library(scales)
library(patchwork)
library(ggrepel)

raw_dir <- file.path("data", "raw")

# ---------------------------------------------------------------------------
# 1. TEXT DICTIONARY
# ---------------------------------------------------------------------------
# All visible text lives here. Keys are shared; only the values change.

texts <- list(
  en = list(
    suffix = "EN",
    decimal_mark = ".",
    big_mark = ",",
    percent_sep = "",
    pp = "pp",
    year = "Year",
    notes_header = "Notes:",
    events = c(
      A = "A = Cryptocurrency Mining Expansion (2017)",
      B = "B = COVID-19 & Semiconductor Crisis (2020)",
      C = "C = Generative AI Breakout Year (2023)"
    ),
    source_wsts = "Source: World Semiconductor Trade Statistics (WSTS).",
    source_companies = "Sources: Company annual reports and financial statements.",
    nvidia_note = "NVIDIA reports fiscal years ending in late January; each fiscal year is assigned to the calendar year it mostly covers (2025 = fiscal 2026).",
    regions = c(East = "East", West = "West"),
    markets = c(
      gaming = "Gaming",
      semiconductors = "Semiconductors",
      smartphones = "Smartphone"
    ),

    f1_title = "Global Semiconductor Sales",
    f1_subtitle = "Worldwide semiconductor sales, 2010–2025 (USD Billions)",
    sales_axis = "Sales (USD Billions)",

    f2_title = "Regional Semiconductor Sales",
    f2_subtitle = "East and West, 2010–2025 (USD Billions)",

    f3_title = "Share of Semiconductor Sales",
    f3_subtitle = "Regional market share 2010–2025",
    f3_y = "Market Share",

    f4_title = "Growth Index of Semiconductor Sales: East vs West",
    f4_subtitle = "Indexed growth comparison (2010 = 100)",
    f4_y = "Index (2010 = 100)",

    f5_title = "East vs West Share of Semiconductor Sales",
    f5_subtitle = "Comparison between 2010 and 2025",

    f6_title = "Evolution of Semiconductor, Gaming and Smartphone Markets",
    f6_subtitle = "Indexed growth comparison (2012 = 100)",
    f6_y = "Index (2012 = 100)",
    f6_source = paste(
      "Sources: WSTS, Newzoo, Gartner and IDC. Gaming and semiconductor series use revenue.",
      "Smartphones: Gartner sales to end users (2012–2021), Gartner shipment estimates (2022–2023),",
      "unverified source (2024) and IDC shipments (2025); see data/raw.",
      sep = "\n"
    ),

    f7_title = "Relationship Between Semiconductor Sales and Selected End Markets",
    f7a_title = "Smartphone Shipments vs. Semiconductor Sales",
    f7a_x = "Smartphone Shipments Index",
    f7b_title = "Gaming Revenue vs. Semiconductor Sales",
    f7b_x = "Gaming Market Index",
    f7_y = "Semiconductor Sales Index",
    f7_caption = c(
      "Sources: WSTS, Newzoo, Gartner and IDC. The smartphone series combines sales to end users (2012–2021) and shipments (2022–2025); see data/raw.",
      "Note: Point shading indicates time, from 2012 (lighter) to 2025 (darker).",
      "Scatterplots are intended for exploratory analysis and should not be interpreted as evidence of causality."
    ),

    f8_title = "Revenue Growth Index of Leading Semiconductor Firms",
    f8_subtitle = "Revenue growth comparison (2011 = 100)",
    f8_y = "Index (2011 = 100)",

    f9_title = "Revenue Comparison of Leading Semiconductor Firms",
    f9_subtitle = "2011 vs 2025 (USD Billions)",
    usd_billions = "USD Billions",

    f10_title = "Revenue shares of five semiconductor companies",
    f10_subtitle = "Share of the five companies’ combined revenue in 2011 and 2025",
    f10_y = "Share of revenue (%)",
    f10_caption = c(
      "Note: Figures in parentheses show changes in percentage points, calculated before rounding.",
      "Sources: Annual reports and financial statements of the five companies.",
      "NVIDIA reports fiscal years ending in late January; each fiscal year is assigned to the calendar year it mostly covers (2025 = fiscal 2026)."
    ),

    f11_title = "Market Capitalization of Leading Semiconductor Firms",
    f11_subtitle = "2025 (USD Billions)",
    f11_source = "Source: CompaniesMarketCap.",

    f12_title = "Market Capitalization versus Revenue",
    f12_subtitle = "Leading semiconductor firms, 2025",
    f12_x = "Revenue (USD Billions)",
    f12_y = "Market Capitalization (USD Billions)",
    f12_source = "Sources: CompaniesMarketCap; company annual reports and financial statements."
  ),

  es = list(
    suffix = "ES",
    decimal_mark = ",",
    big_mark = ".",
    percent_sep = " ",
    pp = "p. p.",
    year = "Año",
    notes_header = "Notas:",
    events = c(
      A = "A = Expansión de la minería de criptomonedas (2017)",
      B = "B = Pandemia de COVID-19 y crisis de los semiconductores (2020)",
      C = "C = Irrupción de la IA generativa (2023)"
    ),
    source_wsts = "Fuente: World Semiconductor Trade Statistics (WSTS).",
    source_companies = "Fuentes: Informes anuales y estados financieros de las empresas.",
    nvidia_note = "El ejercicio fiscal de NVIDIA cierra a fines de enero; cada ejercicio se asigna al año calendario que cubre casi por completo (2025 = ejercicio 2026).",
    regions = c(East = "Este", West = "Oeste"),
    markets = c(
      gaming = "Videojuegos",
      semiconductors = "Semiconductores",
      smartphones = "Smartphones"
    ),

    f1_title = "Ventas mundiales de semiconductores",
    f1_subtitle = "Ventas mundiales de semiconductores, 2010–2025 (miles de millones de USD)",
    sales_axis = "Ventas (miles de millones de USD)",

    f2_title = "Ventas regionales de semiconductores",
    f2_subtitle = "Este y Oeste, 2010–2025 (miles de millones de USD)",

    f3_title = "Participación en las ventas de semiconductores",
    f3_subtitle = "Participación de mercado regional, 2010–2025",
    f3_y = "Participación de mercado",

    f4_title = "Índice de crecimiento de las ventas de semiconductores: Este vs. Oeste",
    f4_subtitle = "Comparación del crecimiento indexado (2010 = 100)",
    f4_y = "Índice (2010 = 100)",

    f5_title = "Participación de Este y Oeste en las ventas de semiconductores",
    f5_subtitle = "Comparación entre 2010 y 2025",

    f6_title = "Evolución de los mercados de semiconductores, videojuegos y smartphones",
    f6_subtitle = "Comparación del crecimiento indexado (2012 = 100)",
    f6_y = "Índice (2012 = 100)",
    f6_source = paste(
      "Fuentes: WSTS, Newzoo, Gartner e IDC. Las series de videojuegos y semiconductores son ingresos.",
      "Smartphones: ventas a usuarios finales de Gartner (2012–2021), estimaciones de envíos de Gartner (2022–2023),",
      "fuente no verificada (2024) y envíos de IDC (2025); ver data/raw.",
      sep = "\n"
    ),

    f7_title = "Relación entre las ventas de semiconductores y mercados finales seleccionados",
    f7a_title = "Envíos de smartphones vs. ventas de semiconductores",
    f7a_x = "Índice de envíos de smartphones",
    f7b_title = "Ingresos de videojuegos vs. ventas de semiconductores",
    f7b_x = "Índice del mercado de videojuegos",
    f7_y = "Índice de ventas de semiconductores",
    f7_caption = c(
      "Fuentes: WSTS, Newzoo, Gartner e IDC. La serie de smartphones combina ventas a usuarios finales (2012–2021) y envíos (2022–2025); ver data/raw.",
      "Nota: La intensidad del color indica el tiempo, de 2012 (más claro) a 2025 (más oscuro).",
      "Los diagramas de dispersión son exploratorios y no deben interpretarse como evidencia de causalidad."
    ),

    f8_title = "Índice de ingresos de las principales empresas de semiconductores",
    f8_subtitle = "Comparación del crecimiento de los ingresos (2011 = 100)",
    f8_y = "Índice (2011 = 100)",

    f9_title = "Comparación de ingresos de las principales empresas de semiconductores",
    f9_subtitle = "2011 vs. 2025 (miles de millones de USD)",
    usd_billions = "Miles de millones de USD",

    f10_title = "Participación en los ingresos de cinco empresas de semiconductores",
    f10_subtitle = "Porcentaje de los ingresos conjuntos de las cinco empresas en 2011 y 2025",
    f10_y = "Participación en los ingresos (%)",
    f10_caption = c(
      "Nota: Los paréntesis indican la variación en puntos porcentuales, calculada antes del redondeo.",
      "Fuentes: Informes anuales y estados financieros de las cinco empresas.",
      "El ejercicio fiscal de NVIDIA cierra a fines de enero; cada ejercicio se asigna al año calendario que cubre casi por completo (2025 = ejercicio 2026)."
    ),

    f11_title = "Capitalización bursátil de las principales empresas de semiconductores",
    f11_subtitle = "2025 (miles de millones de USD)",
    f11_source = "Fuente: CompaniesMarketCap.",

    f12_title = "Capitalización bursátil versus ingresos",
    f12_subtitle = "Principales empresas de semiconductores, 2025",
    f12_x = "Ingresos (miles de millones de USD)",
    f12_y = "Capitalización bursátil (miles de millones de USD)",
    f12_source = "Fuentes: CompaniesMarketCap; informes anuales y estados financieros de las empresas."
  )
)

# Both dictionaries must define exactly the same keys.
stopifnot(setequal(names(texts$en), names(texts$es)))

# ---------------------------------------------------------------------------
# 2. SHARED STYLE
# ---------------------------------------------------------------------------

# 10.24 x 6.8267 inches at 150 dpi = 1536 x 1024 pixels.
# In RStudio each plot is also shown in the Plots pane; a display problem there
# never stops the export.
has_ragg <- requireNamespace("ragg", quietly = TRUE)

fig_format <- Sys.getenv("SEMICON_FIG_FORMAT", "png")
stopifnot(fig_format %in% c("png", "svg", "both"))
if (fig_format != "png" && !requireNamespace("svglite", quietly = TRUE)) {
  stop("SVG export needs the svglite package: install.packages(\"svglite\")")
}

save_plot <- function(plot_object, filename, figure_dir, web_fonts = NULL) {
  if (interactive()) try(print(plot_object), silent = TRUE)
  if (fig_format %in% c("png", "both")) {
    ggsave(
      filename = file.path(figure_dir, filename),
      plot = plot_object,
      width = 10.24,
      height = 6.8267,
      dpi = 150,
      bg = "white",
      device = if (has_ragg) ragg::agg_png else "png"
    )
  }
  if (fig_format %in% c("svg", "both")) {
    svg_dir <- file.path(figure_dir, "svg")
    dir.create(svg_dir, recursive = TRUE, showWarnings = FALSE)
    ggsave(
      filename = file.path(svg_dir, sub("\\.png$", ".svg", filename)),
      plot = plot_object,
      width = 10.24,
      height = 6.8267,
      bg = "white",
      device = svglite::svglite,
      web_fonts = web_fonts
    )
    # svglite names only the font found on this computer. Add fallbacks so
    # browsers without it use a similar sans-serif instead of a serif default.
    svg_file <- file.path(svg_dir, sub("\\.png$", ".svg", filename))
    svg_text <- readLines(svg_file, encoding = "UTF-8", warn = FALSE)
    svg_text <- gsub(
      'font-family: "Barlow Condensed"',
      'font-family: "Barlow Condensed", "Arial Narrow"',
      svg_text,
      fixed = TRUE
    )
    svg_text <- gsub(
      "(font-family: [^;']+)",
      "\\1, Arial, Helvetica, sans-serif",
      svg_text
    )
    writeLines(svg_text, svg_file, useBytes = TRUE)
  }
}

theme_semiconductor <- function() {
  theme_minimal(base_size = 12) +
    theme(
      plot.title = element_text(face = "bold", size = 17),
      plot.subtitle = element_text(size = 11),
      plot.caption = element_text(size = 8, hjust = 0),
      axis.title = element_text(size = 10),
      legend.position = "bottom",
      legend.title = element_blank(),
      panel.grid.minor = element_blank(),
      plot.margin = margin(10, 15, 10, 15)
    )
}

event_years <- tibble(
  year = c(2017, 2020, 2023),
  event = c("A", "B", "C")
)

company_colors <- c(
  "AMD"    = "#F8766D",
  "ASML"   = "#A3A500",
  "Intel"  = "#00BF7D",
  "NVIDIA" = "#00B0F6",
  "TSMC"   = "#E76BF3"
)

# Figure 10 keeps the palette of the December 2026 corrected version.
fig10_colors <- c(
  "Intel"  = "#1549B2",
  "NVIDIA" = "#087638",
  "TSMC"   = "#6924AA",
  "ASML"   = "#BA5000",
  "AMD"    = "#BD142F"
)

regional_palette <- c(
  "East" = "#F8766D",
  "West" = "#00BFC4"
)

technology_palette <- c(
  "gaming" = "#F8766D",
  "semiconductors" = "#00BA38",
  "smartphones" = "#619CFF"
)

fig10_font <- if (
  has_ragg &&
    requireNamespace("systemfonts", quietly = TRUE) &&
    "Barlow Condensed" %in% systemfonts::system_fonts()$family
) "Barlow Condensed" else ""

# Push overlapping labels apart while keeping them as close as possible
# to their data values. Used only for label positions, never for the data.
spread_labels <- function(y, min_gap, iterations = 200) {
  ord <- order(y)
  z <- y[ord]
  for (i in seq_len(iterations)) {
    moved <- FALSE
    for (k in seq_len(length(z) - 1)) {
      gap <- z[k + 1] - z[k]
      if (gap < min_gap - 1e-9) {
        shift <- (min_gap - gap) / 2
        z[k] <- z[k] - shift
        z[k + 1] <- z[k + 1] + shift
        moved <- TRUE
      }
    }
    if (!moved) break
  }
  out <- numeric(length(y))
  out[ord] <- z
  out
}

# ---------------------------------------------------------------------------
# 3. DATA
# ---------------------------------------------------------------------------

wsts_raw <- read_excel(
  file.path(raw_dir, "Historical_Billings_Report.xlsx"),
  sheet = "Monthly Data",
  col_names = FALSE,
  .name_repair = "minimal"
)

wsts_annual <- map_dfr(2010:2025, function(target_year) {

  year_row <- which(
    suppressWarnings(as.numeric(wsts_raw[[1]])) == target_year
  )[1]

  block <- wsts_raw[(year_row + 1):(year_row + 5), c(1, 14)]

  tibble(
    year = target_year,
    region = as.character(block[[1]]),
    sales_usd_thousands = as.numeric(block[[2]])
  )
}) %>%
  mutate(
    sales_usd_billions = sales_usd_thousands / 1e6
  )

global_sales <- wsts_annual %>%
  filter(region == "Worldwide") %>%
  select(year, semiconductor_sales = sales_usd_billions)

regional_sales <- wsts_annual %>%
  filter(region != "Worldwide") %>%
  mutate(
    macro_region = case_when(
      region %in% c("Japan", "Asia Pacific") ~ "East",
      region %in% c("Americas", "Europe") ~ "West",
      TRUE ~ NA_character_
    )
  ) %>%
  group_by(year, macro_region) %>%
  summarise(
    sales = sum(sales_usd_billions),
    .groups = "drop"
  )

regional_total <- regional_sales %>%
  group_by(year) %>%
  mutate(
    market_share = sales / sum(sales)
  ) %>%
  ungroup()

regional_index <- regional_sales %>%
  group_by(macro_region) %>%
  arrange(year) %>%
  mutate(
    growth_index = sales / first(sales) * 100
  ) %>%
  ungroup()

gaming <- read_excel(
  file.path(raw_dir, "global_gaming_market_revenue_2012_2025.xlsx")
) %>%
  transmute(
    year = Year,
    gaming = Revenue_usd_billions
  )

smartphones <- read_excel(
  file.path(raw_dir, "global_smartphone_shipments_2012_2025.xlsx")
) %>%
  transmute(
    year = year,
    smartphones = shipments_millions
  )

technology_markets <- global_sales %>%
  filter(year >= 2012) %>%
  inner_join(gaming, by = "year") %>%
  inner_join(smartphones, by = "year") %>%
  rename(semiconductors = semiconductor_sales)

technology_index <- technology_markets %>%
  mutate(
    semiconductors = semiconductors / first(semiconductors) * 100,
    gaming = gaming / first(gaming) * 100,
    smartphones = smartphones / first(smartphones) * 100
  ) %>%
  pivot_longer(
    cols = c(semiconductors, gaming, smartphones),
    names_to = "market",
    values_to = "index"
  )

scatter_data <- technology_markets %>%
  mutate(
    semiconductor_index = semiconductors / first(semiconductors) * 100,
    gaming_index = gaming / first(gaming) * 100,
    smartphone_index = smartphones / first(smartphones) * 100
  )

company_revenue <- read_excel(
  file.path(
    raw_dir,
    "data_raw_global_semiconductor_firms_revenue_2011_2025.xlsx"
  ),
  sheet = "Company_Revenues_billions"
) %>%
  pivot_longer(
    cols = -year,
    names_to = "company",
    values_to = "revenue"
  )

company_index <- company_revenue %>%
  group_by(company) %>%
  arrange(year) %>%
  mutate(
    revenue_index = revenue / first(revenue) * 100
  ) %>%
  ungroup()

revenue_share <- company_revenue %>%
  filter(year %in% c(2011, 2025)) %>%
  group_by(year) %>%
  mutate(
    total_selected_revenue = sum(revenue),
    share = revenue / total_selected_revenue * 100
  ) %>%
  ungroup()

share_change <- revenue_share %>%
  select(year, company, share) %>%
  pivot_wider(
    names_from = year,
    values_from = share,
    names_prefix = "share_"
  ) %>%
  mutate(
    change_pp = share_2025 - share_2011
  )

market_cap_2025 <- read_csv(
  file.path(raw_dir, "company_market_cap_2025.csv"),
  show_col_types = FALSE
) %>%
  transmute(
    company,
    ticker,
    year,
    market_cap_usd_billions,
    source,
    source_page,
    measurement
  )

company_2025 <- company_revenue %>%
  filter(year == 2025) %>%
  select(company, revenue) %>%
  left_join(
    market_cap_2025 %>%
      select(company, market_cap_usd_billions),
    by = "company"
  )

# ---------------------------------------------------------------------------
# 4. VALIDATION (runs before any figure is exported)
# ---------------------------------------------------------------------------

# Each yearly series must cover its full period once, with no missing values.
check_years <- function(df, years, cols, label) {
  ok <- nrow(df) == length(years) &&
    setequal(df$year, years) &&
    !anyDuplicated(df$year) &&
    !anyNA(df[cols])
  if (!ok) stop("Validation failed: ", label, " must have one complete row per year ",
                min(years), "-", max(years), call. = FALSE)
}

check_years(global_sales, 2010:2025, "semiconductor_sales", "WSTS worldwide sales")
check_years(gaming, 2012:2025, "gaming", "gaming revenue")
check_years(filter(smartphones, year >= 2012), 2012:2025, "smartphones", "smartphone shipments")
# inner_join() drops unmatched years silently, so check the joined table too.
check_years(technology_markets, 2012:2025,
            c("semiconductors", "gaming", "smartphones"), "joined technology markets")

# Two regional blocs per year, 2010-2025.
stopifnot(
  nrow(regional_sales) == 32,
  setequal(regional_sales$macro_region, c("East", "West")),
  !anyNA(regional_sales$sales),
  !anyDuplicated(regional_sales[c("year", "macro_region")])
)

# Company revenue: the five expected firms, every year 2011-2025, once each.
expected_companies <- c("NVIDIA", "AMD", "Intel", "TSMC", "ASML")
stopifnot(
  setequal(company_revenue$company, expected_companies),
  nrow(company_revenue) == length(expected_companies) * length(2011:2025),
  nrow(dplyr::distinct(company_revenue, company, year)) == nrow(company_revenue),
  all(table(company_revenue$company, company_revenue$year) == 1),
  setequal(company_revenue$year, 2011:2025),
  !anyNA(company_revenue$revenue),
  all(company_revenue$revenue > 0)
)

# East + West must reproduce Worldwide sales, allowing for tiny rounding differences.
regional_validation <- regional_sales %>%
  group_by(year) %>%
  summarise(regional_sum = sum(sales), .groups = "drop") %>%
  left_join(global_sales, by = "year") %>%
  mutate(
    difference = regional_sum - semiconductor_sales
  )

stopifnot(max(abs(regional_validation$difference)) < 0.001)

# Index bases.
stopifnot(all(round(filter(regional_index, year == 2010)$growth_index, 8) == 100))
stopifnot(all(round(filter(technology_index, year == 2012)$index, 8) == 100))
stopifnot(all(round(filter(company_index, year == 2011)$revenue_index, 8) == 100))

# Revenue shares must sum to 100% within each comparison year.
share_check <- revenue_share %>%
  group_by(year) %>%
  summarise(total_share = sum(share), .groups = "drop")

stopifnot(all(abs(share_check$total_share - 100) < 1e-8))

# Market-cap file should contain one 2025 observation for each selected company.
stopifnot(nrow(market_cap_2025) == 5)
stopifnot(all(market_cap_2025$year == 2025))
stopifnot(
  setequal(
    market_cap_2025$company,
    c("NVIDIA", "TSMC", "ASML", "AMD", "Intel")
  )
)
stopifnot(all(!is.na(company_2025$market_cap_usd_billions)))

message("Validation checks passed.")

# ---------------------------------------------------------------------------
# 5. FIGURES
# ---------------------------------------------------------------------------

build_figures <- function(lang = c("en", "es")) {

  lang <- match.arg(lang)
  tx <- texts[[lang]]
  figure_dir <- file.path("figures", tx$suffix)
  dir.create(figure_dir, recursive = TRUE, showWarnings = FALSE)

  fig_name <- function(stem) paste0(stem, "_", tx$suffix, ".png")

  # Number formats for this language.
  num <- function(x, accuracy = 1, ...) {
    number(
      x,
      accuracy = accuracy,
      big.mark = tx$big_mark,
      decimal.mark = tx$decimal_mark,
      ...
    )
  }
  pct <- function(x, accuracy = 0.1) paste0(num(x, accuracy), tx$percent_sep, "%")
  axis_num <- function(x) num(x, accuracy = 1)
  axis_pct <- function(x) pct(x, accuracy = 1)

  event_notes <- paste(c(tx$notes_header, tx$events), collapse = "\n")
  with_events <- function(source) paste0(event_notes, "\n\n", source)

  event_layers <- function(label_y, vjust = 0.5) {
    list(
      geom_vline(
        data = event_years,
        aes(xintercept = year),
        linetype = "dashed",
        linewidth = 0.5,
        colour = "grey45"
      ),
      geom_text(
        data = event_years,
        aes(x = year, y = label_y, label = event),
        inherit.aes = FALSE,
        vjust = vjust,
        size = 3
      )
    )
  }

  region_scale <- scale_colour_manual(
    values = regional_palette,
    labels = tx$regions
  )

  # Figure 1 -----------------------------------------------------------------
  p1 <- ggplot(global_sales, aes(year, semiconductor_sales)) +
    geom_line(linewidth = 1.1, colour = "#1F4E79") +
    geom_point(size = 2, colour = "#1F4E79") +
    event_layers(min(global_sales$semiconductor_sales) + 8, vjust = 1) +
    scale_x_continuous(breaks = seq(2010, 2024, 2)) +
    scale_y_continuous(labels = axis_num) +
    labs(
      title = tx$f1_title,
      subtitle = tx$f1_subtitle,
      x = tx$year,
      y = tx$sales_axis,
      caption = with_events(tx$source_wsts)
    ) +
    theme_semiconductor()

  save_plot(p1, fig_name("figure_01_global_semiconductor_sales"), figure_dir)

  # Figure 2 -----------------------------------------------------------------
  p2 <- ggplot(regional_sales, aes(year, sales, colour = macro_region)) +
    geom_line(linewidth = 1.1) +
    geom_point(size = 2) +
    event_layers(min(regional_sales$sales) + 8, vjust = 1) +
    region_scale +
    scale_x_continuous(breaks = seq(2010, 2024, 2)) +
    scale_y_continuous(labels = axis_num) +
    labs(
      title = tx$f2_title,
      subtitle = tx$f2_subtitle,
      x = tx$year,
      y = tx$sales_axis,
      caption = with_events(tx$source_wsts)
    ) +
    theme_semiconductor()

  save_plot(p2, fig_name("figure_02_regional_semiconductor_sales"), figure_dir)

  # Figure 3 -----------------------------------------------------------------
  p3 <- ggplot(
    regional_total,
    aes(year, market_share * 100, colour = macro_region)
  ) +
    geom_line(linewidth = 1.1) +
    geom_point(size = 2) +
    event_layers(27.5) +
    region_scale +
    scale_x_continuous(breaks = seq(2010, 2024, 2)) +
    scale_y_continuous(labels = axis_pct, limits = c(25, 75)) +
    labs(
      title = tx$f3_title,
      subtitle = tx$f3_subtitle,
      x = tx$year,
      y = tx$f3_y,
      caption = with_events(tx$source_wsts)
    ) +
    theme_semiconductor()

  save_plot(p3, fig_name("figure_03_regional_market_share"), figure_dir)

  # Figure 4 -----------------------------------------------------------------
  p4 <- ggplot(regional_index, aes(year, growth_index, colour = macro_region)) +
    geom_line(linewidth = 1.1) +
    geom_point(size = 2) +
    geom_hline(yintercept = 100, linetype = "dotted", colour = "grey60") +
    event_layers(88) +
    region_scale +
    scale_x_continuous(breaks = seq(2010, 2024, 2)) +
    scale_y_continuous(labels = axis_num) +
    labs(
      title = tx$f4_title,
      subtitle = tx$f4_subtitle,
      x = tx$year,
      y = tx$f4_y,
      caption = with_events(tx$source_wsts)
    ) +
    theme_semiconductor()

  save_plot(p4, fig_name("figure_04_regional_growth_index"), figure_dir)

  # Figure 5 -----------------------------------------------------------------
  share_comparison <- regional_total %>%
    filter(year %in% c(2010, 2025)) %>%
    mutate(
      year = factor(year),
      label = paste0(tx$regions[macro_region], "\n", pct(market_share * 100))
    )

  p5 <- ggplot(
    share_comparison,
    aes(x = "", y = market_share, fill = macro_region)
  ) +
    geom_col(width = 1, colour = "white", linewidth = 0.4) +
    coord_polar(theta = "y") +
    facet_wrap(~ year) +
    geom_text(
      aes(label = label),
      position = position_stack(vjust = 0.5),
      size = 4
    ) +
    scale_fill_manual(values = regional_palette, labels = tx$regions) +
    labs(
      title = tx$f5_title,
      subtitle = tx$f5_subtitle,
      x = NULL,
      y = NULL,
      caption = tx$source_wsts
    ) +
    theme_void(base_size = 12) +
    theme(
      plot.background = element_rect(fill = "white", colour = NA),
      panel.background = element_rect(fill = "white", colour = NA),
      strip.background = element_rect(fill = "white", colour = NA),
      plot.title = element_text(face = "bold", size = 17),
      plot.subtitle = element_text(size = 11, margin = margin(b = 12)),
      plot.caption = element_text(size = 8, hjust = 0),
      legend.position = "bottom",
      legend.title = element_blank(),
      strip.text = element_text(face = "bold", size = 11)
    )

  save_plot(p5, fig_name("figure_05_regional_market_share_comparison"), figure_dir)

  # Figure 6 -----------------------------------------------------------------
  p6 <- ggplot(technology_index, aes(year, index, colour = market)) +
    geom_line(linewidth = 1.1) +
    geom_point(size = 2) +
    event_layers(88) +
    scale_colour_manual(
      values = technology_palette,
      labels = tx$markets,
      breaks = c("gaming", "semiconductors", "smartphones")
    ) +
    scale_x_continuous(breaks = seq(2012, 2024, 2)) +
    scale_y_continuous(labels = axis_num) +
    labs(
      title = tx$f6_title,
      subtitle = tx$f6_subtitle,
      x = tx$year,
      y = tx$f6_y,
      caption = with_events(tx$f6_source)
    ) +
    theme_semiconductor()

  save_plot(p6, fig_name("figure_06_semiconductors_smartphones_gaming_index"), figure_dir)

  # Figure 7 -----------------------------------------------------------------
  highlight_years <- scatter_data %>%
    filter(year %in% c(2012, 2015, 2018, 2021, 2025))

  scatter_panel <- function(x_var, title, x_label) {
    ggplot(scatter_data, aes(.data[[x_var]], semiconductor_index)) +
      geom_point(aes(colour = year), size = 2.8) +
      scale_colour_gradient(low = "#C9DCF2", high = "#004C99") +
      geom_smooth(
        method = "lm",
        formula = y ~ x,
        se = FALSE,
        linetype = "dashed",
        linewidth = 0.8,
        colour = "grey45"
      ) +
      geom_text_repel(
        data = highlight_years,
        aes(label = year),
        size = 3,
        colour = "#1F4E79",
        min.segment.length = 0,
        seed = 2025
      ) +
      scale_x_continuous(labels = axis_num) +
      scale_y_continuous(labels = axis_num) +
      labs(title = title, x = x_label, y = tx$f7_y) +
      theme_semiconductor() +
      theme(
        legend.position = "none",
        plot.title = element_text(size = 11, face = "bold")
      )
  }

  p7 <- (
    scatter_panel("smartphone_index", tx$f7a_title, tx$f7a_x) +
      scatter_panel("gaming_index", tx$f7b_title, tx$f7b_x)
  ) +
    plot_annotation(
      title = tx$f7_title,
      caption = paste(tx$f7_caption, collapse = "\n"),
      theme = theme(
        plot.title = element_text(face = "bold", size = 17),
        plot.caption = element_text(size = 8, hjust = 0)
      )
    )

  save_plot(p7, fig_name("figure_07_scatter_semiconductors_related_markets"), figure_dir)

  # Figure 8 -----------------------------------------------------------------
  p8 <- ggplot(company_index, aes(year, revenue_index, colour = company)) +
    geom_line(linewidth = 1.05) +
    geom_point(size = 1.8) +
    event_layers(40) +
    scale_colour_manual(values = company_colors) +
    scale_x_continuous(breaks = seq(2011, 2025, 2)) +
    scale_y_continuous(labels = axis_num) +
    labs(
      title = tx$f8_title,
      subtitle = tx$f8_subtitle,
      x = tx$year,
      y = tx$f8_y,
      caption = with_events(paste0(tx$source_companies, "\n", tx$nvidia_note))
    ) +
    theme_semiconductor()

  save_plot(p8, fig_name("figure_08_company_revenue_index"), figure_dir)

  # Figure 9 -----------------------------------------------------------------
  company_comparison <- company_revenue %>%
    filter(year %in% c(2011, 2025)) %>%
    mutate(
      year = factor(year),
      company = factor(company, levels = c("AMD", "ASML", "Intel", "TSMC", "NVIDIA"))
    )

  p9 <- ggplot(company_comparison, aes(company, revenue, fill = year)) +
    geom_col(position = position_dodge(width = 0.75), width = 0.65) +
    geom_text(
      aes(label = num(revenue, accuracy = 0.1)),
      position = position_dodge(width = 0.75),
      hjust = -0.08,
      size = 3.2
    ) +
    coord_flip() +
    scale_fill_manual(values = c("2011" = "#9CB7D9", "2025" = "#003B73")) +
    scale_y_continuous(labels = axis_num, expand = expansion(mult = c(0, 0.08))) +
    labs(
      title = tx$f9_title,
      subtitle = tx$f9_subtitle,
      x = NULL,
      y = tx$usd_billions,
      caption = paste0(tx$source_companies, "\n", tx$nvidia_note)
    ) +
    theme_semiconductor()

  save_plot(p9, fig_name("figure_09_company_revenues_2011_2025"), figure_dir)

  # Figure 10 ----------------------------------------------------------------
  # Slope chart in the style of the corrected December 2026 version.
  # Points are drawn at the exact unrounded shares; labels show the rounded
  # values. Only label positions are spread apart to avoid overlaps.
  major_companies <- c("Intel", "NVIDIA", "TSMC")

  fig10_data <- revenue_share %>%
    left_join(share_change %>% select(company, change_pp), by = "company") %>%
    mutate(
      year = as.numeric(year),
      point_size = if_else(company %in% major_companies, 3.6, 1.6)
    )

  fig10_left <- fig10_data %>%
    filter(year == 2011) %>%
    mutate(
      label_y = spread_labels(share, min_gap = 4.6),
      label = paste0(company, "  ", pct(share))
    )

  fig10_right <- fig10_data %>%
    filter(year == 2025) %>%
    mutate(
      label_y = spread_labels(share, min_gap = 4.6),
      label = paste0(
        company, "  ", pct(share), "  (",
        num(change_pp, accuracy = 0.1, style_positive = "plus", style_negative = "minus"),
        " ", tx$pp, ")"
      )
    )

  ink <- "#161D24"
  grid_colour <- "#D1D7DC"
  axis_colour <- "#545C65"

  p10 <- ggplot(fig10_data, aes(year, share, colour = company, group = company)) +
    geom_segment(
      data = fig10_left,
      aes(x = 2011, xend = 2010.3, y = share, yend = label_y),
      linewidth = 0.35,
      alpha = 0.8
    ) +
    geom_segment(
      data = fig10_right,
      aes(x = 2025, xend = 2025.7, y = share, yend = label_y),
      linewidth = 0.35,
      alpha = 0.8
    ) +
    geom_line(linewidth = 1.2) +
    geom_point(aes(size = point_size)) +
    scale_size_identity() +
    geom_text(
      data = fig10_left,
      aes(x = 2010.2, y = label_y, label = label),
      hjust = 1,
      size = 4.9,
      fontface = "bold",
      family = fig10_font
    ) +
    geom_text(
      data = fig10_right,
      aes(x = 2025.8, y = label_y, label = label),
      hjust = 0,
      size = 4.9,
      fontface = "bold",
      family = fig10_font
    ) +
    scale_colour_manual(values = fig10_colors) +
    scale_x_continuous(
      breaks = c(2011, 2025),
      limits = c(2006.3, 2032.6),
      expand = c(0, 0)
    ) +
    scale_y_continuous(
      labels = axis_pct,
      limits = c(0, 80),
      breaks = seq(0, 80, 20),
      expand = expansion(mult = c(0, 0.02))
    ) +
    labs(
      title = tx$f10_title,
      subtitle = tx$f10_subtitle,
      x = NULL,
      y = tx$f10_y,
      caption = paste(tx$f10_caption, collapse = "\n")
    ) +
    theme_minimal(base_size = 14, base_family = fig10_font) +
    theme(
      text = element_text(colour = ink),
      plot.title = element_text(face = "bold", size = 26, margin = margin(b = 8)),
      plot.subtitle = element_text(size = 17, margin = margin(b = 18)),
      plot.title.position = "plot",
      plot.caption.position = "plot",
      plot.caption = element_text(size = 12, hjust = 0, lineheight = 1.7, margin = margin(t = 14)),
      axis.title.y = element_text(size = 15, margin = margin(r = 10)),
      axis.text.y = element_text(size = 15, colour = ink),
      axis.text.x = element_text(size = 17, face = "bold", colour = ink),
      axis.line.x = element_line(colour = axis_colour, linewidth = 0.5),
      panel.grid.major.y = element_line(colour = grid_colour, linetype = "dashed", linewidth = 0.4),
      panel.grid.major.x = element_blank(),
      panel.grid.minor = element_blank(),
      legend.position = "none",
      plot.margin = margin(18, 30, 14, 30)
    )

  save_plot(
    p10,
    fig_name("figure_10_company_revenue_share"),
    figure_dir,
    web_fonts = if (fig10_font != "") list(
      "https://fonts.googleapis.com/css2?family=Barlow+Condensed:wght@400;700&display=swap"
    )
  )

  # Figure 11 ----------------------------------------------------------------
  p11 <- market_cap_2025 %>%
    mutate(company = fct_reorder(company, market_cap_usd_billions)) %>%
    ggplot(aes(company, market_cap_usd_billions)) +
    geom_col(fill = "#003B73", width = 0.65) +
    geom_text(
      aes(label = num(market_cap_usd_billions, accuracy = 1)),
      hjust = -0.08,
      size = 3.4
    ) +
    coord_flip() +
    scale_y_continuous(labels = axis_num, expand = expansion(mult = c(0, 0.12))) +
    labs(
      title = tx$f11_title,
      subtitle = tx$f11_subtitle,
      x = NULL,
      y = tx$usd_billions,
      caption = tx$f11_source
    ) +
    theme_semiconductor() +
    theme(legend.position = "none")

  save_plot(p11, fig_name("figure_11_market_cap_2025"), figure_dir)

  # Figure 12 ----------------------------------------------------------------
  p12 <- ggplot(company_2025, aes(revenue, market_cap_usd_billions)) +
    geom_point(size = 3.5, colour = "#0055A4") +
    geom_text_repel(
      aes(label = company),
      size = 3.5,
      fontface = "bold",
      min.segment.length = 0,
      seed = 2025
    ) +
    scale_x_continuous(labels = axis_num) +
    scale_y_continuous(labels = axis_num) +
    labs(
      title = tx$f12_title,
      subtitle = tx$f12_subtitle,
      x = tx$f12_x,
      y = tx$f12_y,
      caption = paste0(tx$f12_source, "\n", tx$nvidia_note)
    ) +
    theme_semiconductor() +
    theme(legend.position = "none")

  save_plot(p12, fig_name("figure_12_market_cap_vs_revenue"), figure_dir)

  message("[DONE] 12 figures exported to ", figure_dir)
  invisible(figure_dir)
}

# ---------------------------------------------------------------------------
# 6. RUN
# ---------------------------------------------------------------------------

language <- Sys.getenv("SEMICON_FIG_LANGUAGE", "both")
stopifnot(language %in% c("en", "es", "both"))

for (lang in if (language == "both") c("en", "es") else language) {
  build_figures(lang)
}
