
<!-- README.md is generated from README.Rmd. Please edit that file -->

# dcmdata <a href="https://dcmdata.r-dcm.org"><img src="man/figures/logo.png" align="right" height="138" alt="dcmdata website" /></a>

<!-- badges: start -->

[![Project Status: Active – The project has reached a stable, usable
state and is being actively
developed.](https://www.repostatus.org/badges/latest/active.svg)](https://www.repostatus.org/#active)
[![lifecycle](https://img.shields.io/badge/lifecycle-stable-brightgreen.svg)](https://lifecycle.r-lib.org/articles/stages.html)
[![R package
version](https://www.r-pkg.org/badges/version/dcmdata)](https://cran.r-project.org/package=dcmdata)
[![Package
downloads](https://cranlogs.r-pkg.org/badges/grand-total/dcmdata)](https://cran.r-project.org/package=dcmdata)</br>
[![R-CMD-check](https://github.com/r-dcm/dcmdata/actions/workflows/R-CMD-check.yaml/badge.svg)](https://github.com/r-dcm/dcmdata/actions/workflows/R-CMD-check.yaml)
[![Codecov test
coverage](https://codecov.io/gh/r-dcm/dcmdata/branch/main/graph/badge.svg)](https://app.codecov.io/gh/r-dcm/dcmdata?branch=main)
[![GitHub
pages](https://github.com/r-dcm/dcmdata/actions/workflows/pkgdown.yaml/badge.svg)](https://github.com/r-dcm/dcmdata/actions/workflows/pkgdown.yaml)</br>
[![Signed
by](https://img.shields.io/badge/Keybase-Verified-brightgreen.svg)](https://keybase.io/wjakethompson)
![License](https://img.shields.io/badge/License-MIT-blue.svg)
<!-- badges: end -->

The goal of dcmdata is to provide easy access to data sets for use with
diagnostic classification models. dcmdata can also generate new data
sets from a model specification, for example, to use in a simulation
study.

## Installation

You can install the released version of dcmdata from
[CRAN](https://cran.r-project.org/) with:

``` r
install.packages("dcmdata")
```

And the development version from [GitHub](https://github.com/) with:

``` r
# install.packages("pak")
pak::pak("r-dcm/dcmdata")
```

## About the data

dcmdata contains both real and simulated data sets for educational and
psychological assessment. For more information on each data set, see the
linked reference pages.

### Real data sets

- [ACED](https://dcmdata.r-dcm.org/reference/aced.html): Assessment data
  on geometric sequences from the Adaptive Content with Evidence-Based
  Diagnosis system, as described in [Shute et
  al. (2008)](https://doi.org/10.3233/IRG-2008-18%284%2902).
- [DLM](https://dcmdata.r-dcm.org/reference/dlm.html): Assessment data
  from the Dynamic Learning Maps alternate assessment, as described in
  [Thompson and Nash (2022)](https://doi.org/10.3389/feduc.2021.714736).
- [ECPE](https://dcmdata.r-dcm.org/reference/ecpe.html): Assessment data
  from the Examination for the Certificate of Proficiency in English, as
  described in [Templin and Hoffman
  (2013)](https://doi.org/10.1111/emip.12010).
- [Fraction](https://dcmdata.r-dcm.org/reference/fraction.html): The
  fraction subtraction data described by [Tatsuoka
  (2002)](https://doi.org/10.1111/1467-9876.00272).
- [MCMI](https://dcmdata.r-dcm.org/reference/mcmi.html): Psychological
  assessment data from the Millon Clinical Multiaxial Inventory-III, as
  described in [Rossi et
  al. (2010)](https://doi.org/10.1521/pedi.2010.24.1.128).
- [MDM](https://dcmdata.r-dcm.org/reference/mdm.html): A short integer
  multiplication assessment, as described in [MacReady and Dayton
  (1977)](https://doi.org/10.2307/1164802).
- [PIE](https://dcmdata.r-dcm.org/reference/pie.html): Assessment data
  from the Pathways for Instructionally Embedded Assessment data, as
  described by [ATLAS
  (2025)](https://pie.atlas4learning.org/sites/default/files/documents/resources/PIE_Pilot_Study_Design_and_Administration_Evidence.pdf).
- [ROAR-PA](https://dcmdata.r-dcm.org/reference/roarpa.html): Data from
  the Rapid Online Assessment of Reading and Phonological Awareness, as
  described by [Gijbels et
  al. (2024)](https://doi.org/10.1038/s41598-024-60834-9).
- [TIMSS-03](https://dcmdata.r-dcm.org/reference/timss03.html): Data
  from the 2003 grade 8 Trends in International Mathematics and Science
  Study, as describe by [Skaggs et
  al. (2016)](https://doi.org/10.1080/15305058.2016.1145683).
- [TIMSS-07](https://dcmdata.r-dcm.org/reference/timss07.html): Data
  from the 2007 grade 4 Trends in International Mathematics and Science
  Study, as describe by [Park et
  al. (2011)](https://doi.org/10.1080/15305058.2010.534571).

### Simulated data sets

- [DTMR](https://dcmdata.r-dcm.org/reference/dtmr.html): A data set
  based on the Diagnostic Teachers’ Multiplicative Reasoning assessment,
  described in [Bradshaw et
  al. (2014)](https://doi.org/10.1111/emip.12020).
- [Taylor](https://dcmdata.r-dcm.org/reference/taylor.html): A data set
  of simulated evaluations of the songwriting, production, and vocals on
  Taylor Swift albums and albums by other artists.

## Generating data

Use `generate_qmatrix()` to generate a Q-matrix that meets the needs of
your simulation. For example, we can generate a Q-matrix where each
attribute is measured by 2 single-attribute items, and is the target of
3 items that have a .8 probability of measuring 2 attributes and a .2
probability of measuring 3 attributes.

``` r
library(dcmdata)

set.seed(1213)
qmatrix <- generate_qmatrix(
  n_items = 15,
  n_attributes = 3,
  n_single = 2,
  prob_attributes = c(0, 0.8, 0.2)
)
qmatrix
#> # A tibble: 15 × 4
#>    item     att1  att2  att3
#>    <chr>   <int> <int> <int>
#>  1 item_1      1     0     0
#>  2 item_2      1     0     0
#>  3 item_3      0     1     0
#>  4 item_4      0     1     0
#>  5 item_5      0     0     1
#>  6 item_6      0     0     1
#>  7 item_7      1     0     1
#>  8 item_8      1     1     1
#>  9 item_9      1     0     1
#> 10 item_10     1     1     1
#> 11 item_11     1     1     0
#> 12 item_12     1     1     0
#> 13 item_13     1     0     1
#> 14 item_14     1     0     1
#> 15 item_15     1     1     1
```

Then, use `generate_dcm_data()` to generate data from a model that is
specified with [dcmstan](https://dcmstan.r-dcm.org). For each data set,
parameter values are drawn from the prior distributions in the
specification, and item responses are then generated from those
parameters.

``` r
library(dcmstan)

model_spec <- dcm_specify(
  qmatrix,
  identifier = "item",
  measurement_model = lcdm(),
  structural_model = unconstrained(),
  priors = c(
    prior(normal(-1, 0.5), type = "intercept"),
    prior(normal(2, 0.5), type = "maineffect"),
    prior(normal(0, 0.5), type = "interaction")
  )
)

sim <- generate_dcm_data(model_spec, n_respondents = 500, n_datasets = 10)
sim
#> # A tibble: 10 × 5
#>    dataset data                true_profiles true_parameters   true_structural 
#>      <int> <list>              <list>        <list>            <list>          
#>  1       1 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  2       2 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  3       3 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  4       4 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  5       5 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  6       6 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  7       7 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  8       8 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#>  9       9 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
#> 10      10 <tibble [500 × 16]> <tibble>      <tibble [68 × 5]> <tibble [8 × 4]>
```

Each row is a data set, and includes the item responses and the true
values that were used to generate them.

``` r
sim$data[[1]]
#> # A tibble: 500 × 16
#>    resp_id item_1 item_2 item_3 item_4 item_5 item_6 item_7 item_8 item_9
#>      <int>  <int>  <int>  <int>  <int>  <int>  <int>  <int>  <int>  <int>
#>  1       1      1      0      1      0      0      1      0      1      1
#>  2       2      1      0      0      1      1      0      1      1      1
#>  3       3      1      1      1      0      0      1      1      1      0
#>  4       4      1      0      0      1      0      0      0      1      0
#>  5       5      1      0      0      0      1      0      1      1      1
#>  6       6      0      1      0      0      0      0      1      1      0
#>  7       7      1      1      0      0      1      1      0      1      1
#>  8       8      0      0      1      1      1      1      1      1      0
#>  9       9      1      1      1      0      0      1      1      0      1
#> 10      10      1      0      0      1      0      1      0      0      1
#> # ℹ 490 more rows
#> # ℹ 6 more variables: item_10 <int>, item_11 <int>, item_12 <int>,
#> #   item_13 <int>, item_14 <int>, item_15 <int>

sim$true_parameters[[1]]
#> # A tibble: 68 × 5
#>    item   type       attributes coefficient  value
#>    <chr>  <chr>      <chr>      <chr>        <dbl>
#>  1 item_1 intercept  <NA>       l1_0        -0.208
#>  2 item_1 maineffect att1       l1_11        1.80 
#>  3 item_2 intercept  <NA>       l2_0        -0.903
#>  4 item_2 maineffect att1       l2_11        1.21 
#>  5 item_3 intercept  <NA>       l3_0        -1.59 
#>  6 item_3 maineffect att2       l3_12        1.63 
#>  7 item_4 intercept  <NA>       l4_0        -1.11 
#>  8 item_4 maineffect att2       l4_12        2.14 
#>  9 item_5 intercept  <NA>       l5_0        -1.69 
#> 10 item_5 maineffect att3       l5_13        2.18 
#> # ℹ 58 more rows
```

------------------------------------------------------------------------

## Contributions and Code of Conduct

Contributions are welcome. To ensure a smooth process, please review the
[Contributing Guide](https://dcmdata.r-dcm.org/CONTRIBUTING.html).
Please note that the dcmdata project is released with a [Contributor
Code of Conduct](https://dcmdata.r-dcm.org/CODE_OF_CONDUCT.html). By
contributing to this project, you agree to abide by its terms.
