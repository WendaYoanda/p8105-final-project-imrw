Additional Analysis: Park Access and Health Across NYC Neighborhoods
================

### Import Existing Analytical Data

This analysis builds upon the cleaned NTA-level dataset generated during
the preliminary analysis. We import the existing analytical dataset and
census tract-to-NTA crosswalk to maintain consistency with the previous
stage of the project.

``` r
# Import the cleaned NTA-level dataset from the preliminary analysis.
nta_df =
  read_csv("data/clean/nta_analysis.csv")

# Import the census tract-to-NTA crosswalk.
crosswalk_df =
  read_csv(
    "data/raw/dcp_tract_to_nta_2020.csv",
    col_types = cols(.default = col_character())
  ) |>
  janitor::clean_names() |>
  select(
    tract_geoid = geoid,
    nta_id = ntacode
  )

# Import the original source manifest.
source_manifest_df =
  read_csv("data/clean/source_manifest.csv")

# Verify the dimensions of the imported datasets.
dim(nta_df)
```

    ## [1] 197  14

``` r
dim(crosswalk_df)
```

    ## [1] 2327    2

## Additional Analysis

### Rationale for Additional Analysis

Following our preliminary exploratory analysis, we observed several
associations that were inconsistent with our initial hypotheses. In
particular, greater park accessibility was positively correlated with
depression prevalence, while its association with current asthma was
relatively weak.

These findings prompted us to investigate additional neighborhood-level
characteristics that may contribute to the observed associations.

Since CDC PLACES provides crude rather than age-adjusted prevalence
estimates, we considered age composition as an additional potential
confounder, particularly for hypertension. We also considered population
density because densely populated neighborhoods may have greater
proximity to parks while experiencing different environmental and social
conditions associated with health outcomes.

Therefore, we expanded our exploratory analytical framework to include
age composition and population density as additional covariates
alongside neighborhood poverty.

### Additional Data Sources

Two additional datasets were collected to construct the age composition
and population density covariates.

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

### Document Additional Raw Data

``` r
# Document filenames and sources of the additional datasets.
additional_source_df =
  tribble(
    ~file, ~url,
    "ACSDT5Y2023.B01001-Data.csv",
    "https://data.census.gov/table/ACSDT5Y2023.B01001",

    "2023_gaz_tracts_36.txt",
    "https://www2.census.gov/geo/docs/maps-data/data/gazetteer/2023_Gazetteer/2023_gaz_tracts_36.txt"
  ) |>
  mutate(path = str_c("data/raw/", file))

# Confirm that both raw datasets are available.
stopifnot(all(file.exists(additional_source_df$path)))

# Record file sizes and MD5 checksums for reproducibility.
additional_manifest_df =
  additional_source_df |>
  mutate(
    bytes = file.size(path),
    md5 = unname(tools::md5sum(path))
  ) |>
  select(file, url, bytes, md5)

# Display information about the additional raw datasets.
additional_manifest_df |>
  select(file, bytes, md5) |>
  knitr::kable()
```

| file                        |   bytes | md5                              |
|:----------------------------|--------:|:---------------------------------|
| ACSDT5Y2023.B01001-Data.csv | 1352493 | 0b2f8cf29cff76d14a593d3cb4e5e991 |
| 2023_gaz_tracts_36.txt      | 1087802 | cf54e80d2dffb83ed4287ae1ac80e529 |

``` r
# Combine the original and additional source manifests.
full_source_manifest_df =
  bind_rows(source_manifest_df, additional_manifest_df) |>
  distinct(file, .keep_all = TRUE)

# Export the complete source manifest without overwriting the original.
write_csv(
  full_source_manifest_df,
  "data/clean/full_source_manifest.csv"
)
```

### Import and Clean ACS Population Data

The ACS dataset contains population estimates by age and sex. We retain
the relevant population variables to calculate total population, adult
population aged 18 years and older, and population aged 65 years and
older for each census tract.

``` r
# Identify ACS variable codes for males and females younger than 18.
under18_vars =
  sprintf("B01001_%03dE", c(3:6, 27:30))

# Identify ACS variable codes for males and females aged 65 and older.
age65_vars =
  sprintf("B01001_%03dE", c(20:25, 44:49))

# Import the ACS Sex by Age dataset from the U.S. Census Bureau.
acs_age_df =
  read_csv(
    "data/raw/ACSDT5Y2023.B01001-Data.csv",
    col_types = cols(.default = col_character())
  ) |>

  # Retain valid census tract records and exclude the descriptive row.
  filter(str_detect(GEO_ID, "^1400000US[0-9]{11}$")) |>

  # Extract the 11-digit census tract identifier.
  mutate(tract_geoid = str_sub(GEO_ID, -11)) |>

  # Retain the required population estimates.
  select(
    tract_geoid,
    B01001_001E,
    all_of(under18_vars),
    all_of(age65_vars)
  ) |>

  # Convert population estimates into numeric values.
  mutate(across(-tract_geoid, as.numeric)) |>

  # Calculate total population and population counts by age group.
  mutate(
    total_pop = B01001_001E,
    pop_under18 = rowSums(across(all_of(under18_vars))),
    acs_adult_pop = total_pop - pop_under18,
    pop_age65plus = rowSums(across(all_of(age65_vars)))
  ) |>

  # Retain the calculated population variables.
  select(
    tract_geoid,
    total_pop,
    acs_adult_pop,
    pop_age65plus
  )

# Inspect the first six observations.
acs_age_df |>
  head() |>
  knitr::kable()
```

