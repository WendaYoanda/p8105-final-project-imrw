Additional Analysis
================
By Irene Wen, Maxwell J Dooley, Ryan Kao, and Wenda Yoanda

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
    col_types = cols(geoid = col_character())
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

Since our analysis uses crude CDC PLACES prevalence estimates rather
than age-adjusted estimates, we considered age composition as an
additional potential confounder, particularly for hypertension. We also
considered population density because densely populated neighborhoods
may have greater proximity to parks while experiencing different
environmental and social conditions associated with health outcomes.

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
additional_source_df =
  tribble(
    ~file, ~url,
    "ACSDT5Y2023.B01001-Data.csv",
    "https://data.census.gov/table/ACSDT5Y2023.B01001",
    "2023_gaz_tracts_36.txt",
    "https://www2.census.gov/geo/docs/maps-data/data/gazetteer/2023_Gazetteer/2023_gaz_tracts_36.txt")

additional_source_df |>
  rename(`Raw file` = file, Source = url) |>
  knitr::kable()
```

| Raw file | Source |
|:---|:---|
| ACSDT5Y2023.B01001-Data.csv | <https://data.census.gov/table/ACSDT5Y2023.B01001> |
| 2023_gaz_tracts_36.txt | <https://www2.census.gov/geo/docs/maps-data/data/gazetteer/2023_Gazetteer/2023_gaz_tracts_36.txt> |

``` r
full_source_manifest_df =
  bind_rows(source_manifest_df, additional_source_df)

write_csv(full_source_manifest_df,
          "data/clean/full_source_manifest.csv")
```

The source table records the filenames and locations of the additional
inputs. Previously recorded checksums are retained in the original
manifest; checksums are not calculated for the new inputs in this
simplified analysis.

### Import and Clean ACS Population Data

The ACS dataset contains population estimates by age and sex. We retain
the relevant population variables to calculate total population, adult
population aged 18 years and older, and population aged 65 years and
older for each census tract.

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

### Import and Clean Census Tract Land Area Data

The 2023 Census Gazetteer dataset contains geographic information for
census tracts across New York State. We retain the census tract
identifier and land area measured in square meters. Water area is
excluded because population density is calculated using land area.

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

After restricting the data to the NTAs in our study, 2,255 census tracts
remained. None had missing population or land area values. This includes
tracts without PLACES estimates, since the new covariates describe the
entire neighborhood.

### Aggregate Demographic Data to NTAs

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

### Export Updated Analytical Dataset

``` r
# Export the updated analytical dataset for the regression analysis.
write_csv(
  nta_regression_df,
  "data/clean/nta_regression.csv"
)
```

### Exploratory analysis of additional covariates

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
  knitr::kable(digits = 1, caption = "Distribution of additional neighborhood characteristics.")
```

| Measure | Number of NTAs | Mean | SD | Median | Minimum | Maximum |
|:---|---:|---:|---:|---:|---:|---:|
| Adults aged 65+ (%) | 197 | 20.4 | 5.8 | 19.6 | 6.0 | 39.3 |
| Population density (people/km²) | 197 | 18244.2 | 10969.1 | 15901.4 | 1421.1 | 61844.2 |

Distribution of additional neighborhood characteristics.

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

![](Additional-Analysis_files/figure-gfm/additional_distribution_plot-1.png)<!-- -->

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

![](Additional-Analysis_files/figure-gfm/demographic_park_scatter-1.png)<!-- -->

These plots help assess whether age composition and population density
are related to park accessibility and whether the patterns differ across
boroughs. An association with park access alone does not establish
confounding.

### Sequential regression models

These models are exploratory; age and density were added after the
initial EDA. Each NTA is weighted equally. We use the same complete-case
sample across all models and outcomes to avoid changes in sample
composition when comparing coefficients. Park accessibility is expressed
per 10 percentage points, as in the EDA. Density is expressed per 1,000
people/km² for interpretability; this rescaling does not change model
fit.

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

#### Regression results

``` r
park_results_df |>
  select(outcome, model, estimate, std.error, p.value) |>
  rename(`Health outcome` = outcome, Model = model,
         `Difference in prevalence (percentage points)` = estimate,
         `Standard error (percentage points)` = std.error, `p-value` = p.value) |>
  knitr::kable(digits = 4,
    caption = "Estimated prevalence difference per 10-percentage-point higher park access.")
```

