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