| tract_geoid | total_pop | acs_adult_pop | pop_age65plus |
|:------------|----------:|--------------:|--------------:|
| 36005000100 |      3538 |          3538 |            83 |
| 36005000200 |      5177 |          4295 |           715 |
| 36005000400 |      6481 |          5035 |           865 |
| 36005001600 |      6011 |          4745 |          1243 |
| 36005001901 |      2401 |          1845 |            35 |
| 36005001902 |      1979 |          1754 |            70 |

``` r
# Check the number of census tracts and missing values.
acs_age_df |>
  summarize(
    n_tracts = n(),
    n_unique_tracts = n_distinct(tract_geoid),
    missing_total_pop = sum(is.na(total_pop)),
    missing_adult_pop = sum(is.na(acs_adult_pop)),
    missing_age65plus = sum(is.na(pop_age65plus))
  ) |>
  knitr::kable()
```

| n_tracts | n_unique_tracts | missing_total_pop | missing_adult_pop | missing_age65plus |
|---:|---:|---:|---:|---:|
| 2327 | 2327 | 0 | 0 | 0 |

### Import and Clean Census Tract Land Area Data

The 2023 Census Gazetteer dataset contains geographic information for
census tracts across New York State. We retain the census tract
identifier and land area measured in square meters. Water area is
excluded because population density is calculated using land area.

``` r
# Import the Census Tracts Gazetteer File from the U.S. Census Bureau.
tract_area_df =
  read_tsv(
    "data/raw/2023_gaz_tracts_36.txt",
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

### Validate Geographic Identifiers

Before joining the datasets, we verify that census tract identifiers are
unique to prevent duplication during data integration.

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
  knitr::kable()
```

| dataset   | n_tracts | n_unique_tracts | n_duplicates |
|:----------|---------:|----------------:|-------------:|
| ACS       |     2327 |            2327 |            0 |
| Gazetteer |     2327 |            2327 |            0 |
| Crosswalk |     2327 |            2327 |            0 |

``` r
# Stop the analysis if duplicated geographic identifiers are detected.
stopifnot(
  !anyDuplicated(acs_age_df$tract_geoid),
  !anyDuplicated(tract_area_df$tract_geoid),
  !anyDuplicated(crosswalk_df$tract_geoid)
)
```

### Combine Additional Census Tract Data

Both additional datasets are measured at the census tract level. We use
the existing census tract-to-NTA crosswalk to assign population and land
area information to their corresponding NTAs and retain the residential
NTAs included in our original analytical dataset.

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

### Aggregate Demographic Data to NTAs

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
    pct_age65plus = if_else(
      acs_adult_pop > 0,
      100 * pop_age65plus / acs_adult_pop,
      NA_real_
    ),

    # Calculate population density in people per square kilometer.
    population_density = if_else(
      land_area_km2 > 0,
      total_pop / land_area_km2,
      NA_real_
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

### Create the Updated Analytical Dataset

The newly calculated age composition and population density variables
are joined to the original NTA-level analytical dataset. A separate
dataset is created to preserve the original dataset used in the
preliminary exploratory analysis.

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
stopifnot(
  nrow(nta_regression_df) == nrow(nta_df),
  !anyDuplicated(nta_regression_df$nta_id)
)

# Check the dimensions and completeness of the updated dataset.
nta_regression_df |>
  summarize(
    n_nta = n(),
    n_variables = ncol(nta_regression_df),
    missing_age = sum(!is.finite(pct_age65plus)),
    missing_density = sum(!is.finite(population_density))
  ) |>
  knitr::kable()
```

| n_nta | n_variables | missing_age | missing_density |
|------:|------------:|------------:|----------------:|
|   197 |          16 |           0 |               0 |

The updated analytical dataset contains 197 NTAs and 16 variables.

### Export Updated Analytical Dataset

``` r
# Export the updated analytical dataset for the regression analysis.
write_csv(
  nta_regression_df,
  "data/clean/nta_regression.csv"
)
```