| Health outcome | Model | Difference in prevalence (percentage points) | Standard error (percentage points) | p-value |
|:---|:---|---:|---:|---:|
| Depression | Model 1 | 0.6472 | 0.0774 | 0.0000 |
| Depression | Model 2 | 0.6122 | 0.0839 | 0.0000 |
| Depression | Model 3 | 0.5644 | 0.0840 | 0.0000 |
| Depression | Model 4 | 0.3914 | 0.0847 | 0.0000 |
| Depression | Model 5 | 0.1291 | 0.0740 | 0.0826 |
| Current asthma | Model 1 | 0.0900 | 0.0625 | 0.1511 |
| Current asthma | Model 2 | -0.1301 | 0.0545 | 0.0180 |
| Current asthma | Model 3 | -0.1437 | 0.0555 | 0.0104 |
| Current asthma | Model 4 | -0.1172 | 0.0599 | 0.0517 |
| Current asthma | Model 5 | -0.1969 | 0.0564 | 0.0006 |
| High blood pressure | Model 1 | -0.9618 | 0.2301 | 0.0000 |
| High blood pressure | Model 2 | -1.7122 | 0.2087 | 0.0000 |
| High blood pressure | Model 3 | -1.4246 | 0.1856 | 0.0000 |
| High blood pressure | Model 4 | -1.0504 | 0.1877 | 0.0000 |
| High blood pressure | Model 5 | -0.7501 | 0.1792 | 0.0000 |

Estimated prevalence difference per 10-percentage-point higher park
access.

**Depression.** In Model 1, a 10-percentage-point higher park
accessibility was associated with a 0.65-percentage-point higher
depression prevalence (p \< 0.001). Adjusting for poverty and age
produced relatively small changes (0.61 and 0.56, respectively). Adding
population density reduced the coefficient to 0.39, and adding borough
reduced it further to 0.13 (p = 0.083). Density and borough may partly
explain the unexpected positive association in the unadjusted analysis.

**Current asthma.** The unadjusted association was weak and positive
(0.09, p = 0.151). After adjusting for poverty, the coefficient became
negative (−0.13, p = 0.018), suggesting potential confounding by
poverty. Adjustment for age and density resulted in smaller changes. The
coefficient was −0.12 in Model 4 (p = 0.052) and −0.20 after adding
borough (p \< 0.001).

**High blood pressure.** Adjustment for poverty strengthened the
negative association from −0.96 to −1.71 percentage points. Adding age
composition and density attenuated the coefficient to −1.42 and −1.05,
respectively. In Model 5, a 10-percentage-point higher park
accessibility was associated with a 0.75-percentage-point lower high
blood pressure prevalence (p \< 0.001). This was the most consistent
association across the five models.

#### Changes after adjustment and potential confounding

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
  knitr::kable(digits = 1,
    caption = "Absolute relative change in the park accessibility coefficient compared with the preceding model.")
```

| Health outcome | After adding poverty (%) | After adding age (%) | After adding density (%) | After adding borough (%) |
|:---|---:|---:|---:|---:|
| Depression | 5.4 | 7.8 | 30.7 | 67.0 |
| Current asthma | 244.5 | 10.5 | 18.4 | 68.0 |
| High blood pressure | 78.0 | 16.8 | 26.3 | 28.6 |

Absolute relative change in the park accessibility coefficient compared
with the preceding model.

Using a 10% change in estimate as an exploratory guide, poverty appears
particularly relevant for asthma and high blood pressure, while age
composition is more relevant for high blood pressure than depression.
Density and borough substantially change the estimates for all three
outcomes. For asthma, the initial coefficient is close to zero and
reverses direction after poverty adjustment, so its relative percentage
change should be interpreted cautiously.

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

![](Additional-Analysis_files/figure-gfm/regression_plot-1.png)<!-- -->

The coefficient plots show three different patterns: the positive
depression association gradually weakens, the asthma association
reverses after poverty adjustment, and the high blood pressure
association remains negative throughout. The dashed line represents no
association. Standard errors are reported in the table; the figure
displays point estimates only.

#### Expanded-model results

``` r
regression_results_df |>
  filter(model == "Model 4", term != "(Intercept)") |>
  mutate(term = fct_recode(factor(term),
    "Park access (per 10 percentage points)" = "park_access_10",
    "Poverty (per percentage point)" = "poverty_pct",
    "Adults aged 65+ (per percentage point)" = "pct_age65plus",
    "Density (per 1,000 people/km²)" = "density_1000")) |>
  select(outcome, term, estimate, std.error, p.value) |>
  rename(`Health outcome` = outcome, Predictor = term,
         `Difference in prevalence (percentage points)` = estimate,
         `Standard error (percentage points)` = std.error,
         `p-value` = p.value) |>
  knitr::kable(digits = 4, caption = "Conditional associations in Model 4.")
