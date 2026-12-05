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

### Exploratory Analysis of Additional Covariates

Before conducting regression analyses, we examine the distribution of
age composition and population density across NTAs to better understand
the characteristics of the newly introduced covariates. Each NTA
contributes equally to these descriptive summaries.

``` r
# Summarize the distribution of age composition and population density.
nta_regression_df |>
  select(pct_age65plus, population_density) |>
  pivot_longer(
    everything(),
    names_to = "variable",
    values_to = "value"
  ) |>
  filter(is.finite(value)) |>
  group_by(variable) |>
  summarize(
    n = n(),
    mean = mean(value),
    sd = sd(value),
    median = median(value),
    min = min(value),
    max = max(value),
    .groups = "drop"
  ) |>
  knitr::kable(digits = 2)
```

| variable           |   n |     mean |       sd |   median |     min |      max |
|:-------------------|----:|---------:|---------:|---------:|--------:|---------:|
| pct_age65plus      | 197 |    20.42 |     5.84 |    19.62 |    5.99 |    39.27 |
| population_density | 197 | 18244.21 | 10969.14 | 15901.44 | 1421.10 | 61844.15 |

### Distribution of Additional Covariates

Histograms are used to examine the distribution of age composition and
population density and identify potential skewness or extreme
observations.

``` r
# Reshape the additional covariates for visualization.
nta_regression_df |>
  select(pct_age65plus, population_density) |>
  pivot_longer(
    everything(),
    names_to = "variable",
    values_to = "value"
  ) |>
  mutate(
    variable = recode(
      variable,
      pct_age65plus = "Adults aged 65+ (%)",
      population_density = "Population density (people/km2)"
    )
  ) |>

  # Visualize the distribution of each covariate.
  ggplot(aes(x = value)) +
  geom_histogram(bins = 25) +
  facet_wrap(~ variable, scales = "free_x") +
  labs(
    title = "Distribution of Additional Neighborhood Characteristics",
    x = NULL,
    y = "Number of NTAs"
  )
```

<img src="Additional-Analysis_files/figure-gfm/additional_distribution_plot-1.png" alt="" width="90%" />

### Correlation Analysis of Additional Covariates

Pearson correlations are examined to describe the relationships among
park accessibility, poverty, age composition, population density, and
the three health outcomes. These correlations also provide a preliminary
assessment of potential multicollinearity among predictors, although
correlation alone does not establish confounding.

``` r
# Calculate Pearson correlations among analytical variables.
nta_regression_df |>
  select(
    park_access_pct,
    poverty_pct,
    pct_age65plus,
    population_density,
    depression_pct,
    asthma_pct,
    hypertension_pct
  ) |>
  filter(if_all(everything(), is.finite)) |>
  cor() |>
  knitr::kable(digits = 2)
```

|  | park_access_pct | poverty_pct | pct_age65plus | population_density | depression_pct | asthma_pct | hypertension_pct |
|:---|---:|---:|---:|---:|---:|---:|---:|
| park_access_pct | 1.00 | 0.39 | -0.30 | 0.48 | 0.51 | 0.10 | -0.29 |
| poverty_pct | 0.39 | 1.00 | -0.32 | 0.33 | 0.26 | 0.59 | 0.38 |
| pct_age65plus | -0.30 | -0.32 | 1.00 | -0.30 | -0.33 | -0.23 | 0.33 |
| population_density | 0.48 | 0.33 | -0.30 | 1.00 | 0.54 | 0.09 | -0.32 |
| depression_pct | 0.51 | 0.26 | -0.33 | 0.54 | 1.00 | 0.26 | -0.44 |
| asthma_pct | 0.10 | 0.59 | -0.23 | 0.09 | 0.26 | 1.00 | 0.59 |
| hypertension_pct | -0.29 | 0.38 | 0.33 | -0.32 | -0.44 | 0.59 | 1.00 |

### Statistical Analysis

Simple and multiple linear regression models are used to examine the
associations between park accessibility and estimated adult prevalence
of depression, current asthma, and high blood pressure. Each health
outcome is modeled separately as a continuous dependent variable, with
park accessibility as the primary independent variable.

Four sequential models are developed for each health outcome to examine
whether the observed associations change after accounting for potential
socioeconomic, demographic, and urban contextual factors.

| Model | Adjustment | Predictors |
|:---|:---|:---|
| Model 1 | Unadjusted | Park accessibility |
| Model 2 | Socioeconomic adjustment | Park accessibility + Poverty |
| Model 3 | Socioeconomic and demographic adjustment | Park accessibility + Poverty + Age composition |
| Model 4 | Full adjustment | Park accessibility + Poverty + Age composition + Population density |

