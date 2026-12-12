Park Access and Health Across NYC Neighborhoods
================
Irene Wen, Maxwell J Dooley, Ryan Kao, Wenda Yoanda

This document covers the first stage of our project: finding and
assessing the data, collecting and cleaning it, and exploring it. Formal
regression models come in the next stage and are not included here.

# Research questions

From our submitted proposal:

1.  **Equity in park access:** Is park access equitably distributed
    across NYC neighborhoods? How does it differ by borough and
    neighborhood poverty level?
2.  **Park access and health:** Is lower park access associated with
    higher estimated prevalence of depression, current asthma, and high
    blood pressure?
3.  **Role of socioeconomic conditions:** Do these associations persist
    after accounting for neighborhood poverty?

Several exploratory results below run against these expectations. How
the questions changed in response is documented in the final report.

Our unit of analysis is the 2020 **Neighborhood Tabulation Area (NTA)**.
We use only residential NTAs (NYC Planning `ntatype = 0`). Parks,
airports, cemeteries and other special NTAs have few or no residents.

# Data sources

| Dataset | Source | Period | Geography | What we use |
|:---|:---|:---|:---|:---|
| Walking distance to a park (indicator 2388, measure 1224) | [NYC Environment & Health Data Portal](https://a816-dohbesp.nyc.gov/IndicatorPublic/data-explorer/active-design/?id=2388) | Released as 2023 (2017 population estimates) | NTA 2020 | % of residents within walking distance of a park |
| Neighborhood poverty (indicator 103, measure 221) | [NYC Environment & Health Data Portal](https://a816-dohbesp.nyc.gov/IndicatorPublic/data-explorer/economic-conditions/?id=103) | 2019–23 ACS | NTA 2020 | % of residents below the federal poverty level |
| PLACES: Census Tract Data, 2025 release | [CDC](https://data.cdc.gov/d/yjkw-uj5s) | 2023 BRFSS | 2020 census tract | Crude prevalence of depression, current asthma, high blood pressure; adult population |
| 2020 census tract to NTA equivalency | [NYC Department of City Planning](https://data.cityofnewyork.us/d/hm78-6dwm) | 2020 | tract → NTA | Tract GEOID, NTA code |
| 2020 NTA boundaries | [NYC Department of City Planning](https://data.cityofnewyork.us/d/9nt8-h7nd) | 2020 | NTA 2020 | NTA code, name, borough, type, polygons |
| Portal geography lookup | [NYC Health EHDP-data GitHub](https://github.com/nychealth/EHDP-data/tree/production/geography) | — | NTA 2020 | Portal neighborhood names (used as a cross-check) |

**What each measure captures**

- **Park access** measures *proximity*: the share of residents within a
  quarter mile of a small park entrance (such as a playground or sitting
  area) or a half mile of a large park entrance. It says nothing about
  park size, quality, safety or tree canopy, so we call it “park
  access”, not “green space”. The portal lists it as 2023, but it was
  calculated by overlaying NYC Parks service areas on **2017** tract
  population estimates.
- **Poverty** comes from American Community Survey 5-year estimates
  (2019–23), published by NYC Health at the NTA level. The portal’s
  short description mentions households, but the calculation counts
  **people**: residents whose income is below the federal poverty level,
  out of all residents whose poverty status is known (see [Measure
  definitions](#measure-definitions)).
- **CDC PLACES** prevalences are *modeled* small-area estimates
  (multilevel regression and poststratification using BRFSS survey data
  and Census demographics), not direct counts. They are **crude**, not
  age-adjusted, so neighborhoods with older adults tend to show more
  high blood pressure. CDC does not report tracts with fewer than 50
  adults. See the [PLACES
  methodology](https://www.cdc.gov/places/methodology/index.html).
- **Geography.** Park access and poverty are published by NTA, while
  PLACES is published by census tract. Every 2020 NTA is made of whole
  2020 tracts, so we use NYC Planning’s equivalency file to assign each
  tract to exactly one NTA and then combine tracts into NTAs.
- **Timing.** PLACES (2023 BRFSS) and poverty (2019–23) are close in
  time. Park access is based on older population data (2017), which we
  note as a limitation.

# Collect data

Raw files live in `data/raw/` and are **never modified** by this
document. They were downloaded on November 30, 2026 from each provider’s
public API or GitHub repository. A file is downloaded only if it is
missing, so knitting with the files already in the repo does not touch
`data/raw/`. The Health Data Portal files are pinned to a fixed commit
of its GitHub repository. We automated data collection to improve
reproducibility, preserve raw data, and ensure consistent data versions.
AI was used to troubleshoot R code.

``` r
ehdp_url = "https://raw.githubusercontent.com/nychealth/EHDP-data/b14bdcf5f09f8f1d8cdd1b533fa4e18e9ee66534/"

source_df =
  tribble(
    ~file,                            ~url,
    "ehdp_park_access_2388.json",     str_c(ehdp_url, "indicators/data/2388.json"),
    "ehdp_poverty_103.json",          str_c(ehdp_url, "indicators/data/103.json"),
    "ehdp_metadata.json",             str_c(ehdp_url, "indicators/metadata/metadata.json"),
    "ehdp_time_periods.json",         str_c(ehdp_url, "indicators/metadata/TimePeriods.json"),
    "ehdp_geo_lookup.csv",            str_c(ehdp_url, "geography/GeoLookup.csv"),
    "cdc_places_2025_nyc_tracts.csv", "https://data.cdc.gov/resource/yjkw-uj5s.csv?$where=countyfips%20in%20%28%2736005%27%2C%2736047%27%2C%2736061%27%2C%2736081%27%2C%2736085%27%29&$order=tractfips&$limit=5000",
    "dcp_tract_to_nta_2020.csv",      "https://data.cityofnewyork.us/resource/hm78-6dwm.csv?$limit=5000&$order=geoid",
    "dcp_nta_2020.geojson",           "https://data.cityofnewyork.us/resource/9nt8-h7nd.geojson?$limit=1000&$order=nta2020"
  ) |>
  mutate(path = file.path("data/raw", file))

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)
dir.create("data/clean", recursive = TRUE, showWarnings = FALSE)

source_df |>
  filter(!file.exists(path)) |>
  with(walk2(url, path, \(url, path) download.file(url, path, mode = "wb")))
```

The CDC request keeps only the five NYC counties: Bronx (36005), Kings
(36047), New York (36061), Queens (36081) and Richmond (36085). We
record each raw file’s size and MD5 checksum so that anyone re-running
this document can confirm they have identical inputs.

``` r
source_manifest_df =
  source_df |>
  mutate(
    bytes = file.size(path),
    md5 = unname(tools::md5sum(path))
  ) |>
  select(file, url, bytes, md5)

source_manifest_df |>
  select(file, bytes, md5) |>
  knitr::kable()
```

| file                           |   bytes | md5                              |
|:-------------------------------|--------:|:---------------------------------|
| ehdp_park_access_2388.json     |   23529 | e05cfc51905a95c06d6ecb43db171fe3 |
| ehdp_poverty_103.json          |  411527 | 3918547499f31dd5c01b0de98f576549 |
| ehdp_metadata.json             | 2026895 | adc2e414b27b90c673583a443ce19dba |
| ehdp_time_periods.json         |   38489 | d4244c6678301e440a24ce16a913a134 |
| ehdp_geo_lookup.csv            |   74239 | 8487f73af494c64a2e08bbac5d3cb133 |
| cdc_places_2025_nyc_tracts.csv | 2150284 | 2ac07cb070b756460609eb3cef9403bb |
| dcp_tract_to_nta_2020.csv      |  399748 | 222bf488ff07349746544a09c0b2b26d |
| dcp_nta_2020.geojson           | 4586084 | 2dddbbd9f2f3633d72bad937cbbc626e |

## Measure definitions

These definitions are read directly from the portal’s metadata file.

``` r
fromJSON("data/raw/ehdp_metadata.json", simplifyVector = FALSE) |>
  keep(\(ind) ind$IndicatorID %in% c(2388, 103)) |>
  map(\(ind) tibble(
    indicator = ind$IndicatorName,
    measure_id = map_int(ind$Measures, "MeasureID"),
    how_calculated = map_chr(ind$Measures, "how_calculated", .default = NA)
  )) |>
  list_rbind() |>
  filter(measure_id %in% c(1224, 221)) |>
  knitr::kable()
```

| indicator | measure_id | how_calculated |
|:---|---:|:---|
| Neighborhood poverty | 221 | Estimated number of people for whom poverty status is determined, whose annual income falls below 100% of the federal poverty level, divided by the number of people for whom poverty status is determined; expressed as percent. |
| Walking distance to a park | 1224 | A map of “walk-to-a-park service areas” from the NYC Parks Department was overlayed onto a map of 2017 population estimates by census tract to calculate the percentage of the population that potentially live within the service area. These percentages were aggregated up to a neighborhood level. |

# Clean data

## Residential NTAs

``` r
nta_sf =
  st_read("data/raw/dcp_nta_2020.geojson", quiet = TRUE) |>
  rename_with(tolower) |>
  select(nta_id = nta2020, nta_name = ntaname, borough = boroname, nta_type = ntatype)

nta_ref_df =
  nta_sf |>
  st_drop_geometry() |>
  as_tibble() |>
  mutate(nta_type = as.character(nta_type))

residential_df = filter(nta_ref_df, nta_type == "0")

stopifnot(n_distinct(nta_ref_df$nta_id) == nrow(nta_ref_df))

nta_ref_df |>
  count(nta_type, name = "n_nta") |>
  knitr::kable()
```

| nta_type | n_nta |
|:---------|------:|
| 0        |   197 |
| 5        |     1 |
| 6        |     8 |
| 7        |    14 |
| 8        |     2 |
| 9        |    40 |

There are 262 NTAs in total, and 197 of them are residential
(`ntatype = 0`).

## Park access and poverty

The portal identifies each NTA with a numeric `GeoID` made of the county
FIPS code followed by the last four characters of the NYC Planning NTA
code. For example, `BX0101` (Bronx, county `005`) is `50101`. We convert
NYC Planning codes to portal IDs directly, so the two sources are linked
by code, not by name.

``` r
county_fips = c(BX = "005", BK = "047", MN = "061", QN = "081", SI = "085")

nta_to_ehdp_id = function(nta_id) {
  str_c(county_fips[str_sub(nta_id, 1, 2)], str_sub(nta_id, 3, 6)) |>
    as.integer() |>
    as.character()
}

time_period_df = fromJSON("data/raw/ehdp_time_periods.json") |> as_tibble()

period_id = function(label) {
  id = time_period_df$TimePeriodID[time_period_df$TimePeriod == label]
  stopifnot(length(id) == 1)
  id
}

get_ehdp_measure = function(path, measure_id, period_label, value_name) {
  fromJSON(path) |>
    as_tibble() |>
    filter(
      GeoType == "NTA2020",
      MeasureID == measure_id,
      TimePeriodID == period_id(period_label)
    ) |>
    transmute(
      ehdp_geo_id = as.character(as.integer(GeoID)),
      !!value_name := Value
    )
}
```

``` r
park_df = get_ehdp_measure("data/raw/ehdp_park_access_2388.json", 1224, "2023", "park_access_pct")
poverty_df = get_ehdp_measure("data/raw/ehdp_poverty_103.json", 221, "2019-23", "poverty_pct")

residential_ehdp_id = nta_to_ehdp_id(residential_df$nta_id)

stopifnot(
  n_distinct(park_df$ehdp_geo_id) == nrow(park_df),
  n_distinct(poverty_df$ehdp_geo_id) == nrow(poverty_df),
  setequal(park_df$ehdp_geo_id, residential_ehdp_id),
  setequal(poverty_df$ehdp_geo_id, residential_ehdp_id),
  !anyNA(park_df$park_access_pct),
  !anyNA(poverty_df$poverty_pct)
)
```

The portal reports park access and poverty for exactly the 197 NTAs that
NYC Planning labels residential, with no missing values.

As a cross-check on the ID conversion, the portal’s neighborhood names
should agree with NYC Planning’s:

``` r
ehdp_name_df =
  read_csv("data/raw/ehdp_geo_lookup.csv", col_types = cols(.default = "c")) |>
  filter(GeoType == "NTA2020") |>
  select(ehdp_geo_id = GeoID, ehdp_name = Name, ehdp_borough = Borough)

name_check_df =
  residential_df |>
  mutate(ehdp_geo_id = nta_to_ehdp_id(nta_id)) |>
  left_join(ehdp_name_df, by = "ehdp_geo_id")

name_check_df |>
  summarize(
    n_nta = n(),
    n_name_mismatch = sum(nta_name != ehdp_name),
    n_borough_mismatch = sum(borough != ehdp_borough)
  ) |>
  knitr::kable()
```

| n_nta | n_name_mismatch | n_borough_mismatch |
|------:|----------------:|-------------------:|
|   197 |               0 |                  0 |

``` r
stopifnot(
  all(name_check_df$nta_name == name_check_df$ehdp_name),
  all(name_check_df$borough == name_check_df$ehdp_borough)
)
```

## CDC PLACES tract estimates

Tract GEOIDs are read as text so that leading digits are never lost.

``` r
crosswalk_df =
  read_csv("data/raw/dcp_tract_to_nta_2020.csv", col_types = cols(.default = "c")) |>
  rename_with(tolower) |>
  select(tract_geoid = geoid, nta_id = ntacode)

places_df =
  read_csv("data/raw/cdc_places_2025_nyc_tracts.csv", col_types = cols(.default = "c")) |>
  rename_with(tolower) |>
  transmute(
    tract_geoid = tractfips,
    county_fips = countyfips,
    adult_pop = as.numeric(totalpop18plus),
    depression_pct = as.numeric(depression_crudeprev),
    asthma_pct = as.numeric(casthma_crudeprev),
    hypertension_pct = as.numeric(bphigh_crudeprev)
  )

stopifnot(
  n_distinct(crosswalk_df$tract_geoid) == nrow(crosswalk_df),
  all(crosswalk_df$nta_id %in% nta_ref_df$nta_id),
  n_distinct(places_df$tract_geoid) == nrow(places_df),
  all(nchar(places_df$tract_geoid) == 11),
  all(places_df$tract_geoid %in% crosswalk_df$tract_geoid),
  !anyNA(places_df)
)

places_df |>
  group_by(county_fips) |>
  summarize(
    n_tracts = n(),
    min_adults = min(adult_pop)
  ) |>
  knitr::kable()
```

| county_fips | n_tracts | min_adults |
|:------------|---------:|-----------:|
| 36005       |      347 |         51 |
| 36047       |      776 |         74 |
| 36061       |      304 |         96 |
| 36081       |      684 |         69 |
| 36085       |      120 |         86 |

The crosswalk has 2327 tracts, each assigned to exactly one NTA. PLACES
reports 2231 of them, with no missing values; every PLACES tract appears
in the crosswalk. The smallest reported tract has 51 adults, consistent
with CDC not reporting tracts with fewer than 50 adults.

## From tracts to NTAs

Each NTA’s prevalence is the adult-population-weighted mean of its tract
prevalences:

$$\text{NTA prevalence} = \frac{\sum_{t} \text{prevalence}_t \times \text{adults}_t}{\sum_{t} \text{adults}_t}$$

This is the estimated share of all adults in the NTA with the condition.
We combine only the point estimates; tract confidence intervals cannot
simply be combined this way.

``` r
tract_audit_df =
  crosswalk_df |>
  mutate(in_places = tract_geoid %in% places_df$tract_geoid) |>
  left_join(nta_ref_df, by = "nta_id")

nta_health_df =
  crosswalk_df |>
  left_join(places_df, by = "tract_geoid") |>
  group_by(nta_id) |>
  summarize(
    across(
      c(depression_pct, asthma_pct, hypertension_pct),
      \(p) sum(p * adult_pop, na.rm = TRUE) / sum(adult_pop, na.rm = TRUE)
    ),
    adult_pop = sum(adult_pop, na.rm = TRUE),
    n_tracts_crosswalk = n(),
    n_tracts_places = sum(!is.na(county_fips))
  )
```

## Tracts missing from PLACES

``` r
tract_audit_df |>
  mutate(nta_group = if_else(nta_type == "0", "Residential NTA", "Special NTA (park, airport, cemetery, ...)")) |>
  group_by(nta_group) |>
  summarize(
    n_tracts = n(),
    n_not_in_places = sum(!in_places),
    n_nta_affected = n_distinct(nta_id[!in_places])
  ) |>
  knitr::kable()
```

| nta_group | n_tracts | n_not_in_places | n_nta_affected |
|:---|---:|---:|---:|
| Residential NTA | 2255 | 34 | 27 |
| Special NTA (park, airport, cemetery, …) | 72 | 62 | 55 |

``` r
missing_residential_df = filter(tract_audit_df, !in_places, nta_type == "0")
```

Within residential NTAs, 34 tracts in 27 NTAs are not in PLACES. Because
CDC does not report tracts with fewer than 50 adults, these are most
likely tracts made up mainly of parkland, industrial or institutional
land. Each NTA estimate is therefore based on the tracts where its
adults actually live. We still need to confirm the population of these
tracts with 2020 Census counts.

## Build the NTA analysis dataset

Poverty is grouped using NYC Health’s standard categories (low \< 10%,
medium 10–\<20%, high 20–\<30%, very high ≥ 30%). For exploratory
comparisons we also split park access into quartiles across NTAs. Rows
are sorted by NTA code before quartiles are computed, so NTAs with tied
values are assigned the same way every time.

``` r
nta_df =
  residential_df |>
  mutate(ehdp_geo_id = nta_to_ehdp_id(nta_id)) |>
  left_join(park_df, by = "ehdp_geo_id") |>
  left_join(poverty_df, by = "ehdp_geo_id") |>
  left_join(nta_health_df, by = "nta_id") |>
  arrange(nta_id) |>
  mutate(
    borough = factor(borough),
    poverty_group = cut(
      poverty_pct,
      breaks = c(-Inf, 10, 20, 30, Inf),
      right = FALSE,
      labels = c("Low (<10%)", "Medium (10-<20%)", "High (20-<30%)", "Very high (30%+)")
    ),
    park_quartile = factor(
      ntile(park_access_pct, 4),
      labels = c("Q1 (lowest)", "Q2", "Q3", "Q4 (highest)")
    )
  ) |>
  select(
    nta_id, nta_name, borough, ehdp_geo_id,
    park_access_pct, park_quartile, poverty_pct, poverty_group,
    depression_pct, asthma_pct, hypertension_pct,
    adult_pop, n_tracts_crosswalk, n_tracts_places
  )

stopifnot(
  nrow(nta_df) == nrow(residential_df),
  n_distinct(nta_df$nta_id) == nrow(nta_df),
  !anyNA(nta_df),
  all(nta_df$n_tracts_places > 0),
  all(between(nta_df$park_access_pct, 0, 100)),
  all(between(nta_df$poverty_pct, 0, 100))
)
```

The cleaned dataset has 197 rows (one per residential NTA) and 14
columns, with no missing values. The checks in this section stop the
document from knitting if any of these conditions fail.

## Export clean data

``` r
write_csv(nta_df, "data/clean/nta_analysis.csv")
write_rds(nta_df, "data/clean/nta_analysis.rds")
write_csv(tract_audit_df, "data/clean/tract_coverage_audit.csv")
write_csv(source_manifest_df, "data/clean/source_manifest.csv")
```

| File in `data/clean/` | Contents |
|:---|:---|
| `nta_analysis.csv` | One row per residential NTA: park access, poverty, three health outcomes, adult population, tract counts. All percentages are on a 0–100 scale. |
| `nta_analysis.rds` | The same table, with factor levels kept in order (for example, poverty groups from Low to Very high). **Use this file for analysis.** |
| `tract_coverage_audit.csv` | One row per crosswalk tract, with its NTA and whether it appears in PLACES. |
| `source_manifest.csv` | URL, file size and MD5 checksum for each raw file. |

Reading `nta_analysis.csv` back in turns the factors into text, and
`poverty_group` then sorts alphabetically. Other documents should read
`data/clean/nta_analysis.rds` with `read_rds()` instead.

# Exploratory analysis

## Descriptive summary

In these summaries each NTA counts equally (they are not weighted by
population).

``` r
nta_long_df =
  nta_df |>
  select(park_access_pct, poverty_pct, depression_pct,
         asthma_pct, hypertension_pct) |>
  pivot_longer(
    everything(),
    names_to = "variable",
    values_to = "value") |>
  mutate(variable = fct_recode(
    fct_inorder(variable),
    "Park access" = "park_access_pct",
    "Poverty" = "poverty_pct",
    "Depression" = "depression_pct",
    "Current asthma" = "asthma_pct",
    "High blood pressure" = "hypertension_pct"))

nta_long_df |>
  group_by(variable) |>
  summarize(
    n = n(),
    mean = mean(value),
    sd = sd(value),
    median = median(value),
    q1 = quantile(value, .25),
    q3 = quantile(value, .75),
    min = min(value),
    max = max(value)) |>
  rename(
    `Measure (%)` = variable,
    `Number of NTAs` = n,
    Mean = mean,
    SD = sd,
    Median = median,
    `25th percentile` = q1,
    `75th percentile` = q3,
    Minimum = min,
    Maximum = max) |>
  knitr::kable(digits = 1)
```

| Measure (%) | Number of NTAs | Mean | SD | Median | 25th percentile | 75th percentile | Minimum | Maximum |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| Park access | 197 | 84.2 | 16.7 | 89.6 | 74.5 | 98.9 | 24.6 | 100.0 |
| Poverty | 197 | 17.0 | 9.2 | 14.5 | 9.8 | 23.3 | 4.0 | 45.8 |
| Depression | 197 | 16.2 | 2.1 | 16.3 | 14.8 | 17.4 | 11.2 | 24.1 |
| Current asthma | 197 | 10.2 | 1.5 | 9.9 | 9.1 | 11.4 | 7.4 | 14.0 |
| High blood pressure | 197 | 30.6 | 5.6 | 31.0 | 27.8 | 34.4 | 16.0 | 42.7 |

``` r
nta_long_df |>
  ggplot(aes(x = value)) +
  geom_histogram(bins = 25, fill = "steelblue", color = "white") +
  facet_wrap(~ variable, scales = "free") +
  labs(
    title = "Distribution of NTA-level variables",
    x = "Percent",
    y = "Number of NTAs"
  ) +
  theme_bw()
```

<img src="Preliminary-Data-and-EDA_files/figure-gfm/distribution_plot-1.png" alt="" width="90%" />

Park access is left-skewed, with many NTAs near the upper limit of 100%.
In the median NTA, 89.6% of residents live within walking distance of a
park, and 29 NTAs round to 100%. Some NTAs have substantially lower
access (minimum 24.6%). Many neighborhoods have park accessibility close
to 100%, making it difficult to differentiate between neighborhoods with
high levels of access. Furthermore, the measure does not capture
differences in park quality, size, or facilities.

## Q1: Park access by borough and poverty

This section examines whether park accessibility differs across NYC
boroughs and neighborhood poverty levels. Each NTA is weighted equally
in the descriptive analysis.

### Park access by borough

``` r
borough_summary_df =
  nta_df |>
  group_by(borough) |>
  summarize(
    n_nta = n(),
    median_park = median(park_access_pct),
    iqr_park = IQR(park_access_pct),
    min_park = min(park_access_pct),
    median_poverty = median(poverty_pct)) |>
  arrange(desc(median_park))

borough_summary_df |>
  rename(
    Borough = borough,
    `Number of NTAs` = n_nta,
    `Median park access (%)` = median_park,
    `Park access IQR (pp)` = iqr_park,
    `Minimum park access (%)` = min_park,
    `Median poverty (%)` = median_poverty) |>
  knitr::kable(
    digits = 1,
    caption = "Park accessibility and poverty by borough."
  )
```

| Borough | Number of NTAs | Median park access (%) | Park access IQR (pp) | Minimum park access (%) | Median poverty (%) |
|:---|---:|---:|---:|---:|---:|
| Manhattan | 32 | 100.0 | 1.0 | 84.2 | 12.6 |
| Bronx | 37 | 97.8 | 10.6 | 58.3 | 27.8 |
| Brooklyn | 53 | 90.8 | 16.8 | 44.0 | 17.3 |
| Queens | 59 | 76.4 | 21.1 | 24.6 | 10.4 |
| Staten Island | 16 | 74.6 | 14.6 | 49.1 | 10.0 |

Park accessibility and poverty by borough.

Park accessibility varies considerably across NYC boroughs. Manhattan
has the highest median park accessibility (100.0%), followed by the
Bronx (97.8%) and Brooklyn (90.8%). Queens (76.4%) and Staten Island
(74.6%) have the lowest median accessibility. The difference between
Manhattan and Staten Island is approximately 25.4 percentage points,
indicating substantial geographic variation in park proximity.

### Park access by neighborhood poverty level

``` r
poverty_summary_df =
  nta_df |>
  group_by(poverty_group) |>
  summarize(
    n_nta = n(),
    median_park = median(park_access_pct),
    iqr_park = IQR(park_access_pct),
    min_park = min(park_access_pct))

poverty_summary_df |>
  rename(
    `Poverty group` = poverty_group,
    `Number of NTAs` = n_nta,
    `Median park access (%)` = median_park,
    `Park access IQR (pp)` = iqr_park,
    `Minimum park access (%)` = min_park) |>
  knitr::kable(
    digits = 1,
    caption = "Park accessibility by neighborhood poverty level."
  )
```

| Poverty group | Number of NTAs | Median park access (%) | Park access IQR (pp) | Minimum park access (%) |
|:---|---:|---:|---:|---:|
| Low (\<10%) | 52 | 82.6 | 28.1 | 24.6 |
| Medium (10-\<20%) | 83 | 80.3 | 26.1 | 34.7 |
| High (20-\<30%) | 40 | 96.2 | 11.8 | 59.8 |
| Very high (30%+) | 22 | 99.8 | 1.4 | 55.8 |

Park accessibility by neighborhood poverty level.

Contrary to our initial expectation, neighborhoods with higher poverty
levels generally have greater measured park accessibility. Among the 22
NTAs classified as very high poverty, 20 (90.9%) have park accessibility
of at least 95%. However, the small number of NTAs and limited variation
in accessibility within this group should be considered when
interpreting these findings.

### Distribution of park access across boroughs and poverty groups

``` r
set.seed(1)

borough_plot =
  nta_df |>
  mutate(borough = fct_reorder(borough, park_access_pct)) |>
  ggplot(aes(x = borough, y = park_access_pct)) +
  geom_boxplot(
    aes(fill = borough),
    alpha = .7,
    outlier.shape = NA) +
  geom_jitter(width = .15, height = 0, alpha = .4) +
  viridis::scale_fill_viridis(discrete = TRUE) +
  labs(
    x = "Borough",
    y = "Park access (%)",
    title = "Park access by borough") +
  theme_bw() +
  theme(
    axis.text.x = element_text(angle = 30, hjust = 1),
    legend.position = "none")

poverty_plot =
  nta_df |>
  ggplot(aes(x = poverty_group, y = park_access_pct)) +
  geom_boxplot(
    aes(fill = poverty_group),
    alpha = .7,
    outlier.shape = NA) +
  geom_jitter(width = .15, height = 0, alpha = .4) +
  viridis::scale_fill_viridis(discrete = TRUE) +
  labs(
    x = "Neighborhood poverty level",
    y = "Park access (%)",
    title = "Park access by poverty level") +
  theme_bw() +
  theme(
    axis.text.x = element_text(angle = 30, hjust = 1),
    legend.position = "none")

borough_plot + poverty_plot
```

<img src="Preliminary-Data-and-EDA_files/figure-gfm/park_by_group_plot-1.png" alt="" width="100%" />

The boxplots illustrate differences in both the level and distribution
of park accessibility. Manhattan’s accessibility values are concentrated
near 100%, whereas Queens and Staten Island exhibit lower accessibility
and greater variation across neighborhoods.

Park accessibility is also concentrated near 100% among
very-high-poverty neighborhoods. This makes it difficult to distinguish
between neighborhoods with high levels of accessibility. These
distributions highlight the importance of examining variation within
boroughs and poverty groups rather than relying solely on median values.

### Association between neighborhood poverty and park access

While the previous analysis compares categorical poverty groups, the
following analysis examines poverty as a continuous variable to assess
its relationship with park accessibility.

``` r
park_poverty_cor =
  nta_df |>
  summarize(
    pearson_r = cor(poverty_pct, park_access_pct))

park_poverty_cor |>
  rename(
    `Pearson correlation (r)` = pearson_r) |>
  knitr::kable(
    digits = 2,
    caption = "Correlation between neighborhood poverty and park accessibility."
  )
```

| Pearson correlation (r) |
|------------------------:|
|                    0.39 |

Correlation between neighborhood poverty and park accessibility.

``` r
nta_df |>
  ggplot(aes(x = poverty_pct, y = park_access_pct)) +
  geom_point(aes(color = borough), alpha = .6) +
  geom_smooth(method = "lm", se = TRUE, color = "black") +
  labs(
    title = "Neighborhood poverty and park accessibility",
    subtitle = "Each point represents one NYC neighborhood",
    x = "Residents below the federal poverty level (%)",
    y = "Park access (%)",
    color = "Borough",
    caption = "Sources: NYC EHDP, park access (2023) and poverty (2019–2023).") +
  viridis::scale_color_viridis(discrete = TRUE) +
  theme_bw() +
  theme(legend.position = "bottom")
```

<img src="Preliminary-Data-and-EDA_files/figure-gfm/park_poverty_scatter-1.png" alt="" width="90%" />

The scatterplot and Pearson correlation coefficient (r = 0.39) indicate
a moderate positive linear association between neighborhood poverty and
park accessibility. Contrary to our initial hypothesis, NTAs with higher
poverty rates tend to have greater measured park proximity.

Differences in population density and urban development may partly
explain this pattern, although these factors were not directly examined
in our analysis. Furthermore, greater proximity to parks does not
necessarily indicate equitable access to high-quality, safe, or usable
green spaces.

### Summary of findings

Overall, park accessibility is unevenly distributed across NYC
neighborhoods, with substantial differences across boroughs. However,
higher neighborhood poverty is not associated with lower measured park
accessibility. These findings suggest that geographic and socioeconomic
disparities in park proximity may follow different patterns. Park
proximity alone may therefore be insufficient to capture broader
inequalities in green space access.

## Q2: Park access and health outcomes

This section examines the unadjusted associations between park
accessibility and estimated adult prevalence of depression, current
asthma, and high blood pressure across NYC neighborhoods.

``` r
health_long_df =
  nta_df |>
  pivot_longer(
    c(depression_pct, asthma_pct, hypertension_pct),
    names_to = "outcome",
    values_to = "prevalence") |>
  mutate(outcome = fct_recode(
    fct_inorder(outcome),
    "Depression" = "depression_pct",
    "Current asthma" = "asthma_pct",
    "High blood pressure" = "hypertension_pct"))
```

### Association between park access and health outcomes

Each point represents one NTA, and the black line represents an
unadjusted linear fit across all boroughs. The outcome panels use
different vertical scales.

``` r
health_long_df |>
  ggplot(aes(x = park_access_pct, y = prevalence)) +
  geom_point(aes(color = borough), alpha = .5) +
  geom_smooth(method = "lm", se = TRUE, color = "black") +
  facet_wrap(~ outcome, scales = "free_y") +
  labs(
    title = "Park access and adult health outcomes",
    x = "Park access (%)",
    y = "Estimated adult prevalence (%)",
    color = "Borough",
    caption = "Sources: NYC EHDP and CDC PLACES 2025.") +
  viridis::scale_color_viridis(discrete = TRUE) +
  theme_bw() +
  theme(legend.position = "bottom")
```

<img src="Preliminary-Data-and-EDA_files/figure-gfm/park_health_scatter-1.png" alt="" width="100%" />

The scatterplots suggest that the relationship between park
accessibility and health differs by outcome. Depression shows a positive
association with park accessibility, high blood pressure shows a
negative association, and current asthma shows a relatively weak
relationship.

### Correlation analysis

Pearson correlation coefficients are calculated to summarize the
direction and strength of the linear relationships between park
accessibility, poverty, and each health outcome.

``` r
cor_df =
  health_long_df |>
  group_by(outcome) |>
  summarize(
    pearson_park = cor(park_access_pct, prevalence),
    pearson_poverty = cor(poverty_pct, prevalence))

cor_df |>
  rename(
    `Health outcome` = outcome,
    `Park access (r)` = pearson_park,
    `Poverty (r)` = pearson_poverty) |>
  knitr::kable(
    digits = 2,
    caption = "Pearson correlations between park accessibility, poverty, and health outcomes."
  )
```

| Health outcome      | Park access (r) | Poverty (r) |
|:--------------------|----------------:|------------:|
| Depression          |            0.51 |        0.26 |
| Current asthma      |            0.10 |        0.59 |
| High blood pressure |           -0.29 |        0.38 |

Pearson correlations between park accessibility, poverty, and health
outcomes.

Park accessibility is positively correlated with depression (r = 0.51)
and negatively correlated with high blood pressure (r = -0.29). Current
asthma is weakly correlated with park accessibility (r = 0.1) but has a
stronger positive correlation with poverty (r = 0.59). These findings
suggest that socioeconomic characteristics may contribute to the
observed health patterns.

### Exploratory linear regression

Simple linear regression models quantify the unadjusted associations
between park accessibility and each health outcome. Park accessibility
is divided by 10 so that coefficients represent differences in estimated
prevalence per 10-percentage-point increase in park accessibility.

``` r
health_models_df =
  health_long_df |>
  mutate(park_access_10 = park_access_pct / 10) |>
  nest(data = -outcome) |>
  mutate(
    fit = map(data, \(df) lm(prevalence ~ park_access_10, data = df)),
    results = map(fit, broom::tidy)) |>
  select(outcome, results) |>
  unnest(results) |>
  filter(term == "park_access_10")

health_models_df |>
  select(outcome, estimate, std.error) |>
  rename(
    `Health outcome` = outcome,
    `Difference in prevalence (pp)` = estimate,
    `Standard error (pp)` = std.error) |>
  knitr::kable(
    digits = 2,
    caption = "Unadjusted differences in health outcome prevalence per 10-percentage-point higher park accessibility."
  )
```

| Health outcome      | Difference in prevalence (pp) | Standard error (pp) |
|:--------------------|------------------------------:|--------------------:|
| Depression          |                          0.65 |                0.08 |
| Current asthma      |                          0.09 |                0.06 |
| High blood pressure |                         -0.96 |                0.23 |

Unadjusted differences in health outcome prevalence per
10-percentage-point higher park accessibility.

For every 10-percentage-point increase in park accessibility, estimated
depression prevalence differs by 0.65 percentage points, current asthma
prevalence by 0.09 percentage points, and high blood pressure prevalence
by -0.96 percentage points. These estimates are unadjusted and should
not be interpreted causally.

### Health outcomes by park access quartile

The following table presents mean NTA-level prevalence across park
accessibility quartiles. Each NTA contributes equally, regardless of
population size.

``` r
health_long_df |>
  group_by(park_quartile, outcome) |>
  summarize(
    mean_prevalence = mean(prevalence),
    .groups = "drop") |>
  pivot_wider(
    names_from = outcome,
    values_from = mean_prevalence) |>
  rename(
    `Park access quartile` = park_quartile,
    `Depression (%)` = Depression,
    `Current asthma (%)` = `Current asthma`,
    `High blood pressure (%)` = `High blood pressure`) |>
  knitr::kable(
    digits = 1,
    caption = "Mean neighborhood health outcome prevalence by park accessibility quartile."
  )
```

| Park access quartile | Depression (%) | Current asthma (%) | High blood pressure (%) |
|:---|---:|---:|---:|
| Q1 (lowest) | 14.9 | 10.1 | 32.7 |
| Q2 | 15.2 | 9.8 | 30.9 |
| Q3 | 16.6 | 10.4 | 29.5 |
| Q4 (highest) | 18.1 | 10.7 | 29.1 |

Mean neighborhood health outcome prevalence by park accessibility
quartile.

Comparing prevalence across park accessibility quartiles provides a
complementary descriptive assessment of the continuous associations.
However, because many NTAs have accessibility close to 100%,
neighborhoods in the upper quartiles may have similar levels of access.

### Health outcomes by poverty level

``` r
health_long_df |>
  group_by(poverty_group, outcome) |>
  summarize(
    mean_prevalence = mean(prevalence),
    .groups = "drop") |>
  pivot_wider(
    names_from = outcome,
    values_from = mean_prevalence) |>
  rename(
    `Poverty group` = poverty_group,
    `Depression (%)` = Depression,
    `Current asthma (%)` = `Current asthma`,
    `High blood pressure (%)` = `High blood pressure`) |>
  knitr::kable(
    digits = 1,
    caption = "Mean neighborhood health outcome prevalence by poverty level."
  )
```

| Poverty group     | Depression (%) | Current asthma (%) | High blood pressure (%) |
|:------------------|---------------:|-------------------:|------------------------:|
| Low (\<10%)       |           16.2 |                9.4 |                    28.5 |
| Medium (10-\<20%) |           15.7 |                9.9 |                    29.8 |
| High (20-\<30%)   |           16.5 |               10.9 |                    32.4 |
| Very high (30%+)  |           17.8 |               12.1 |                    35.1 |

Mean neighborhood health outcome prevalence by poverty level.

Neighborhood poverty shows a positive overall association with all three
health outcomes, particularly current asthma. This highlights the
importance of considering poverty when examining the relationship
between park accessibility and health.

### Summary of findings

The unadjusted associations between park accessibility and health
outcomes are not consistent across outcomes. Neighborhood socioeconomic
and demographic differences may contribute to these patterns, motivating
further analysis adjusting for poverty.

## Q3: A first look at the role of poverty

To explore the potential role of poverty, we examine the relationship
between park accessibility and health outcomes within poverty groups
before fitting adjusted regression models.

### Association between park access and health by poverty level

``` r
health_long_df |>
  ggplot(aes(
    x = park_access_pct,
    y = prevalence,
    color = poverty_group)) +
  geom_point(alpha = .4) +
  geom_smooth(method = "lm", se = FALSE) +
  facet_wrap(~ outcome, scales = "free_y") +
  labs(
    title = "Park access and health by neighborhood poverty level",
    x = "Park access (%)",
    y = "Estimated adult prevalence (%)",
    color = "Poverty group",
    caption = "Sources: NYC EHDP and CDC PLACES 2025.") +
  viridis::scale_color_viridis(discrete = TRUE) +
  theme_bw() +
  theme(legend.position = "bottom")
```

<img src="Preliminary-Data-and-EDA_files/figure-gfm/stratified_scatter-1.png" alt="" width="100%" />

The fitted relationships vary across poverty groups. These differences
may reflect confounding, effect modification, or differences in the
distribution of park accessibility. Stratified plots alone cannot
distinguish between these explanations.

### Variation in park accessibility within poverty groups

``` r
nta_df |>
  group_by(poverty_group) |>
  summarize(
    n_nta = n(),
    median_park = median(park_access_pct),
    sd_park = sd(park_access_pct),
    min_park = min(park_access_pct),
    max_park = max(park_access_pct)) |>
  rename(
    `Poverty group` = poverty_group,
    `Number of NTAs` = n_nta,
    `Median access (%)` = median_park,
    `SD (pp)` = sd_park,
    `Minimum access (%)` = min_park,
    `Maximum access (%)` = max_park) |>
  knitr::kable(
    digits = 1,
    caption = "Variation in park accessibility within neighborhood poverty groups."
  )
```

| Poverty group | Number of NTAs | Median access (%) | SD (pp) | Minimum access (%) | Maximum access (%) |
|:---|---:|---:|---:|---:|---:|
| Low (\<10%) | 52 | 82.6 | 18.9 | 24.6 | 100 |
| Medium (10-\<20%) | 83 | 80.3 | 16.3 | 34.7 | 100 |
| High (20-\<30%) | 40 | 96.2 | 10.7 | 59.8 | 100 |
| Very high (30%+) | 22 | 99.8 | 9.4 | 55.8 | 100 |

Variation in park accessibility within neighborhood poverty groups.

Among the 22 very-high-poverty NTAs, 20 (90.9%) have park accessibility
of at least 95%. This limited variation makes the fitted slopes
sensitive to a small number of lower-access neighborhoods.

### Summary of findings

Poverty may contribute to the observed associations between park
accessibility and health outcomes. However, adjusted regression models
are needed to assess whether the associations persist after accounting
for neighborhood poverty.

# Data limitations and open questions

- **Ecological and cross-sectional design.** All results describe
  neighborhoods rather than individuals. Individual-level associations
  and causal relationships cannot be established.

- **Modeled health estimates.** NTA-level health estimates are
  aggregated from CDC PLACES modeled census tract estimates rather than
  direct measurements. Differences may partly reflect population
  composition and variables included in the underlying estimation
  models.

- **Crude prevalence.** Health estimates are not age-adjusted.
  Differences in neighborhood age distributions may contribute to
  observed associations, particularly for high blood pressure.

- **Park accessibility measurement.** The indicator measures proximity
  to parks rather than park quality, safety, facilities, or actual use.
  Many NTAs also have accessibility near 100%, limiting variation among
  neighborhoods with high access.

- **Temporal differences.** Park accessibility is reported for 2023,
  although EHDP metadata references 2017 population estimates. Poverty
  estimates are based on the 2019–2023 ACS, while the three health
  outcomes are based on 2023 BRFSS data from the 2025 PLACES release.

- **Missing census tracts.** 34 tracts in residential NTAs are not
  represented in PLACES. Their exclusion may affect the
  representativeness of aggregated neighborhood health estimates.

- **Residual confounding.** Other potentially important factors, such as
  age distribution, population density, air pollution, and healthcare
  access, are not accounted for in the current analysis.

- **Spatial autocorrelation.** Geographically neighboring NTAs may share
  similar environmental and socioeconomic characteristics. This may
  violate the independence assumption of standard linear regression
  models.

- **Uncertainty in health estimates.** The analysis uses PLACES point
  estimates without incorporating their underlying estimation
  uncertainty.

# Next steps

- Confirm the population of census tracts missing from PLACES using 2020
  Census population counts and assess the proportion of the population
  excluded.

- Fit linear regression models for each health outcome: an unadjusted
  model, a poverty-adjusted model, and a model adjusted for poverty and
  borough.

- Compare park accessibility coefficients across models to examine how
  adjustment for poverty and borough changes the observed associations.

- Assess linear regression assumptions through residual diagnostics.

- Refine figures and tables for the project website.

- Conduct a final reproducibility check by cloning the GitHub repository
  into a new directory and knitting all R Markdown files.
