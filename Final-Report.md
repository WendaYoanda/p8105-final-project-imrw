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
public API or GitHub repository. A file is downloaded only if it is
missing, so knitting with the files already in the repo does not touch
`data/raw/`. The Health Data Portal files are pinned to a fixed commit
of its GitHub repository. We automated data collection to improve
reproducibility, preserve raw data, and ensure consistent data versions.
AI assistance is documented at the end of this report.

The CDC request keeps only the five NYC counties: Bronx (36005), Kings
(36047), New York (36061), Queens (36081) and Richmond (36085). We
record each raw file’s size and MD5 checksum so that anyone re-running
this document can confirm they have identical inputs.

**Table 3. Original raw files and checksums.**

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

### Measure definitions

These definitions are read directly from the portal’s metadata file.

**Table 4. EHDP measure definitions.**

| indicator | measure_id | how_calculated |
|:---|---:|:---|
| Neighborhood poverty | 221 | Estimated number of people for whom poverty status is determined, whose annual income falls below 100% of the federal poverty level, divided by the number of people for whom poverty status is determined; expressed as percent. |
| Walking distance to a park | 1224 | A map of “walk-to-a-park service areas” from the NYC Parks Department was overlayed onto a map of 2017 population estimates by census tract to calculate the percentage of the population that potentially live within the service area. These percentages were aggregated up to a neighborhood level. |

## Clean and integrate original data

### Residential NTAs

**Table 5. NTAs by geographic type.**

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

The portal reports park access and poverty for exactly the 197 NTAs that
NYC Planning labels residential, with no missing values.

As a cross-check on the ID conversion, the portal’s neighborhood names
should agree with NYC Planning’s:

**Table 6. Neighborhood identifier and name validation.**

| n_nta | n_name_mismatch | n_borough_mismatch |
|------:|----------------:|-------------------:|
|   197 |               0 |                  0 |

### CDC PLACES tract estimates

Tract GEOIDs are read as text so that leading digits are never lost.

**Table 7. PLACES census tract coverage by county.**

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

### Tracts missing from PLACES

**Table 8. PLACES coverage by NTA type.**

| nta_group | n_tracts | n_not_in_places | n_nta_affected |
|:---|---:|---:|---:|
| Residential NTA | 2255 | 34 | 27 |
| Special NTA (park, airport, cemetery, …) | 72 | 62 | 55 |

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

The cleaned dataset has 197 rows (one per residential NTA) and 14
columns, with no missing values. The checks in this section stop the
document from knitting if any of these conditions fail.

### Export clean data

**Table 9. Exported original analytical files.**

| File in `data/clean/` | Contents |
|:---|:---|
| `nta_analysis.csv` | One row per residential NTA: park access, poverty, three health outcomes, adult population, tract counts. All percentages are on a 0–100 scale. |
| `nta_analysis.rds` | The same table, with factor levels kept in order (for example, poverty groups from Low to Very high). **Use this file for analysis.** |
| `tract_coverage_audit.csv` | One row per crosswalk tract, with its NTA and whether it appears in PLACES. |
| `source_manifest.csv` | URL, file size and MD5 checksum for each raw file. |

Reading `nta_analysis.csv` back in turns the factors into text, and
`poverty_group` then sorts alphabetically. The RDS file preserves these
factor levels. This integrated report continues using the in-memory
dataset.

# Exploratory Analysis

## Descriptive summary

In these summaries each NTA counts equally (they are not weighted by
population).

**Table 10. Descriptive statistics of neighborhood characteristics.**

| Measure (%) | Number of NTAs | Mean | SD | Median | 25th percentile | 75th percentile | Minimum | Maximum |
|:---|---:|---:|---:|---:|---:|---:|---:|---:|
| Park access | 197 | 84.2 | 16.7 | 89.6 | 74.5 | 98.9 | 24.6 | 100.0 |
| Poverty | 197 | 17.0 | 9.2 | 14.5 | 9.8 | 23.3 | 4.0 | 45.8 |
| Depression | 197 | 16.2 | 2.1 | 16.3 | 14.8 | 17.4 | 11.2 | 24.1 |
| Current asthma | 197 | 10.2 | 1.5 | 9.9 | 9.1 | 11.4 | 7.4 | 14.0 |
| High blood pressure | 197 | 30.6 | 5.6 | 31.0 | 27.8 | 34.4 | 16.0 | 42.7 |

<img src="Final-Report_files/figure-gfm/distribution_plot-1.png" alt="" width="100%" />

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

| Pearson correlation (r) |
|------------------------:|
|                    0.39 |

<img src="Final-Report_files/figure-gfm/park_poverty_scatter-1.png" alt="" width="100%" />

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

### Association between park access and health outcomes

Each point represents one NTA, and the black line represents an
unadjusted linear fit across all boroughs. The outcome panels use
different vertical scales.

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

<img src="Final-Report_files/figure-gfm/stratified_scatter-1.png" alt="" width="100%" />

The fitted relationships vary across poverty groups. These differences
may reflect confounding, effect modification, or differences in the
distribution of park accessibility. Stratified plots alone cannot
distinguish between these explanations.

### Variation in park accessibility within poverty groups

**Table 18. Variation in park accessibility within neighborhood poverty
groups.**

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