Regression coefficients, 95% confidence intervals, and p-values are
reported to assess the magnitude, direction, and statistical
significance of the associations. A nominal significance level of 0.05
is used, with findings interpreted as exploratory. All analyses are
conducted at the NTA level, with each NTA receiving equal weight.

### Prepare the Regression Dataset

To ensure comparability across sequential models and health outcomes, we
retain the same set of NTAs for all regression analyses by excluding
observations with missing or non-finite values in the required
analytical variables.

``` r
# Retain complete observations across all regression variables.
regression_df =
  nta_regression_df |>
  filter(
    if_all(
      c(
        depression_pct,
        asthma_pct,
        hypertension_pct,
        park_access_pct,
        poverty_pct,
        pct_age65plus,
        population_density
      ),
      is.finite
    )
  )

# Report the final analytical sample size.
tibble(
  original_n = nrow(nta_regression_df),
  regression_n = nrow(regression_df),
  excluded_n = nrow(nta_regression_df) - nrow(regression_df)
) |>
  knitr::kable()
```

| original_n | regression_n | excluded_n |
|-----------:|-------------:|-----------:|
|        197 |          197 |          0 |

### Linear Regression: Depression

We examine the unadjusted association between park accessibility and
depression prevalence, followed by sequential adjustment for poverty,
age composition, and population density.

``` r
# Model 1: Unadjusted association.
model_dep_1 =
  lm(
    depression_pct ~ park_access_pct,
    data = regression_df
  )

# Model 2: Adjust for neighborhood poverty.
model_dep_2 =
  lm(
    depression_pct ~ park_access_pct + poverty_pct,
    data = regression_df
  )

# Model 3: Additionally adjust for age composition.
model_dep_3 =
  lm(
    depression_pct ~ park_access_pct + poverty_pct +
      pct_age65plus,
    data = regression_df
  )

# Model 4: Additionally adjust for population density.
model_dep_4 =
  lm(
    depression_pct ~ park_access_pct + poverty_pct +
      pct_age65plus + population_density,
    data = regression_df
  )
```

### Linear Regression: Current Asthma

The same sequential regression approach is applied to examine the
association between park accessibility and current asthma prevalence.

``` r
# Model 1: Unadjusted association.
model_asthma_1 =
  lm(
    asthma_pct ~ park_access_pct,
    data = regression_df
  )

# Model 2: Adjust for neighborhood poverty.
model_asthma_2 =
  lm(
    asthma_pct ~ park_access_pct + poverty_pct,
    data = regression_df
  )

# Model 3: Additionally adjust for age composition.
model_asthma_3 =
  lm(
    asthma_pct ~ park_access_pct + poverty_pct +
      pct_age65plus,
    data = regression_df
  )

# Model 4: Additionally adjust for population density.
model_asthma_4 =
  lm(
    asthma_pct ~ park_access_pct + poverty_pct +
      pct_age65plus + population_density,
    data = regression_df
  )
```

### Linear Regression: High Blood Pressure

We examine the association between park accessibility and high blood
pressure prevalence using the same sequential adjustment approach, with
particular attention to age composition because hypertension prevalence
varies substantially by age.

``` r
# Model 1: Unadjusted association.
model_htn_1 =
  lm(
    hypertension_pct ~ park_access_pct,
    data = regression_df
  )

# Model 2: Adjust for neighborhood poverty.
model_htn_2 =
  lm(
    hypertension_pct ~ park_access_pct + poverty_pct,
    data = regression_df
  )

# Model 3: Additionally adjust for age composition.
model_htn_3 =
  lm(
    hypertension_pct ~ park_access_pct + poverty_pct +
      pct_age65plus,
    data = regression_df
  )

# Model 4: Additionally adjust for population density.
model_htn_4 =
  lm(
    hypertension_pct ~ park_access_pct + poverty_pct +
      pct_age65plus + population_density,
    data = regression_df
  )
```

### Regression Results

Regression results are combined into a single table to compare the
direction, magnitude, and statistical significance of the park
accessibility coefficient across health outcomes and levels of covariate
adjustment.

Because park accessibility and health prevalence are measured as
percentages on a 0–100 scale, the park accessibility coefficient
represents the estimated percentage-point difference in health
prevalence associated with a one-percentage-point increase in park
accessibility, holding the other included covariates constant.

``` r
# Organize the 12 regression models by outcome and adjustment level.
models_df =
  tibble(
    outcome = rep(
      c("Depression", "Current asthma", "High blood pressure"),
      each = 4
    ),
    model = rep(
      c("Model 1", "Model 2", "Model 3", "Model 4"),
      times = 3
    ),
    fit = list(
      model_dep_1, model_dep_2,
      model_dep_3, model_dep_4,

      model_asthma_1, model_asthma_2,
      model_asthma_3, model_asthma_4,

      model_htn_1, model_htn_2,
      model_htn_3, model_htn_4
    )
  )

# Extract regression coefficients, confidence intervals, and p-values.
regression_results_df =
  models_df |>
  mutate(
    results = map(
      fit,
      \(x) broom::tidy(x, conf.int = TRUE)
    )
  ) |>
  select(-fit) |>
  unnest(results)

# Compare park accessibility coefficients across all models.
regression_results_df |>
  filter(term == "park_access_pct") |>
  select(
    outcome,
    model,
    estimate,
    std.error,
    conf.low,
    conf.high,
    p.value
  ) |>
  knitr::kable(digits = 4)
```

