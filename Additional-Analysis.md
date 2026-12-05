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
