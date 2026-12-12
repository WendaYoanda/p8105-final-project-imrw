Park Access and Health Across NYC Neighborhoods
================
By Irene Wen, Maxwell J Dooley, Ryan Kao, and Wenda Yoanda

# Motivation

Urban environments play an important role in shaping population health.
Public parks provide opportunities for physical activity, social
interaction, relaxation, and exposure to natural environments, all of
which may contribute to physical and mental well-being. However, access
to these resources may vary across neighborhoods with different
socioeconomic and demographic characteristics.

New York City provides an interesting setting for examining these
relationships because of its diverse population, variation in
neighborhood socioeconomic conditions, and differences in urban
development across its five boroughs. Although parks are widely
distributed throughout the city, proximity to parks may not necessarily
translate into equitable access to health-promoting resources or better
health outcomes.

Our project investigates the distribution of park accessibility across
NYC neighborhoods and its associations with three selected health
outcomes: depression, current asthma, and high blood pressure. We also
examine whether neighborhood poverty, age composition, and population
density help explain these relationships.

Through this project, we aim to better understand how the built
environment and neighborhood characteristics are associated with
population health and explore the implications of park accessibility for
urban health equity.

# Related Work

Previous research has identified urban green spaces as potentially
important determinants of population health. The [World Health
Organization
(2016)](https://www.who.int/europe/publications/i/item/WHO-EURO-2016-3352-43111-60341)
describes several pathways through which green spaces may promote
health, including opportunities for physical activity, psychological
restoration, social interaction, and reduced exposure to environmental
stressors.

A systematic review and meta-analysis by [Twohig-Bennett and Jones
(2018)](https://pubmed.ncbi.nlm.nih.gov/29982151/) reported associations
between green space exposure and several favorable health outcomes,
including cardiovascular and metabolic health indicators. These findings
motivated our examination of park accessibility in relation to
neighborhood health outcomes.

However, access to green space is a multidimensional concept. [Rigolon
(2016)](https://doi.org/10.1016/j.landurbplan.2016.05.017) distinguished
between park proximity, acreage, and quality, finding that socioeconomic
disparities were more consistent for park acreage and quality than for
proximity alone.

Building on this literature, our project examines whether proximity to
parks is associated with selected mental and physical health outcomes
across NYC neighborhoods. We also investigate whether these associations
differ after accounting for socioeconomic and demographic
characteristics, recognizing that geographic proximity represents only
one dimension of park accessibility.

# Initial Questions

## Initial Research Questions

Our project was initially guided by three research questions:

1.  **Equity in park access:** Is park accessibility equitably
    distributed across NYC neighborhoods? How does park accessibility
    differ by borough and neighborhood poverty level?

2.  **Park accessibility and health:** Is lower park accessibility
    associated with higher estimated prevalence of depression, current
    asthma, and high blood pressure?

3.  **Role of socioeconomic conditions:** Do the observed associations
    between park accessibility and health outcomes persist after
    accounting for neighborhood poverty?

Based on previous literature, we initially expected greater park
accessibility to be associated with lower prevalence of adverse health
outcomes. We also anticipated that neighborhoods with higher poverty
levels might experience lower park accessibility.

## Evolution of Research Questions

During our exploratory analysis, we identified several relationships
that differed from our initial expectations. Higher-poverty
neighborhoods tended to have greater park accessibility, and greater
park accessibility was positively correlated with depression prevalence.
Meanwhile, park accessibility had a weak correlation with asthma and a
negative correlation with high blood pressure.

These findings led us to reconsider whether park proximity alone
adequately captures the relationship between urban green spaces and
health. We also considered whether differences in neighborhood
demographic composition and urban density could partially account for
the observed associations.

Since our analysis uses crude rather than age-adjusted CDC PLACES health
estimates, differences in neighborhood age composition may contribute to
variation in health prevalence, particularly for high blood pressure.
Population density may also be associated with both park proximity and
other urban environmental characteristics.

Therefore, we developed two additional research questions:

4.  How are neighborhood age composition and population density
    associated with park accessibility and the selected health outcomes?

5.  Do the associations between park accessibility and health outcomes
    persist after accounting for neighborhood poverty, age composition,
    and population density?

These additional questions informed our collection of two new datasets
and the development of sequential multivariable regression models.

# Data

## Study Design and Unit of Analysis

We conducted a cross-sectional ecological analysis of residential
neighborhoods across the five boroughs of New York City. The unit of
analysis was the 2020 Neighborhood Tabulation Area (NTA), a geographic
unit developed by the NYC Department of City Planning.

We restricted our analysis to 197 residential NTAs, excluding
special-purpose NTAs such as parks, airports, cemeteries, and other
areas with few or no permanent residents.

## Original data sources

**Table 1. Original data sources and reference periods.**

| Dataset | Source | Period | Geography | What we use |
|:---|:---|:---|:---|:---|
| Walking distance to a park (indicator 2388, measure 1224) | [NYC Environment & Health Data Portal](https://a816-dohbesp.nyc.gov/IndicatorPublic/data-explorer/active-design/?id=2388) | 2023 (metadata references 2017 population estimates) | NTA 2020 | % of residents within walking distance of a park |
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
  access”, not “green space”. The portal lists it as 2023, and its
  metadata describes a calculation using **2017** tract population
  estimates; whether these were updated for the 2023 indicator is
  unclear.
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
  time. The park access metadata references older population data
  (2017), which we note as a limitation.

## Variable Definitions

**Table 2. Analytical variable definitions.**

| Variable | Role | Definition |
|:---|:---|:---|
| Park accessibility | Primary exposure | Percentage of residents living within walking distance of a park |
| Depression prevalence | Outcome | Estimated percentage of adults with depression |
| Current asthma prevalence | Outcome | Estimated percentage of adults with current asthma |
| High blood pressure prevalence | Outcome | Estimated percentage of adults with high blood pressure |
| Poverty | Covariate | Percentage of residents living below the federal poverty level |
| Age composition | Covariate | Percentage of adults aged 65 years and older among adults aged 18 years and older |
| Population density | Covariate | Total population divided by land area in square kilometers |
| Borough | Geographic characteristic | One of the five NYC boroughs |

## Collect data

Raw files live in `data/raw/` and are **never modified** by this
document. They were downloaded on November 30, 2026 from each provider’s
public API or GitHub repository. The download code is set to eval =
FALSE, so knitting never re-downloads or changes data/raw/.

The Health Data Portal files are pinned to a fixed commit of its GitHub
repository. We automated data collection to improve reproducibility,
preserve raw data, and ensure consistent data versions. AI assistance is
documented at the end of this report.

**Table 3. Original data files and sources**

``` r
ehdp_url = "https://raw.githubusercontent.com/nychealth/EHDP-data/b14bdcf5f09f8f1d8cdd1b533fa4e18e9ee66534/"

source_df =
  tibble(
    file = c(
      "ehdp_park_access_2388.json",
      "ehdp_poverty_103.json",
      "ehdp_metadata.json",
      "ehdp_time_periods.json",
      "ehdp_geo_lookup.csv",
      "cdc_places_2025_nyc_tracts.csv",
      "dcp_tract_to_nta_2020.csv",
      "dcp_nta_2020.geojson"
    ),
    url = c(
      str_c(ehdp_url, "indicators/data/2388.json"),
      str_c(ehdp_url, "indicators/data/103.json"),
      str_c(ehdp_url, "indicators/metadata/metadata.json"),
      str_c(ehdp_url, "indicators/metadata/TimePeriods.json"),
      str_c(ehdp_url, "geography/GeoLookup.csv"),
      "https://data.cdc.gov/resource/yjkw-uj5s.csv?$where=countyfips%20in%20%28%2736005%27%2C%2736047%27%2C%2736061%27%2C%2736081%27%2C%2736085%27%29&$order=tractfips&$limit=5000",
      "https://data.cityofnewyork.us/resource/hm78-6dwm.csv?$limit=5000&$order=geoid",
      "https://data.cityofnewyork.us/resource/9nt8-h7nd.geojson?$limit=1000&$order=nta2020"
    )
  ) |>
  mutate(path = str_c("data/raw/", file))

source_df |>
  select(file, url) |>
  knitr::kable()
```

| file | url |
|:---|:---|
| ehdp_park_access_2388.json | <https://raw.githubusercontent.com/nychealth/EHDP-data/b14bdcf5f09f8f1d8cdd1b533fa4e18e9ee66534/indicators/data/2388.json> |
| ehdp_poverty_103.json | <https://raw.githubusercontent.com/nychealth/EHDP-data/b14bdcf5f09f8f1d8cdd1b533fa4e18e9ee66534/indicators/data/103.json> |
| ehdp_metadata.json | <https://raw.githubusercontent.com/nychealth/EHDP-data/b14bdcf5f09f8f1d8cdd1b533fa4e18e9ee66534/indicators/metadata/metadata.json> |
| ehdp_time_periods.json | <https://raw.githubusercontent.com/nychealth/EHDP-data/b14bdcf5f09f8f1d8cdd1b533fa4e18e9ee66534/indicators/metadata/TimePeriods.json> |
| ehdp_geo_lookup.csv | <https://raw.githubusercontent.com/nychealth/EHDP-data/b14bdcf5f09f8f1d8cdd1b533fa4e18e9ee66534/geography/GeoLookup.csv> |
| cdc_places_2025_nyc_tracts.csv | <https://data.cdc.gov/resource/yjkw-uj5s.csv?$where=countyfips%20in%20%28%2736005%27%2C%2736047%27%2C%2736061%27%2C%2736081%27%2C%2736085%27%29&$order=tractfips&$limit=5000> \| \|dcp_tract_to_nta_2020.csv \|<https://data.cityofnewyork.us/resource/hm78-6dwm.csv?$limit=5000&$order=geoid> \| \|dcp_nta_2020.geojson \|<https://data.cityofnewyork.us/resource/9nt8-h7nd.geojson?$limit=1000&$order=nta2020> |

The CDC request keeps only the five NYC counties: Bronx (36005), Kings
(36047), New York (36061), Queens (36081) and Richmond (36085).

``` r
download_raw = function(url, path) {
  GET(url) |>
    content("text") |>
    write_file(path)
}

map2(source_df$url, source_df$path, download_raw)
```

### Measure definitions

These definitions are read directly from the portal’s metadata file.

**Table 4. EHDP measure definitions.**

``` r
jsonlite::fromJSON("data/raw/ehdp_metadata.json") |>
  as_tibble() |>
  janitor::clean_names() |>
  filter(indicator_id %in% c(2388, 103)) |>
  select(indicator_name, measures) |>
  unnest(measures) |>
  janitor::clean_names() |>
  filter(measure_id %in% c(1224, 221)) |>
  select(indicator_name, measure_id, how_calculated) |>
  knitr::kable()
```

| indicator_name | measure_id | how_calculated |
|:---|---:|:---|
| Neighborhood poverty | 221 | Estimated number of people for whom poverty status is determined, whose annual income falls below 100% of the federal poverty level, divided by the number of people for whom poverty status is determined; expressed as percent. |
| Walking distance to a park | 1224 | A map of “walk-to-a-park service areas” from the NYC Parks Department was overlayed onto a map of 2017 population estimates by census tract to calculate the percentage of the population that potentially live within the service area. These percentages were aggregated up to a neighborhood level. |

## Clean and integrate original data

``` r
check = function(condition, message) {
  if (!condition) {
    stop(message)
  }
}
```

### Residential NTAs

**Table 5. NTAs by geographic type.**

``` r
nta_geojson = jsonlite::fromJSON("data/raw/dcp_nta_2020.geojson")

nta_ref_df =
  nta_geojson[["features"]][["properties"]] |>
  as_tibble() |>
  janitor::clean_names() |>
  select(nta_id = nta2020, nta_name = ntaname, borough = boroname, nta_type = ntatype) |>
  mutate(nta_type = as.character(nta_type))

residential_df = filter(nta_ref_df, nta_type == "0")

check(n_distinct(nta_ref_df$nta_id) == nrow(nta_ref_df), "NTA codes are not unique")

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

### Park access and poverty

The portal identifies each NTA with a numeric `GeoID` made of the county
FIPS code followed by the last four characters of the NYC Planning NTA
code. For example, `BX0101` (Bronx, county `005`) is `50101`. We convert
NYC Planning codes to portal IDs directly, so the two sources are linked
by code, not by name.

``` r
nta_to_ehdp_id = function(nta_id) {
  county = case_when(
    str_sub(nta_id, 1, 2) == "BX" ~ "5",
    str_sub(nta_id, 1, 2) == "BK" ~ "47",
    str_sub(nta_id, 1, 2) == "MN" ~ "61",
    str_sub(nta_id, 1, 2) == "QN" ~ "81",
    str_sub(nta_id, 1, 2) == "SI" ~ "85"
  )

  str_c(county, str_sub(nta_id, 3, 6))
}

time_period_df =
  jsonlite::fromJSON("data/raw/ehdp_time_periods.json") |>
  as_tibble() |>
  janitor::clean_names() |>
  select(time_period_id, time_period)

get_ehdp_measure = function(path, measure, period) {
  if (sum(time_period_df$time_period == period) != 1) {
    stop("Time period label should match exactly one portal time period")
  }

  jsonlite::fromJSON(path) |>
    as_tibble() |>
    janitor::clean_names() |>
    left_join(time_period_df, by = "time_period_id") |>
    filter(
      geo_type == "NTA2020",
      measure_id == measure,
      time_period == period
    ) |>
    mutate(ehdp_geo_id = as.character(geo_id)) |>
    select(ehdp_geo_id, value)
}
```

``` r
park_df =
  get_ehdp_measure("data/raw/ehdp_park_access_2388.json", measure = 1224, period = "2023") |>
  rename(park_access_pct = value)

poverty_df =
  get_ehdp_measure("data/raw/ehdp_poverty_103.json", measure = 221, period = "2019-23") |>
  rename(poverty_pct = value)

residential_ehdp_id = nta_to_ehdp_id(residential_df$nta_id)

check_ehdp = function(df) {
  check(n_distinct(df$ehdp_geo_id) == nrow(df), "Portal IDs are not unique")
  check(all(df$ehdp_geo_id %in% residential_ehdp_id), "Portal has NTAs that are not residential")
  check(all(residential_ehdp_id %in% df$ehdp_geo_id), "Residential NTAs are missing from the portal")
  check(nrow(drop_na(df)) == nrow(df), "Portal values are missing")
}

check_ehdp(park_df)
check_ehdp(poverty_df)
```

The portal reports park access and poverty for exactly the 197 NTAs that
NYC Planning labels residential, with no missing values.

As a cross-check on the ID conversion, the portal’s neighborhood names
should agree with NYC Planning’s:

**Table 6. Neighborhood identifier and name validation.**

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

### CDC PLACES tract estimates

Tract GEOIDs are read as text so that leading digits are never lost.

**Table 7. PLACES census tract coverage by county.**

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

### From tracts to NTAs

Each NTA’s prevalence is the adult-population-weighted mean of its tract
prevalences:

$$\text{NTA prevalence} = \frac{\sum_{t} \text{prevalence}_t \times \text{adults}_t}{\sum_{t} \text{adults}_t}$$

This estimates prevalence among adults in tracts represented in PLACES
within each NTA. We combine only the point estimates; tract confidence
intervals cannot simply be combined this way.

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

### Tracts missing from PLACES

**Table 8. PLACES coverage by NTA type.**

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

Within residential NTAs, 34 tracts in 27 NTAs are not in PLACES. Small
adult populations may explain some omissions, but the reason and
population coverage have not been confirmed. The aggregated prevalence
therefore represents only tracts available in PLACES. We still need to
verify the excluded populations using 2020 Census counts.

### Build the NTA analysis dataset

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

### Export clean data

``` r
write_csv(nta_df, "data/clean/nta_analysis.csv")
write_rds(nta_df, "data/clean/nta_analysis.rds")
write_csv(tract_audit_df, "data/clean/tract_coverage_audit.csv")
write_csv(source_df, "data/clean/source_manifest.csv")
```

**Table 9. Exported original analytical files.**

| File in `data/clean/` | Contents |
|:---|:---|
| `nta_analysis.csv` | One row per residential NTA: park access, poverty, three health outcomes, adult population, tract counts. All percentages are on a 0–100 scale. |
| `nta_analysis.rds` | The same table, with factor levels kept in order (for example, poverty groups from Low to Very high). **Use this file for analysis.** |
| `tract_coverage_audit.csv` | One row per crosswalk tract, with its NTA and whether it appears in PLACES. |
| `source_manifest.csv` | File name, URL and local path for each original raw file. |

Reading `nta_analysis.csv` back in turns the factors into text, and
`poverty_group` then sorts alphabetically. The RDS file preserves these
factor levels. This integrated report continues using the in-memory
dataset.

# Exploratory Analysis

## Descriptive summary

In these summaries each NTA counts equally (they are not weighted by
population).

**Table 10. Descriptive statistics of neighborhood characteristics.**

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

<img src="Final-Report_files/figure-gfm/distribution_plot-1.png" alt="" width="90%" />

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

**Table 11. Park accessibility and poverty by borough.**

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
    `Park access IQR (percentage points)` = iqr_park,
    `Minimum park access (%)` = min_park,
    `Median poverty (%)` = median_poverty) |>
  knitr::kable(
    digits = 1
  )
```

| Borough | Number of NTAs | Median park access (%) | Park access IQR (percentage points) | Minimum park access (%) | Median poverty (%) |
|:---|---:|---:|---:|---:|---:|
| Manhattan | 32 | 100.0 | 1.0 | 84.2 | 12.6 |
| Bronx | 37 | 97.8 | 10.6 | 58.3 | 27.8 |
| Brooklyn | 53 | 90.8 | 16.8 | 44.0 | 17.3 |
| Queens | 59 | 76.4 | 21.1 | 24.6 | 10.4 |
| Staten Island | 16 | 74.6 | 14.6 | 49.1 | 10.0 |

Park accessibility varies considerably across NYC boroughs. Manhattan
has the highest median park accessibility (100.0%), followed by the
Bronx (97.8%) and Brooklyn (90.8%). Queens (76.4%) and Staten Island
(74.6%) have the lowest median accessibility. The difference between
Manhattan and Staten Island is approximately 25.4 percentage points,
indicating substantial geographic variation in park proximity.

### Park access by neighborhood poverty level

**Table 12. Park accessibility by neighborhood poverty level.**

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
    `Park access IQR (percentage points)` = iqr_park,
    `Minimum park access (%)` = min_park) |>
  knitr::kable(
    digits = 1
  )
```

| Poverty group | Number of NTAs | Median park access (%) | Park access IQR (percentage points) | Minimum park access (%) |
|:---|---:|---:|---:|---:|
| Low (\<10%) | 52 | 82.6 | 28.1 | 24.6 |
| Medium (10-\<20%) | 83 | 80.3 | 26.1 | 34.7 |
| High (20-\<30%) | 40 | 96.2 | 11.8 | 59.8 |
| Very high (30%+) | 22 | 99.8 | 1.4 | 55.8 |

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

<img src="Final-Report_files/figure-gfm/park_by_group_plot-1.png" alt="" width="100%" />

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

**Table 13. Correlation between neighborhood poverty and park
accessibility.**

``` r
park_poverty_cor =
  nta_df |>
  summarize(
    pearson_r = cor(poverty_pct, park_access_pct))

park_poverty_cor |>
  rename(
    `Pearson correlation (r)` = pearson_r) |>
  knitr::kable(
    digits = 2
  )
```

| Pearson correlation (r) |
|------------------------:|
|                    0.39 |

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

<img src="Final-Report_files/figure-gfm/park_poverty_scatter-1.png" alt="" width="90%" />

The scatterplot and Pearson correlation coefficient (r = 0.39) indicate
a moderate positive linear association between neighborhood poverty and
park accessibility. Contrary to our initial hypothesis, NTAs with higher
poverty rates tend to have greater measured park proximity.

Differences in population density and urban development may partly
explain this pattern. This possibility motivated the additional analysis
below. Furthermore, greater proximity to parks does not necessarily
indicate equitable access to high-quality, safe, or usable green spaces.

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

<img src="Final-Report_files/figure-gfm/park_health_scatter-1.png" alt="" width="100%" />

The scatterplots suggest that the relationship between park
accessibility and health differs by outcome. Depression shows a positive
association with park accessibility, high blood pressure shows a
negative association, and current asthma shows a relatively weak
relationship.

### Correlation analysis

Pearson correlation coefficients are calculated to summarize the
direction and strength of the linear relationships between park
accessibility, poverty, and each health outcome.

**Table 14. Pearson correlations between park accessibility, poverty,
and health outcomes.**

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
    digits = 2
  )
```

| Health outcome      | Park access (r) | Poverty (r) |
|:--------------------|----------------:|------------:|
| Depression          |            0.51 |        0.26 |
| Current asthma      |            0.10 |        0.59 |
| High blood pressure |           -0.29 |        0.38 |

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

**Table 15. Unadjusted differences in health outcome prevalence per
10-percentage-point higher park accessibility.**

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
    `Difference in prevalence (percentage points)` = estimate,
    `Standard error (percentage points)` = std.error) |>
  knitr::kable(
    digits = 2
  )
```

| Health outcome | Difference in prevalence (percentage points) | Standard error (percentage points) |
|:---|---:|---:|
| Depression | 0.65 | 0.08 |
| Current asthma | 0.09 | 0.06 |
| High blood pressure | -0.96 | 0.23 |

For each 10-percentage-point higher park accessibility, estimated
depression prevalence differs by 0.65 percentage points, current asthma
prevalence by 0.09 percentage points, and high blood pressure prevalence
by -0.96 percentage points. These estimates are unadjusted and should
not be interpreted causally.

### Health outcomes by park access quartile

The following table presents mean NTA-level prevalence across park
accessibility quartiles. Each NTA contributes equally, regardless of
population size.

**Table 16. Mean neighborhood health outcome prevalence by park
accessibility quartile.**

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
    digits = 1
  )
```

| Park access quartile | Depression (%) | Current asthma (%) | High blood pressure (%) |
|:---|---:|---:|---:|
| Q1 (lowest) | 14.9 | 10.1 | 32.7 |
| Q2 | 15.2 | 9.8 | 30.9 |
| Q3 | 16.6 | 10.4 | 29.5 |
| Q4 (highest) | 18.1 | 10.7 | 29.1 |

Comparing prevalence across park accessibility quartiles provides a
complementary descriptive assessment of the continuous associations.
However, because many NTAs have accessibility close to 100%,
neighborhoods in the upper quartiles may have similar levels of access.

### Health outcomes by poverty level

**Table 17. Mean neighborhood health outcome prevalence by poverty
level.**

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
    digits = 1
  )
```

| Poverty group     | Depression (%) | Current asthma (%) | High blood pressure (%) |
|:------------------|---------------:|-------------------:|------------------------:|
| Low (\<10%)       |           16.2 |                9.4 |                    28.5 |
| Medium (10-\<20%) |           15.7 |                9.9 |                    29.8 |
| High (20-\<30%)   |           16.5 |               10.9 |                    32.4 |
| Very high (30%+)  |           17.8 |               12.1 |                    35.1 |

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

<img src="Final-Report_files/figure-gfm/stratified_scatter-1.png" alt="" width="100%" />

The fitted relationships vary across poverty groups. These differences
may reflect confounding, effect modification, or differences in the
distribution of park accessibility. Stratified plots alone cannot
distinguish between these explanations.

### Variation in park accessibility within poverty groups

**Table 18. Variation in park accessibility within neighborhood poverty
groups.**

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
    `SD (percentage points)` = sd_park,
    `Minimum access (%)` = min_park,
    `Maximum access (%)` = max_park) |>
  knitr::kable(
    digits = 1
  )
```

| Poverty group | Number of NTAs | Median access (%) | SD (percentage points) | Minimum access (%) | Maximum access (%) |
|:---|---:|---:|---:|---:|---:|
| Low (\<10%) | 52 | 82.6 | 18.9 | 24.6 | 100 |
| Medium (10-\<20%) | 83 | 80.3 | 16.3 | 34.7 | 100 |
| High (20-\<30%) | 40 | 96.2 | 10.7 | 59.8 | 100 |
| Very high (30%+) | 22 | 99.8 | 9.4 | 55.8 | 100 |

Among the 22 very-high-poverty NTAs, 20 (90.9%) have park accessibility
of at least 95%. This limited variation makes the fitted slopes
sensitive to a small number of lower-access neighborhoods.

### Summary of findings

Poverty may contribute to the observed associations between park
accessibility and health outcomes. However, adjusted regression models
are needed to assess whether the associations persist after accounting
for neighborhood poverty.

# Additional Analysis

## Rationale for Additional Analysis

Following our preliminary exploratory analysis, we observed several
associations that were inconsistent with our initial hypotheses. In
particular, greater park accessibility was positively correlated with
depression prevalence, while its association with current asthma was
relatively weak.

These findings prompted us to investigate additional neighborhood-level
characteristics that may contribute to the observed associations.

Since our analysis uses crude CDC PLACES prevalence estimates rather
than age-adjusted estimates, we considered age composition as an
additional potential confounder, particularly for hypertension. We also
considered population density because densely populated neighborhoods
may have greater proximity to parks while experiencing different
environmental and social conditions associated with health outcomes.

Therefore, we expanded our exploratory analytical framework to include
age composition and population density as additional covariates
alongside neighborhood poverty.

## Additional Data Sources

Two additional datasets were collected to construct the age composition
and population density covariates.

**Table 19. Additional data sources and reference periods.**

| Dataset | Source | Period | Geography | Variables Used |
|:---|:---|:---|:---|:---|
| ACS Table B01001: Sex by Age | [U.S. Census Bureau](https://data.census.gov/table/ACSDT5Y2023.B01001) | 2019–2023 | Census tract | Total population, population aged 18+, and population aged 65+ |
| Census Tracts Gazetteer File | [U.S. Census Bureau](https://www.census.gov/geographies/reference-files/time-series/geo/gazetteer-files.2023.html) | 2023 | Census tract | Census tract GEOID and land area |

**Assessment of Additional Datasets**

- **ACS Table B01001:** This dataset provides census tract-level
  population estimates by age and sex. We use this dataset to calculate
  the percentage of adults aged 65 years and older and obtain total
  population estimates for calculating population density.

- **Census Tracts Gazetteer File:** This dataset provides geographic
  information for census tracts, including land and water area. We use
  land area together with ACS population estimates to calculate
  population density.

- **Geography:** Both datasets are available at the census tract level.
  We use the existing 2020 census tract-to-NTA crosswalk to aggregate
  the additional variables to the NTA level.

- **Timing:** The additional datasets are consistent with the
  approximate reference periods of the original datasets.

Both datasets were manually downloaded on December 5, 2026, and stored
in `data/raw/`. The original raw files are preserved without
modification, and all subsequent data cleaning and transformations are
performed in R.

## Document Additional Raw Data

**Table 20. Additional raw data sources.**

``` r
additional_source_df =
  tibble(
    file = c("ACSDT5Y2023.B01001-Data.csv", "2023_gaz_tracts_36.txt"),
    url = c(
      "https://data.census.gov/table/ACSDT5Y2023.B01001",
      "https://www2.census.gov/geo/docs/maps-data/data/gazetteer/2023_Gazetteer/2023_gaz_tracts_36.txt"
    )
  )

additional_source_df |>
  rename(`Raw file` = file, Source = url) |>
  knitr::kable()
```

| Raw file | Source |
|:---|:---|
| ACSDT5Y2023.B01001-Data.csv | <https://data.census.gov/table/ACSDT5Y2023.B01001> |
| 2023_gaz_tracts_36.txt | <https://www2.census.gov/geo/docs/maps-data/data/gazetteer/2023_Gazetteer/2023_gaz_tracts_36.txt> |

``` r
full_source_df =
  bind_rows(select(source_df, file, url), additional_source_df)

write_csv(full_source_df, "data/clean/full_source_list.csv")
```

The source table records the filenames and locations of the additional
inputs. The combined list of all raw files and sources is saved as
data/clean/full_source_list.csv.

## Import and Clean ACS Population Data

The ACS dataset contains population estimates by age and sex. We retain
the relevant population variables to calculate total population, adult
population aged 18 years and older, and population aged 65 years and
older for each census tract.

**Table 21. ACS population data completeness.**

``` r
acs_age_df =
  read_csv(
    "data/raw/ACSDT5Y2023.B01001-Data.csv",
    col_types = cols(GEO_ID = col_character())) |>
  filter(str_detect(GEO_ID, "^1400000US[0-9]{11}$")) |>
  mutate(tract_geoid = str_sub(GEO_ID, -11)) |>
  select(tract_geoid,
    B01001_001E, B01001_003E, B01001_004E, B01001_005E, B01001_006E,
    B01001_027E, B01001_028E, B01001_029E, B01001_030E, B01001_020E,
    B01001_021E, B01001_022E, B01001_023E, B01001_024E, B01001_025E,
    B01001_044E, B01001_045E, B01001_046E, B01001_047E, B01001_048E,
    B01001_049E) |>
  mutate(across(B01001_001E:B01001_049E, as.numeric)) |>
  mutate(
    total_pop = B01001_001E,
    pop_under18 =
      B01001_003E + B01001_004E + B01001_005E + B01001_006E + B01001_027E +
      B01001_028E + B01001_029E + B01001_030E,
    acs_adult_pop = total_pop - pop_under18,
    pop_age65plus =
      B01001_020E + B01001_021E + B01001_022E + B01001_023E + B01001_024E +
      B01001_025E + B01001_044E + B01001_045E + B01001_046E + B01001_047E +
      B01001_048E + B01001_049E) |>
  select(tract_geoid, total_pop, acs_adult_pop, pop_age65plus)

acs_age_df |>
  summarize(
    n_tracts = n(),
    missing_total_pop = sum(is.na(total_pop)),
    missing_adult_pop = sum(is.na(acs_adult_pop)),
    missing_age65plus = sum(is.na(pop_age65plus))) |>
  rename(`Tract records` = n_tracts,
         `Missing total population` = missing_total_pop,
         `Missing adult population` = missing_adult_pop,
         `Missing age 65+ population` = missing_age65plus) |>
  knitr::kable()
```

| Tract records | Missing total population | Missing adult population | Missing age 65+ population |
|---:|---:|---:|---:|
| 2327 | 0 | 0 | 0 |

The ACS data contain 2,327 census tract records, with no missing values
in the three population measures used in this analysis.

## Import and Clean Census Tract Land Area Data

The 2023 Census Gazetteer dataset contains geographic information for
census tracts across New York State. We retain the census tract
identifier and land area measured in square meters. Water area is
excluded because population density is calculated using land area.

**Table 22. Example census tract land area records.**

``` r
# Import the Census Tracts Gazetteer File from the U.S. Census Bureau.
tract_area_df =
  read_delim(
    "data/raw/2023_gaz_tracts_36.txt",
    delim = "\t",
    col_types = cols(GEOID = col_character())
  ) |>

  # Standardize column names.
  janitor::clean_names() |>

  # Retain census tract identifiers and land area.
  select(
    tract_geoid = geoid,
    land_area_m2 = aland
  ) |>

  # Retain census tracts belonging to the five NYC counties.
  filter(
    str_sub(tract_geoid, 1, 5) %in%
      c("36005", "36047", "36061", "36081", "36085")
  )

# Inspect the first six observations.
tract_area_df |>
  head() |>
  knitr::kable()
```

| tract_geoid | land_area_m2 |
|:------------|-------------:|
| 36005000100 |      1677210 |
| 36005000200 |       448105 |
| 36005000400 |       775416 |
| 36005001600 |       485078 |
| 36005001901 |       205007 |
| 36005001902 |       469741 |

**Table 23. Land area data completeness.**

``` r
# Check the number of census tracts and missing land area values.
tract_area_df |>
  summarize(
    n_tracts = n(),
    n_unique_tracts = n_distinct(tract_geoid),
    missing_land_area = sum(is.na(land_area_m2))
  ) |>
  knitr::kable()
```

| n_tracts | n_unique_tracts | missing_land_area |
|---------:|----------------:|------------------:|
|     2327 |            2327 |                 0 |

The land area data contain 2,327 unique NYC census tracts, with no
missing land area values.

## Validate Geographic Identifiers

Before joining the datasets, we verify that census tract identifiers are
unique to prevent duplication during data integration.

**Table 24. Census tract identifier validation.**

``` r
# Compare the number of observations and unique census tracts.
tibble(
  dataset = c("ACS", "Gazetteer", "Crosswalk"),
  n_tracts = c(
    nrow(acs_age_df),
    nrow(tract_area_df),
    nrow(crosswalk_df)
  ),
  n_unique_tracts = c(
    n_distinct(acs_age_df$tract_geoid),
    n_distinct(tract_area_df$tract_geoid),
    n_distinct(crosswalk_df$tract_geoid)
  )
) |>
  mutate(n_duplicates = n_tracts - n_unique_tracts) |>
  rename(Dataset = dataset, `Tract records` = n_tracts,
         `Unique tracts` = n_unique_tracts, `Duplicate records` = n_duplicates) |>
  knitr::kable()
```

| Dataset   | Tract records | Unique tracts | Duplicate records |
|:----------|--------------:|--------------:|------------------:|
| ACS       |          2327 |          2327 |                 0 |
| Gazetteer |          2327 |          2327 |                 0 |
| Crosswalk |          2327 |          2327 |                 0 |

``` r
# Stop the analysis if duplicated geographic identifiers are detected.
if (nrow(acs_age_df) != n_distinct(acs_age_df$tract_geoid) |
    nrow(tract_area_df) != n_distinct(tract_area_df$tract_geoid) |
    nrow(crosswalk_df) != n_distinct(crosswalk_df$tract_geoid)) {
  stop("Duplicate census tract identifiers found.")
}
```

All three datasets contain 2,327 unique tract identifiers, with no
duplicate records.

## Combine Additional Census Tract Data

Both additional datasets are measured at the census tract level. We use
the existing census tract-to-NTA crosswalk to assign population and land
area information to their corresponding NTAs and retain the residential
NTAs included in our original analytical dataset.

**Table 25. Completeness after joining demographic data.**

``` r
# Join population and land area data to the existing crosswalk.
tract_demographic_df =
  crosswalk_df |>
  left_join(acs_age_df, by = "tract_geoid") |>
  left_join(tract_area_df, by = "tract_geoid") |>

  # Retain NTAs included in the preliminary analysis.
  filter(nta_id %in% nta_df$nta_id)

# Check for missing information before aggregation.
tract_demographic_df |>
  summarize(
    n_tracts = n(),
    missing_population = sum(is.na(total_pop)),
    missing_adult_pop = sum(is.na(acs_adult_pop)),
    missing_age65 = sum(is.na(pop_age65plus)),
    missing_land_area = sum(is.na(land_area_m2))
  ) |>
  knitr::kable()
```

| n_tracts | missing_population | missing_adult_pop | missing_age65 | missing_land_area |
|---:|---:|---:|---:|---:|
| 2255 | 0 | 0 | 0 | 0 |

After restricting the data to the NTAs in our study, 2,255 census tracts
remained. None had missing population or land area values. This includes
tracts without PLACES estimates, since the new covariates describe the
entire neighborhood.

## Aggregate Demographic Data to NTAs

If any required tract population or land-area value is missing, the
corresponding NTA total is retained as missing rather than treating the
missing tract as zero.

Population counts and land areas are aggregated from census tracts to
NTAs to maintain consistency with the geographic level of our original
analysis. Population counts and land areas are summed before calculating
percentages and densities to account for differences in census tract
population and size.

Age composition is defined as the percentage of adults aged 65 years and
older among all adults aged 18 years and older.

$$
\text{Age 65+ (\%)} =
\frac{\text{Population aged 65+}}
{\text{Population aged 18+}} \times 100
$$

Population density is defined as the total population, including
children, divided by land area in square kilometers.

$$
\text{Population density} =
\frac{\text{Total population}}
{\text{Land area (km}^2\text{)}}
$$

**Table 26. Example aggregated NTA demographic records.**

``` r
# Aggregate census tract population counts and land area to NTAs.
nta_demographic_df =
  tract_demographic_df |>
  group_by(nta_id) |>
  summarize(
    total_pop = sum(total_pop),
    acs_adult_pop = sum(acs_adult_pop),
    pop_age65plus = sum(pop_age65plus),

    # Convert land area from square meters to square kilometers.
    land_area_km2 = sum(land_area_m2) / 1000000,
    .groups = "drop"
  ) |>

  # Calculate the percentage of adults aged 65 years and older.
  mutate(
    pct_age65plus = case_when(
      acs_adult_pop > 0 ~ 100 * pop_age65plus / acs_adult_pop
    ),

    # Calculate population density in people per square kilometer.
    population_density = case_when(
      land_area_km2 > 0 ~ total_pop / land_area_km2
    )
  )

# Inspect the aggregated NTA-level demographic dataset.
nta_demographic_df |>
  head() |>
  knitr::kable(digits = 2)
```

| nta_id | total_pop | acs_adult_pop | pop_age65plus | land_area_km2 | pct_age65plus | population_density |
|:---|---:|---:|---:|---:|---:|---:|
| BK0101 | 39227 | 34044 | 3680 | 3.30 | 10.81 | 11897.58 |
| BK0102 | 66064 | 53621 | 4064 | 2.66 | 7.58 | 24798.92 |
| BK0103 | 46005 | 23987 | 4111 | 1.41 | 17.14 | 32557.97 |
| BK0104 | 51706 | 43377 | 6761 | 4.87 | 15.59 | 10626.39 |
| BK0201 | 24936 | 20962 | 4407 | 0.93 | 21.02 | 26825.02 |
| BK0202 | 40031 | 33388 | 3427 | 2.21 | 10.26 | 18151.13 |

## Create the Updated Analytical Dataset

The newly calculated age composition and population density variables
are joined to the original NTA-level analytical dataset. A separate
dataset is created to preserve the original dataset used in the
preliminary exploratory analysis.

**Table 27. Expanded analytical dataset completeness.**

``` r
# Add age composition and population density to the original dataset.
nta_regression_df =
  nta_df |>
  left_join(
    nta_demographic_df |>
      select(
        nta_id,
        pct_age65plus,
        population_density
      ),
    by = "nta_id"
  )

# Verify that the join did not duplicate or remove NTAs.
if (nrow(nta_regression_df) != nrow(nta_df) |
    nrow(nta_regression_df) != n_distinct(nta_regression_df$nta_id)) {
  stop("Check NTA identifiers and joins.")
}

# Check the dimensions and completeness of the updated dataset.
nta_regression_df |>
  summarize(
    n_nta = n(),
    n_variables = ncol(nta_regression_df),
    missing_age = sum(is.na(pct_age65plus)),
    missing_density = sum(is.na(population_density))
  ) |>
  knitr::kable()
```

| n_nta | n_variables | missing_age | missing_density |
|------:|------------:|------------:|----------------:|
|   197 |          16 |           0 |               0 |

The updated analytical dataset contains 197 NTAs and 16 variables. Age
composition and population density were available for all 197 NTAs.

## Export Updated Analytical Dataset

``` r
# Export the updated analytical dataset for the regression analysis.
write_csv(
  nta_regression_df,
  "data/clean/nta_regression.csv"
)
```

## Exploratory analysis of additional covariates

**Table 28. Distribution of additional neighborhood characteristics.**

``` r
demographic_long_df =
  nta_regression_df |>
  select(pct_age65plus, population_density) |>
  pivot_longer(everything(), names_to = "variable", values_to = "value") |>
  mutate(variable = fct_recode(factor(variable),
         "Adults aged 65+ (%)" = "pct_age65plus",
         "Population density (people/km²)" = "population_density")) |>
  drop_na(value)

demographic_long_df |>
  group_by(variable) |>
  summarize(n = n(), mean = mean(value), sd = sd(value),
            median = median(value), min = min(value), max = max(value)) |>
  rename(Measure = variable, `Number of NTAs` = n, Mean = mean,
         SD = sd, Median = median, Minimum = min, Maximum = max) |>
  knitr::kable(digits = 1)
```

| Measure | Number of NTAs | Mean | SD | Median | Minimum | Maximum |
|:---|---:|---:|---:|---:|---:|---:|
| Adults aged 65+ (%) | 197 | 20.4 | 5.8 | 19.6 | 6.0 | 39.3 |
| Population density (people/km²) | 197 | 18244.2 | 10969.1 | 15901.4 | 1421.1 | 61844.2 |

The median proportion of adults aged 65 or older was 19.6%, ranging from
6.0% to 39.3%. Median population density was 15,901 people per km²,
ranging from 1,421 to 61,844 people per km². These are unweighted
neighborhood summaries.

``` r
demographic_long_df |>
  ggplot(aes(x = value)) +
  geom_histogram(bins = 25, fill = "steelblue", color = "white") +
  facet_wrap(~ variable, scales = "free_x") +
  labs(title = "Distribution of additional neighborhood characteristics",
       x = NULL, y = "Number of NTAs")
```

<img src="Final-Report_files/figure-gfm/additional_distribution_plot-1.png" alt="" width="90%" />

Population density has a wide range, and its mean (18,244 people per
km²) exceeds its median (15,901), suggesting right skew. The mean and
median for age composition are closer (20.4% and 19.6%, respectively).

``` r
nta_regression_df |>
  pivot_longer(c(pct_age65plus, population_density),
               names_to = "variable", values_to = "value") |>
  mutate(variable = fct_recode(factor(variable),
         "Adults aged 65+ (%)" = "pct_age65plus",
         "Population density (people/km²)" = "population_density")) |>
  ggplot(aes(x = value, y = park_access_pct)) +
  geom_point(aes(color = borough), alpha = .5) +
  geom_smooth(method = "lm", se = FALSE, color = "black") +
  facet_wrap(~ variable, scales = "free_x") +
  viridis::scale_color_viridis(discrete = TRUE) +
  labs(title = "Additional covariates and park accessibility",
       x = NULL, y = "Park access (%)", color = "Borough")
```

<img src="Final-Report_files/figure-gfm/demographic_park_scatter-1.png" alt="" width="90%" />

The scatterplots examine how the additional neighborhood characteristics
relate to park accessibility. We also calculate Pearson correlations
with park accessibility and the three health outcomes to address the
fourth research question.

**Table 29. Pearson correlations of age composition and population
density with park access and health outcomes.**

``` r
nta_regression_df |>
  pivot_longer(c(pct_age65plus, population_density),
               names_to = "variable", values_to = "value") |>
  group_by(variable) |>
  summarize(
    park = cor(value, park_access_pct),
    depression = cor(value, depression_pct),
    asthma = cor(value, asthma_pct),
    hypertension = cor(value, hypertension_pct)) |>
  mutate(variable = fct_recode(factor(variable),
    "Adults aged 65+" = "pct_age65plus",
    "Population density" = "population_density")) |>
  rename(Characteristic = variable, `Park access` = park,
         Depression = depression, `Current asthma` = asthma,
         `High blood pressure` = hypertension) |>
  knitr::kable(digits = 2)
```

| Characteristic     | Park access | Depression | Current asthma | High blood pressure |
|:-------------------|------------:|-----------:|---------------:|--------------------:|
| Adults aged 65+    |       -0.30 |      -0.33 |          -0.23 |                0.33 |
| Population density |        0.48 |       0.54 |           0.09 |               -0.32 |

These correlations describe unadjusted linear relationships.
Associations with exposure and outcome can motivate adjustment, but
cannot establish confounding. In the regression results below, we
examine how the park accessibility coefficients change when these
characteristics are included.

## Sequential regression models

These models are exploratory; age and density were added after the
initial EDA. Each NTA is weighted equally. We use the same complete-case
sample across all models and outcomes to avoid changes in sample
composition when comparing coefficients. Park accessibility is expressed
per 10 percentage points, as in the EDA. Density is expressed per 1,000
people/km² for interpretability; this rescaling does not change model
fit.

**Table 30. Sequential regression model specifications.**

| Model                 | Predictors                   |
|-----------------------|------------------------------|
| Model 1               | Park access                  |
| Model 2               | Model 1 + poverty            |
| Model 3               | Model 2 + age composition    |
| Model 4               | Model 3 + population density |
| Model 5 (sensitivity) | Model 4 + borough            |

``` r
regression_df =
  nta_regression_df |>
  drop_na(depression_pct, asthma_pct, hypertension_pct,
          park_access_pct, poverty_pct, pct_age65plus,
          population_density, borough) |>
  mutate(park_access_10 = park_access_pct / 10,
         density_1000 = population_density / 1000,
         borough = factor(borough))
```

All 197 NTAs were retained in the regression analysis. Using the same
sample across models allows us to compare changes in the park
accessibility coefficient without changes in sample composition.

``` r
models_df =
  regression_df |>
  pivot_longer(c(depression_pct, asthma_pct, hypertension_pct),
               names_to = "outcome", values_to = "prevalence") |>
  mutate(outcome = fct_recode(fct_inorder(outcome),
         "Depression" = "depression_pct",
         "Current asthma" = "asthma_pct",
         "High blood pressure" = "hypertension_pct")) |>
  nest(data = -outcome) |>
  mutate(
    model_1 = map(data, \(df) lm(prevalence ~ park_access_10, data = df)),
    model_2 = map(data, \(df) lm(prevalence ~ park_access_10 + poverty_pct, data = df)),
    model_3 = map(data, \(df) lm(prevalence ~ park_access_10 + poverty_pct + pct_age65plus, data = df)),
    model_4 = map(data, \(df) lm(prevalence ~ park_access_10 + poverty_pct + pct_age65plus + density_1000, data = df)),
    model_5 = map(data, \(df) lm(prevalence ~ park_access_10 + poverty_pct + pct_age65plus + density_1000 + borough, data = df))) |>
  pivot_longer(model_1:model_5, names_to = "model", values_to = "fit") |>
  mutate(model = fct_recode(fct_inorder(model),
         "Model 1" = "model_1", "Model 2" = "model_2",
         "Model 3" = "model_3", "Model 4" = "model_4",
         "Model 5" = "model_5"))

regression_results_df =
  models_df |>
  mutate(results = map(fit, broom::tidy)) |>
  select(outcome, model, results) |>
  unnest(results)

park_results_df =
  regression_results_df |>
  filter(term == "park_access_10")
```

### Regression results

**Table 31. Estimated prevalence difference per 10-percentage-point
higher park access.**

``` r
park_results_df |>
  select(outcome, model, estimate, std.error, p.value) |>
  mutate(p.value = case_when(p.value < .001 ~ "<0.001",
                             TRUE ~ as.character(round(p.value, 4)))) |>
  rename(`Health outcome` = outcome, Model = model,
         `Difference in prevalence (percentage points)` = estimate,
         `Standard error (percentage points)` = std.error, `p-value` = p.value) |>
  knitr::kable(digits = 4)
```

| Health outcome | Model | Difference in prevalence (percentage points) | Standard error (percentage points) | p-value |
|:---|:---|---:|---:|:---|
| Depression | Model 1 | 0.6472 | 0.0774 | \<0.001 |
| Depression | Model 2 | 0.6122 | 0.0839 | \<0.001 |
| Depression | Model 3 | 0.5644 | 0.0840 | \<0.001 |
| Depression | Model 4 | 0.3914 | 0.0847 | \<0.001 |
| Depression | Model 5 | 0.1291 | 0.0740 | 0.0826 |
| Current asthma | Model 1 | 0.0900 | 0.0625 | 0.1511 |
| Current asthma | Model 2 | -0.1301 | 0.0545 | 0.018 |
| Current asthma | Model 3 | -0.1437 | 0.0555 | 0.0104 |
| Current asthma | Model 4 | -0.1172 | 0.0599 | 0.0517 |
| Current asthma | Model 5 | -0.1969 | 0.0564 | \<0.001 |
| High blood pressure | Model 1 | -0.9618 | 0.2301 | \<0.001 |
| High blood pressure | Model 2 | -1.7122 | 0.2087 | \<0.001 |
| High blood pressure | Model 3 | -1.4246 | 0.1856 | \<0.001 |
| High blood pressure | Model 4 | -1.0504 | 0.1877 | \<0.001 |
| High blood pressure | Model 5 | -0.7501 | 0.1792 | \<0.001 |

**Depression.** In Model 1, a 10-percentage-point higher park
accessibility was associated with a 0.65-percentage-point higher
depression prevalence (p \< 0.001). Adjusting for poverty and age
produced relatively small changes (0.61 and 0.56, respectively). Adding
population density reduced the coefficient to 0.39, and adding borough
reduced it further to 0.13 (p = 0.083). Density and borough may partly
explain the unexpected positive association in the unadjusted analysis.
The Model 5 estimate is not statistically significant at the nominal
0.05 level.

**Current asthma.** The unadjusted association was weak and positive
(0.09, p = 0.151). After adjusting for poverty, the coefficient became
negative (−0.13, p = 0.018), suggesting potential confounding by
poverty. Adjustment for age and density resulted in smaller changes. The
coefficient was −0.12 in Model 4 (p = 0.052) and −0.20 after adding
borough (p \< 0.001). Thus, the evidence for an inverse association
depends on the adjustment set.

**High blood pressure.** Adjustment for poverty strengthened the
negative association from −0.96 to −1.71 percentage points. Adding age
composition and density attenuated the coefficient to −1.42 and −1.05,
respectively. In Model 5, a 10-percentage-point higher park
accessibility was associated with a 0.75-percentage-point lower high
blood pressure prevalence (p \< 0.001). This was the most consistent
association across the five models.

### Changes after adjustment and potential confounding

**Table 32. Absolute relative change in the park accessibility
coefficient compared with the preceding model.**

``` r
park_results_df |>
  select(outcome, model, estimate) |>
  pivot_wider(names_from = model, values_from = estimate) |>
  mutate(
    poverty_change = 100 * abs((`Model 2` - `Model 1`) / `Model 1`),
    age_change = 100 * abs((`Model 3` - `Model 2`) / `Model 2`),
    density_change = 100 * abs((`Model 4` - `Model 3`) / `Model 3`),
    borough_change = 100 * abs((`Model 5` - `Model 4`) / `Model 4`)) |>
  select(outcome, poverty_change, age_change, density_change, borough_change) |>
  rename(
    `Health outcome` = outcome,
    `After adding poverty (%)` = poverty_change,
    `After adding age (%)` = age_change,
    `After adding density (%)` = density_change,
    `After adding borough (%)` = borough_change) |>
  knitr::kable(digits = 1)
```

| Health outcome | After adding poverty (%) | After adding age (%) | After adding density (%) | After adding borough (%) |
|:---|---:|---:|---:|---:|
| Depression | 5.4 | 7.8 | 30.7 | 67.0 |
| Current asthma | 244.5 | 10.5 | 18.4 | 68.0 |
| High blood pressure | 78.0 | 16.8 | 26.3 | 28.6 |

Using a 10% change in estimate as a descriptive heuristic (not a formal
test), poverty appears particularly relevant for asthma and high blood
pressure, while age composition is more relevant for high blood pressure
than depression. Density and borough substantially change the estimates
for all three outcomes. For asthma, the initial coefficient is close to
zero and reverses direction after poverty adjustment, so its relative
percentage change should be interpreted cautiously.

These changes suggest potential confounding, but they do not establish
it. They depend on the order of adjustment and the assumed relationships
among the variables. In particular, the added covariates cannot be
confirmed as confounders using this cross-sectional analysis alone.

``` r
park_results_df |>
  ggplot(aes(x = model, y = estimate, group = outcome)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_point(size = 2.5, color = "steelblue") +
  geom_line(color = "steelblue") +
  facet_wrap(~ outcome) +
  labs(title = "Park access coefficients across sequential models",
       x = NULL, y = "Difference in prevalence (percentage points)",
       caption = "Estimates per 10-percentage-point higher park access.") +
  theme(axis.text.x = element_text(angle = 45, hjust = 1))
```

<img src="Final-Report_files/figure-gfm/regression_plot-1.png" alt="" width="90%" />

The coefficient plots show three different patterns: the positive
depression association gradually weakens, the asthma association
reverses after poverty adjustment, and the high blood pressure
association remains negative throughout. The dashed line represents no
association. Standard errors are reported in the table; the figure
displays point estimates only.

### Expanded-model results

**Table 33. Conditional associations in Model 4.**

``` r
regression_results_df |>
  filter(model == "Model 4", term != "(Intercept)") |>
  mutate(term = fct_recode(factor(term),
    "Park access (per 10 percentage points)" = "park_access_10",
    "Poverty (per percentage point)" = "poverty_pct",
    "Adults aged 65+ (per percentage point)" = "pct_age65plus",
    "Density (per 1,000 people/km²)" = "density_1000")) |>
  select(outcome, term, estimate, std.error, p.value) |>
  mutate(p.value = case_when(p.value < .001 ~ "<0.001",
                             TRUE ~ as.character(round(p.value, 4)))) |>
  rename(`Health outcome` = outcome, Predictor = term,
         `Difference in prevalence (percentage points)` = estimate,
         `Standard error (percentage points)` = std.error,
         `p-value` = p.value) |>
  knitr::kable(digits = 4)
```

| Health outcome | Predictor | Difference in prevalence (percentage points) | Standard error (percentage points) | p-value |
|:---|:---|---:|---:|:---|
| Depression | Park access (per 10 percentage points) | 0.3914 | 0.0847 | \<0.001 |
| Depression | Poverty (per percentage point) | -0.0045 | 0.0146 | 0.7577 |
| Depression | Adults aged 65+ (per percentage point) | -0.0488 | 0.0221 | 0.0285 |
| Depression | Density (per 1,000 people/km²) | 0.0685 | 0.0126 | \<0.001 |
| Current asthma | Park access (per 10 percentage points) | -0.1172 | 0.0599 | 0.0517 |
| Current asthma | Poverty (per percentage point) | 0.1018 | 0.0103 | \<0.001 |
| Current asthma | Adults aged 65+ (per percentage point) | -0.0222 | 0.0156 | 0.1566 |
| Current asthma | Density (per 1,000 people/km²) | -0.0105 | 0.0089 | 0.2416 |
| High blood pressure | Park access (per 10 percentage points) | -1.0504 | 0.1877 | \<0.001 |
| High blood pressure | Poverty (per percentage point) | 0.4368 | 0.0322 | \<0.001 |
| High blood pressure | Adults aged 65+ (per percentage point) | 0.3661 | 0.0490 | \<0.001 |
| High blood pressure | Density (per 1,000 people/km²) | -0.1482 | 0.0280 | \<0.001 |

In Model 4, an additional 1,000 people per km² was associated with a
0.07-percentage-point higher depression prevalence. Poverty was
positively associated with asthma and high blood pressure prevalence
(0.10 and 0.44 percentage points per percentage point of poverty,
respectively). A one-percentage-point higher proportion of adults aged
65 or older was associated with a 0.37-percentage-point higher high
blood pressure prevalence. Each estimate holds the other model
predictors constant.

### Model fit

**Table 34. Model fit across health outcomes and adjustment levels.**

``` r
model_fit_df =
  models_df |>
  mutate(model_fit = map(fit, broom::glance)) |>
  select(outcome, model, model_fit) |>
  unnest(model_fit) |>
  select(outcome, model, nobs, r.squared, adj.r.squared)

model_fit_df |>
  rename(`Health outcome` = outcome, Model = model,
         `Number of NTAs` = nobs, `R-squared` = r.squared,
         `Adjusted R-squared` = adj.r.squared) |>
  knitr::kable(digits = 3)
```

| Health outcome      | Model   | Number of NTAs | R-squared | Adjusted R-squared |
|:--------------------|:--------|---------------:|----------:|-------------------:|
| Depression          | Model 1 |            197 |     0.264 |              0.260 |
| Depression          | Model 2 |            197 |     0.268 |              0.261 |
| Depression          | Model 3 |            197 |     0.299 |              0.288 |
| Depression          | Model 4 |            197 |     0.392 |              0.379 |
| Depression          | Model 5 |            197 |     0.615 |              0.598 |
| Current asthma      | Model 1 |            197 |     0.011 |              0.005 |
| Current asthma      | Model 2 |            197 |     0.364 |              0.357 |
| Current asthma      | Model 3 |            197 |     0.369 |              0.359 |
| Current asthma      | Model 4 |            197 |     0.373 |              0.360 |
| Current asthma      | Model 5 |            197 |     0.539 |              0.519 |
| High blood pressure | Model 1 |            197 |     0.082 |              0.078 |
| High blood pressure | Model 2 |            197 |     0.363 |              0.356 |
| High blood pressure | Model 3 |            197 |     0.518 |              0.510 |
| High blood pressure | Model 4 |            197 |     0.579 |              0.570 |
| High blood pressure | Model 5 |            197 |     0.681 |              0.668 |

For asthma, the largest improvement in adjusted R-squared occurred after
adding poverty (0.005 to 0.357). For high blood pressure, adding age
composition further improved adjusted R-squared from 0.356 to 0.510.
Model 5 had the highest adjusted R-squared for all three outcomes (0.598
for depression, 0.519 for asthma, and 0.668 for high blood pressure),
suggesting that borough captures additional geographic variation. Better
model fit does not necessarily imply better control of confounding.

### Regression diagnostics

``` r
diagnostic_df =
  models_df |>
  filter(model %in% c("Model 4", "Model 5")) |>
  mutate(diagnostics = map2(data, fit, \(df, mod)
    df |>
      modelr::add_predictions(mod) |>
      modelr::add_residuals(mod))) |>
  select(outcome, model, diagnostics) |>
  unnest(diagnostics)

diagnostic_df |>
  ggplot(aes(x = pred, y = resid)) +
  geom_hline(yintercept = 0, linetype = "dashed") +
  geom_point(alpha = .5) +
  geom_smooth(se = FALSE, color = "steelblue") +
  facet_grid(model ~ outcome, scales = "free") +
  labs(title = "Residuals versus fitted values",
       x = "Fitted prevalence (%)", y = "Residual (percentage points)")
```

<img src="Final-Report_files/figure-gfm/regression_diagnostics-1.png" alt="" width="90%" />

``` r
diagnostic_df |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 20, fill = "steelblue", color = "white") +
  facet_grid(model ~ outcome, scales = "free") +
  labs(title = "Distribution of regression residuals",
       x = "Residual (percentage points)", y = "Number of NTAs")
```

<img src="Final-Report_files/figure-gfm/regression_diagnostics-2.png" alt="" width="90%" />

**Residuals versus fitted values.** These plots are used to check for
curvature and changes in residual spread across fitted prevalence
values.

**Residual histograms.** These plots are used to assess approximate
symmetry and identify unusually large residuals.

Neither plot assesses spatial independence or rules out influential
observations. Conventional standard errors and p-values should be
interpreted cautiously because spatial dependence and uncertainty in the
PLACES estimates are not incorporated.

P-values smaller than 0.001 are displayed as \<0.001.

## Export results

``` r
write_csv(regression_results_df, "data/clean/regression_results.csv")
write_csv(model_fit_df, "data/clean/model_fit.csv")
```

# Discussion

## Answers to our research questions

**Q1 — Equity in park access.** Median park accessibility was highest in
Manhattan (100.0%) and lowest in Staten Island (74.6%). Poverty was
positively correlated with park proximity (r = 0.39), contrary to our
initial expectation. This does not establish equity in park size,
quality or actual use.

**Q2 — Park access and health.** The unadjusted associations differed by
outcome: depression was positively associated with park access, asthma
showed a weak association, and high blood pressure was negatively
associated. Only the high blood pressure result consistently supported
our initial expectation across all models.

**Q3 — Role of poverty.** Adjustment for poverty reversed the asthma
coefficient (0.09 to −0.13 percentage points) and strengthened the
negative high blood pressure coefficient (−0.96 to −1.71). The
depression coefficient changed relatively little. These patterns suggest
potential confounding by poverty, especially for asthma and high blood
pressure.

**Q4 — Additional neighborhood characteristics.** The additional
correlation table and scatterplots describe associations with age
composition and density. In Model 4, higher density was associated with
higher depression prevalence, while a greater proportion of older adults
was associated with higher high blood pressure prevalence. These
characteristics help contextualize the initial findings.

**Q5 — Associations after expanded adjustment.** In Model 4, the
depression coefficient remained positive (0.39), asthma was weakly
negative (−0.12, p = 0.052), and high blood pressure remained negative
(−1.05). After adding borough in Model 5, the depression estimate
weakened to 0.13 (p = 0.083), while asthma and high blood pressure were
negatively associated with park access. All estimates refer to
10-percentage-point higher park accessibility. The findings are
sensitive to adjustment for neighborhood characteristics, but do not
establish causal effects.

## Explanation of unexpected findings

Higher-poverty neighborhoods may have greater proximity to parks because
of differences in urban development and density. However, a nearby park
may be small, overcrowded, poorly maintained, or otherwise difficult to
use. We did not measure those characteristics.

The positive depression association weakened substantially after adding
population density and borough. Other urban characteristics, such as
housing stress, noise and crowding, could contribute to this pattern,
but were not directly measured. High blood pressure showed the most
consistent inverse association, even after adjustment, although residual
confounding remains possible.

## Strengths

A major strength of this project was the integration of multiple
publicly available datasets to examine neighborhood-level relationships
between the built environment, socioeconomic conditions, and population
health.

The use of a consistent geographic unit enabled comparisons across
residential neighborhoods throughout NYC. The sequential modeling
approach also allowed us to examine how associations changed after
accounting for additional covariates.

Furthermore, our analytical approach evolved in response to exploratory
findings. Rather than assuming that the initial hypotheses were correct,
we collected additional data and investigated alternative explanations
for the observed relationships.

All data cleaning, integration, and statistical analyses were documented
using R Markdown and version-controlled through GitHub to support
transparency and reproducibility.

## Limitations

Several limitations should be considered when interpreting our findings.

First, this study used a cross-sectional ecological design. Associations
observed at the neighborhood level cannot be directly translated into
individual-level associations, and the temporal relationship between
park accessibility and health outcomes cannot be established.

Second, our exposure measure captures proximity to parks rather than
park quality, size, safety, tree canopy, accessibility for individuals
with disabilities, or actual park utilization. Consequently, the
analysis may not capture the dimensions of green space most relevant to
health.

Third, the CDC PLACES health outcomes are model-based small-area
estimates rather than direct observations. Differences across
neighborhoods may partially reflect the demographic and socioeconomic
inputs used to construct these estimates. Our regression analysis
treated the estimated prevalence values as observed outcomes and did not
propagate uncertainty from the original PLACES estimates.

Fourth, although our regression models accounted for poverty, age
composition, population density, and (in sensitivity analysis) borough,
other potentially important characteristics were unavailable, including
air pollution, traffic exposure, housing conditions, healthcare access,
physical activity, and other socioeconomic factors. Residual confounding
remains possible.

Fifth, some census tracts were not represented in the CDC PLACES
dataset. The population coverage of these omissions has not yet been
verified, and incomplete coverage could introduce differences between
aggregated estimates and the true NTA-level prevalence.

The percentage aged 65 or older is a limited summary of age structure,
not age standardization. Park access also clusters near 100%, and its
2023 metadata references 2017 population estimates, creating potential
temporal mismatch.

Finally, nearby neighborhoods may share environmental, socioeconomic,
and demographic characteristics. Our conventional linear regression
models did not explicitly account for spatial autocorrelation. Multiple
associations were also examined, and the additional models were
developed after observing the exploratory results. Therefore,
statistical significance should be interpreted cautiously.

## Implications and Future Research

Our findings highlight the importance of considering multiple dimensions
of park accessibility when evaluating urban health equity. Geographic
proximity alone may not adequately characterize residents’ opportunities
to experience the potential health benefits of urban green spaces.

Future research could incorporate additional measures of park acreage,
park quality, tree canopy, environmental exposures, and actual park
utilization. Individual-level or longitudinal data could also help
distinguish neighborhood-level associations from individual health
effects.

Additional statistical analyses could account for spatial
autocorrelation, investigate effect modification across boroughs, and
examine whether the association between park accessibility and health
differs by socioeconomic conditions. We also need to verify the 2020
Census populations of the tracts missing from PLACES and estimate the
proportion of adults not covered by the health estimates.

## Conclusion

Park proximity varies across NYC neighborhoods, and its associations
with health depend on the outcome and adjustment set. High blood
pressure showed the most consistent inverse association. Poverty, age
composition, density and borough helped contextualize the other
patterns, but our ecological cross-sectional study cannot establish
whether park access improves individual health.