| outcome             | model   | estimate | std.error | conf.low | conf.high | p.value |
|:--------------------|:--------|---------:|----------:|---------:|----------:|--------:|
| Depression          | Model 1 |   0.0647 |    0.0077 |   0.0495 |    0.0800 |  0.0000 |
| Depression          | Model 2 |   0.0612 |    0.0084 |   0.0447 |    0.0778 |  0.0000 |
| Depression          | Model 3 |   0.0564 |    0.0084 |   0.0399 |    0.0730 |  0.0000 |
| Depression          | Model 4 |   0.0391 |    0.0085 |   0.0224 |    0.0558 |  0.0000 |
| Current asthma      | Model 1 |   0.0090 |    0.0062 |  -0.0033 |    0.0213 |  0.1511 |
| Current asthma      | Model 2 |  -0.0130 |    0.0055 |  -0.0238 |   -0.0023 |  0.0180 |
| Current asthma      | Model 3 |  -0.0144 |    0.0056 |  -0.0253 |   -0.0034 |  0.0104 |
| Current asthma      | Model 4 |  -0.0117 |    0.0060 |  -0.0235 |    0.0001 |  0.0517 |
| High blood pressure | Model 1 |  -0.0962 |    0.0230 |  -0.1416 |   -0.0508 |  0.0000 |
| High blood pressure | Model 2 |  -0.1712 |    0.0209 |  -0.2124 |   -0.1301 |  0.0000 |
| High blood pressure | Model 3 |  -0.1425 |    0.0186 |  -0.1791 |   -0.1059 |  0.0000 |
| High blood pressure | Model 4 |  -0.1050 |    0.0188 |  -0.1421 |   -0.0680 |  0.0000 |

### Fully Adjusted Regression Results

The fully adjusted models are examined to describe the conditional
associations of park accessibility, poverty, age composition, and
population density with each health outcome.

``` r
# Display coefficients for all predictors in the fully adjusted models.
regression_results_df |>
  filter(
    model == "Model 4",
    term != "(Intercept)"
  ) |>
  select(
    outcome,
    term,
    estimate,
    std.error,
    conf.low,
    conf.high,
    p.value
  ) |>
  knitr::kable(digits = 6)
```

| outcome | term | estimate | std.error | conf.low | conf.high | p.value |
|:---|:---|---:|---:|---:|---:|---:|
| Depression | park_access_pct | 0.039137 | 0.008471 | 0.022429 | 0.055844 | 0.000007 |
| Depression | poverty_pct | -0.004496 | 0.014553 | -0.033200 | 0.024208 | 0.757715 |
| Depression | pct_age65plus | -0.048799 | 0.022113 | -0.092414 | -0.005183 | 0.028514 |
| Depression | population_density | 0.000069 | 0.000013 | 0.000044 | 0.000093 | 0.000000 |
| Current asthma | park_access_pct | -0.011722 | 0.005988 | -0.023533 | 0.000089 | 0.051743 |
| Current asthma | poverty_pct | 0.101847 | 0.010288 | 0.081554 | 0.122139 | 0.000000 |
| Current asthma | pct_age65plus | -0.022232 | 0.015633 | -0.053066 | 0.008602 | 0.156604 |
| Current asthma | population_density | -0.000010 | 0.000009 | -0.000028 | 0.000007 | 0.241628 |
| High blood pressure | park_access_pct | -0.105036 | 0.018771 | -0.142060 | -0.068011 | 0.000000 |
| High blood pressure | poverty_pct | 0.436797 | 0.032250 | 0.373187 | 0.500406 | 0.000000 |
| High blood pressure | pct_age65plus | 0.366125 | 0.049003 | 0.269471 | 0.462779 | 0.000000 |
| High blood pressure | population_density | -0.000148 | 0.000028 | -0.000203 | -0.000093 | 0.000000 |

### Visualization of Regression Coefficients

A coefficient plot is used to visualize changes in the association
between park accessibility and each health outcome across the four
regression models. Points represent estimated regression coefficients,
horizontal lines represent 95% confidence intervals, and the vertical
dashed line represents the null value of zero.

