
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

## Generating data

Use `generate_dcm_data()` to generate data from a model that is
specified with [dcmstan](https://dcmstan.r-dcm.org). For each data set,
parameter values are drawn from the prior distributions in the
specification, and item responses are then generated from those
parameters.

``` r
library(dcmdata)
library(dcmstan)

model_spec <- dcm_specify(
  dtmr_qmatrix,
  identifier = "item",
  measurement_model = lcdm(),
  structural_model = unconstrained(),
  priors = c(
    prior(normal(-1, 0.5), type = "intercept"),
    prior(normal(2, 0.5), type = "maineffect"),
    prior(normal(0, 0.5), type = "interaction")
  )
)

set.seed(1213)
sim <- generate_dcm_data(model_spec, n_respondents = 500, n_datasets = 10)
sim
#> # A tibble: 10 × 5
#>    dataset data                true_profiles true_parameters   true_structural  
#>      <int> <list>              <list>        <list>            <list>           
#>  1       1 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  2       2 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  3       3 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  4       4 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  5       5 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  6       6 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  7       7 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  8       8 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#>  9       9 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
#> 10      10 <tibble [500 × 28]> <tibble>      <tibble [86 × 5]> <tibble [16 × 5]>
```

Each row is a data set, and includes the item responses and the true
values that were used to generate them.

``` r
sim$data[[1]]
#> # A tibble: 500 × 28
#>    resp_id   `1`   `2`   `3`   `4`   `5`   `6`   `7`  `8a`  `8b`  `8c`  `8d`
#>      <int> <int> <int> <int> <int> <int> <int> <int> <int> <int> <int> <int>
#>  1       1     1     0     1     1     1     0     1     0     0     1     0
#>  2       2     0     1     1     0     0     1     0     1     1     1     0
#>  3       3     1     0     1     1     0     0     1     1     1     1     0
#>  4       4     0     0     1     0     1     1     0     0     1     1     0
#>  5       5     0     1     1     1     1     0     0     1     1     1     1
#>  6       6     0     1     1     0     0     0     0     0     1     1     0
#>  7       7     1     0     0     0     1     1     0     0     0     0     0
#>  8       8     0     1     0     1     1     0     1     1     1     1     1
#>  9       9     1     1     0     0     0     0     1     1     0     1     1
#> 10      10     1     0     1     0     1     0     1     0     0     1     0
#> # ℹ 490 more rows
#> # ℹ 16 more variables: `9` <int>, `10a` <int>, `10b` <int>, `10c` <int>,
#> #   `11` <int>, `12` <int>, `13` <int>, `14` <int>, `15a` <int>, `15b` <int>,
#> #   `15c` <int>, `16` <int>, `17` <int>, `18` <int>, `21` <int>, `22` <int>

sim$true_parameters[[1]]
#> # A tibble: 86 × 5
#>    item  type       attributes             coefficient  value
#>    <chr> <chr>      <chr>                  <chr>        <dbl>
#>  1 1     intercept  <NA>                   l1_0        -0.970
#>  2 1     maineffect referent_units         l1_11        1.99 
#>  3 2     intercept  <NA>                   l2_0        -0.583
#>  4 2     maineffect appropriateness        l2_13        2.38 
#>  5 3     intercept  <NA>                   l3_0        -0.445
#>  6 3     maineffect partitioning_iterating l3_12        2.52 
#>  7 4     intercept  <NA>                   l4_0        -0.597
#>  8 4     maineffect referent_units         l4_11        1.97 
#>  9 5     intercept  <NA>                   l5_0        -0.708
#> 10 5     maineffect referent_units         l5_11        2.34 
#> # ℹ 76 more rows
```

------------------------------------------------------------------------

## Contributions and Code of Conduct

Contributions are welcome. To ensure a smooth process, please review the
[Contributing Guide](https://dcmdata.r-dcm.org/CONTRIBUTING.html).
Please note that the dcmdata project is released with a [Contributor
Code of Conduct](https://dcmdata.r-dcm.org/CODE_OF_CONDUCT.html). By
contributing to this project, you agree to abide by its terms.