```

| Health outcome | Predictor | Difference in prevalence (percentage points) | Standard error (percentage points) | p-value |
|:---|:---|---:|---:|---:|
| Depression | Park access (per 10 percentage points) | 0.3914 | 0.0847 | 0.0000 |
| Depression | Poverty (per percentage point) | -0.0045 | 0.0146 | 0.7577 |
| Depression | Adults aged 65+ (per percentage point) | -0.0488 | 0.0221 | 0.0285 |
| Depression | Density (per 1,000 people/km²) | 0.0685 | 0.0126 | 0.0000 |
| Current asthma | Park access (per 10 percentage points) | -0.1172 | 0.0599 | 0.0517 |
| Current asthma | Poverty (per percentage point) | 0.1018 | 0.0103 | 0.0000 |
| Current asthma | Adults aged 65+ (per percentage point) | -0.0222 | 0.0156 | 0.1566 |
| Current asthma | Density (per 1,000 people/km²) | -0.0105 | 0.0089 | 0.2416 |
| High blood pressure | Park access (per 10 percentage points) | -1.0504 | 0.1877 | 0.0000 |
| High blood pressure | Poverty (per percentage point) | 0.4368 | 0.0322 | 0.0000 |
| High blood pressure | Adults aged 65+ (per percentage point) | 0.3661 | 0.0490 | 0.0000 |
| High blood pressure | Density (per 1,000 people/km²) | -0.1482 | 0.0280 | 0.0000 |

Conditional associations in Model 4.

In Model 4, an additional 1,000 people per km² was associated with a
0.07-percentage-point higher depression prevalence. Poverty was
positively associated with asthma and high blood pressure prevalence
(0.10 and 0.44 percentage points per percentage point of poverty,
respectively). A one-percentage-point higher proportion of adults aged
65 or older was associated with a 0.37-percentage-point higher high
blood pressure prevalence. Each estimate holds the other model
predictors constant.

#### Model fit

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
  knitr::kable(digits = 3, caption = "Model fit across health outcomes and adjustment levels.")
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

Model fit across health outcomes and adjustment levels.

For asthma, the largest improvement in adjusted R-squared occurred after
adding poverty (0.005 to 0.357). For high blood pressure, adding age
composition further improved adjusted R-squared from 0.356 to 0.510.
Model 5 had the highest adjusted R-squared for all three outcomes (0.598
for depression, 0.519 for asthma, and 0.668 for high blood pressure),
suggesting that borough captures additional geographic variation. Better
model fit does not necessarily imply better control of confounding.

#### Regression diagnostics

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

![](Additional-Analysis_files/figure-gfm/regression_diagnostics-1.png)<!-- -->

``` r
diagnostic_df |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 20, fill = "steelblue", color = "white") +
  facet_grid(model ~ outcome, scales = "free") +
  labs(title = "Distribution of regression residuals",
       x = "Residual (percentage points)", y = "Number of NTAs")
```

![](Additional-Analysis_files/figure-gfm/regression_diagnostics-2.png)<!-- -->

**Residuals versus fitted values.** These plots are used to check for
curvature and changes in residual spread across fitted prevalence
values.

**Residual histograms.** These plots are used to assess approximate
symmetry and identify unusually large residuals.

Neither plot assesses spatial independence or rules out influential
observations. Conventional standard errors and p-values should be
interpreted cautiously because spatial dependence and uncertainty in the
PLACES estimates are not incorporated.

P-values displayed as 0.0000 are rounded values, not exactly zero.

### Export results

``` r
write_csv(regression_results_df, "data/clean/regression_results.csv")
write_csv(model_fit_df, "data/clean/model_fit.csv")
```

### Summary of findings and research questions

**Q1: Does park accessibility vary by borough and poverty?** The
preliminary analysis showed substantial variation across boroughs and a
positive correlation between poverty and park accessibility (r = 0.39).
Higher poverty was not associated with lower measured park proximity.

**Q2: Is park accessibility associated with health outcomes?** The
associations differ by outcome. In Model 4, park accessibility was
positively associated with depression, weakly negatively associated with
asthma, and negatively associated with high blood pressure. After adding
borough, the depression association was much weaker, while asthma and
high blood pressure remained negatively associated with park
accessibility.

**Q3: Does accounting for poverty change these associations?** Poverty
adjustment had little influence on the depression coefficient, reversed
the asthma association, and strengthened the negative association with
high blood pressure. Further adjustment for age, density and borough
changed the estimates again. These findings suggest that neighborhood
characteristics may contribute to the observed associations, but do not
establish causal relationships.

Overall, high blood pressure showed the most consistent negative
association with park accessibility. Park proximity alone does not
capture park quality or use, and the observed neighborhood-level
associations cannot establish whether greater park access improves
individual health.

### Limitations

Age composition is summarized by a single age group and does not replace
age standardization. Density and borough capture only some geographic
differences. The analysis remains ecological, cross-sectional and
exploratory, with possible residual confounding and spatial dependence.