``` r
# Visualize park accessibility coefficients across regression models.
regression_results_df |>
  filter(term == "park_access_pct") |>
  mutate(model = fct_rev(factor(model))) |>
  ggplot(aes(x = estimate, y = model, color = model)) +

  # Add a reference line representing no association.
  geom_vline(xintercept = 0, linetype = "dashed") +

  # Plot the regression coefficients.
  geom_point(size = 3) +

  # Add 95% confidence intervals.
  geom_errorbar(
    aes(xmin = conf.low, xmax = conf.high),
    orientation = "y",
    width = 0.15
  ) +

  # Display a separate panel for each health outcome.
  facet_wrap(~ outcome) +
  scale_colour_viridis_d() +
  labs(
    title = "Park Accessibility and Health Outcomes",
    subtitle = "Unadjusted and adjusted linear regression models",
    x = "Regression coefficient (95% CI)",
    y = NULL,
    caption = paste(
      "Model 1: Unadjusted; Model 2: + Poverty;",
      "Model 3: + Age; Model 4: + Population density"
    )
  ) +
  theme_minimal() +
  theme(legend.position = "none")
```

<img src="Additional-Analysis_files/figure-gfm/regression_plot-1.png" alt="" width="90%" />

### Model Goodness of Fit

R-squared and adjusted R-squared are examined to assess the proportion
of variability in each health outcome explained by the regression
models. Adjusted R-squared accounts for differences in the number of
predictors across models.

``` r
# Extract goodness-of-fit statistics from each regression model.
model_fit_df =
  models_df |>
  mutate(model_fit = map(fit, broom::glance)) |>
  select(-fit) |>
  unnest(model_fit) |>
  select(
    outcome,
    model,
    nobs,
    r.squared,
    adj.r.squared,
    p.value,
    AIC
  )

# Display goodness-of-fit statistics.
model_fit_df |>
  knitr::kable(digits = 4)
```

| outcome             | model   | nobs | r.squared | adj.r.squared | p.value |       AIC |
|:--------------------|:--------|-----:|----------:|--------------:|--------:|----------:|
| Depression          | Model 1 |  197 |    0.2641 |        0.2604 |  0.0000 |  796.9095 |
| Depression          | Model 2 |  197 |    0.2685 |        0.2609 |  0.0000 |  797.7485 |
| Depression          | Model 3 |  197 |    0.2989 |        0.2880 |  0.0000 |  791.3738 |
| Depression          | Model 4 |  197 |    0.3919 |        0.3792 |  0.0000 |  765.3332 |
| Current asthma      | Model 1 |  197 |    0.0105 |        0.0055 |  0.1511 |  712.6842 |
| Current asthma      | Model 2 |  197 |    0.3637 |        0.3572 |  0.0000 |  627.6960 |
| Current asthma      | Model 3 |  197 |    0.3689 |        0.3591 |  0.0000 |  628.1042 |
| Current asthma      | Model 4 |  197 |    0.3734 |        0.3603 |  0.0000 |  628.6938 |
| High blood pressure | Model 1 |  197 |    0.0822 |        0.0775 |  0.0000 | 1226.4591 |
| High blood pressure | Model 2 |  197 |    0.3628 |        0.3562 |  0.0000 | 1156.5890 |
| High blood pressure | Model 3 |  197 |    0.5178 |        0.5103 |  0.0000 | 1103.6549 |
| High blood pressure | Model 4 |  197 |    0.5792 |        0.5704 |  0.0000 | 1078.8490 |

### Regression Diagnostics

Diagnostic plots are examined to assess linearity, normality of
residuals, homoscedasticity, and potentially influential observations in
the fully adjusted linear regression models.

``` r
# Diagnostic plots for the fully adjusted depression model.
par(mfrow = c(2, 2))
plot(model_dep_4)
```

<img src="Additional-Analysis_files/figure-gfm/regression_diagnostics-1.png" alt="" width="90%" />

``` r
# Diagnostic plots for the fully adjusted asthma model.
par(mfrow = c(2, 2))
plot(model_asthma_4)
```

<img src="Additional-Analysis_files/figure-gfm/regression_diagnostics-2.png" alt="" width="90%" />

``` r
# Diagnostic plots for the fully adjusted high blood pressure model.
par(mfrow = c(2, 2))
plot(model_htn_4)
```

<img src="Additional-Analysis_files/figure-gfm/regression_diagnostics-3.png" alt="" width="90%" />

``` r
# Reset the plotting layout.
par(mfrow = c(1, 1))
```

### Export Regression Results

The regression coefficients and model goodness-of-fit statistics are
exported for subsequent interpretation and presentation in the final
report.

``` r
# Export regression coefficients and confidence intervals.
write_csv(
  regression_results_df,
  "data/clean/regression_results.csv"
)

# Export model goodness-of-fit statistics.
write_csv(
  model_fit_df,
  "data/clean/model_fit.csv"
)
```
