# Generate data from a diagnostic classification model

Generate simulated data sets from a model specification. For each data
set, parameter values are drawn from the prior distributions in the
specification, and item responses are then generated from those
parameters. The true parameter values and attribute profiles are
returned with the data, so that they can be compared to model estimates
(e.g., in a simulation study).

## Usage

``` r
generate_dcm_data(dcm_spec, n_respondents, n_datasets = 1)
```

## Arguments

- dcm_spec:

  A model specification created with
  [`dcmstan::dcm_specify()`](https://dcmstan.r-dcm.org/reference/dcm_specify.html).

- n_respondents:

  The number of respondents in each data set.

- n_datasets:

  The number of data sets to generate.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
with one row per data set and 5 columns.

- `dataset`: The data set number.

- `data`: A tibble with the item responses. There is one row per
  respondent, with the respondent identifier in `resp_id` and one column
  for each item.

- `true_profiles`: A tibble with the attributes mastered by each
  respondent. There is one row per respondent, with the respondent
  identifier in `resp_id` and one column for each attribute.

- `true_parameters`: A tibble with the value of each parameter. The
  parameters are labeled as in
  [`dcmstan::get_parameters()`](https://dcmstan.r-dcm.org/reference/get_parameters.html),
  except that `Vc` has one row per class (e.g., `Vc[1]`). The item
  identifier is named as in the Q-matrix, or `item_id` if there is no
  identifier.

- `true_structural`: A tibble with the proportion of respondents
  expected in each class. There is one row per class, with one column
  for each attribute and the proportion in `class_probability`.

## Details

Each data set uses a new set of parameter values and a new sample of
respondents. Results can be reproduced by calling
[`set.seed()`](https://rdrr.io/r/base/Random.html) before generating
data.

The default priors in dcmstan are intended for estimating a model, and
allow for a wide range of parameter values. For a simulation study,
consider using
[`dcmstan::prior()`](https://dcmstan.r-dcm.org/reference/prior.html) to
define priors that represent the conditions you are interested in.

### Supported priors

Prior distributions use the 'Stan' parameterization. The supported
distributions are `normal`, `lognormal`, `student_t`, `cauchy`,
`logistic`, `double_exponential`, `uniform`, `beta`, `beta_proportion`,
`gamma`, `inv_gamma`, `exponential`, `chi_square`, and `weibull`. For
models that directly estimate the proportion of respondents in each
class (i.e.,
[`dcmstan::unconstrained()`](https://dcmstan.r-dcm.org/reference/structural-model.html)
and
[`dcmstan::hdcm()`](https://dcmstan.r-dcm.org/reference/structural-model.html)),
the prior for the `Vc` parameter must be a `dirichlet` distribution.

### Parameter constraints

Parameters follow the same constraints that are used when estimating the
model with 'Stan'. For example, slipping and guessing parameters are
always between 0 and 1, and main effects are always positive. In the
LCDM and Bayesian network models, interactions can be negative, but
mastering an additional attribute can't decrease the log-odds. These
constraints apply to the main effects and interactions together, so
values for parameters in an interaction may have a slightly different
distribution than the specified prior. For example, main effects tend to
be larger for items that also have an interaction.

Finding values that meet the constraints is more difficult for
interactions that include many attributes. If values can't be found, try
using different priors or limiting the interactions (e.g.,
`lcdm(max_interaction = 2)`).

## See also

[`generate_qmatrix()`](https://dcmdata.r-dcm.org/dev/reference/generate_qmatrix.md)
to generate a Q-matrix for the specification.

## Examples

``` r
qmatrix <- data.frame(
  item = paste0("item_", 1:6),
  addition = c(1, 1, 0, 0, 1, 1),
  fractions = c(0, 0, 1, 1, 1, 1)
)

model_spec <- dcmstan::dcm_specify(
  qmatrix,
  identifier = "item",
  measurement_model = dcmstan::dina(),
  structural_model = dcmstan::unconstrained(),
  priors = dcmstan::prior(beta(5, 45), type = "slip")
)

sim <- generate_dcm_data(model_spec, n_respondents = 100, n_datasets = 2)
sim
#> # A tibble: 2 × 5
#>   dataset data               true_profiles true_parameters true_structural
#>     <int> <list>             <list>        <list>          <list>         
#> 1       1 <tibble [100 × 7]> <tibble>      <tibble>        <tibble>       
#> 2       2 <tibble [100 × 7]> <tibble>      <tibble>        <tibble>       

# responses and true parameter values for the first data set
sim$data[[1]]
#> # A tibble: 100 × 7
#>    resp_id item_1 item_2 item_3 item_4 item_5 item_6
#>      <int>  <int>  <int>  <int>  <int>  <int>  <int>
#>  1       1      0      0      0      0      0      0
#>  2       2      0      0      1      0      0      0
#>  3       3      0      0      1      0      0      0
#>  4       4      1      1      1      1      1      1
#>  5       5      0      0      0      0      0      0
#>  6       6      1      1      1      1      1      1
#>  7       7      0      0      0      1      0      0
#>  8       8      0      0      0      0      0      0
#>  9       9      0      1      1      1      1      1
#> 10      10      0      0      0      0      0      0
#> # ℹ 90 more rows
sim$true_parameters[[1]]
#> # A tibble: 16 × 5
#>    item   type       attributes coefficient  value
#>    <chr>  <chr>      <chr>      <chr>        <dbl>
#>  1 item_1 slip       NA         slip[1]     0.0473
#>  2 item_1 guess      NA         guess[1]    0.177 
#>  3 item_2 slip       NA         slip[2]     0.0249
#>  4 item_2 guess      NA         guess[2]    0.159 
#>  5 item_3 slip       NA         slip[3]     0.123 
#>  6 item_3 guess      NA         guess[3]    0.246 
#>  7 item_4 slip       NA         slip[4]     0.0370
#>  8 item_4 guess      NA         guess[4]    0.143 
#>  9 item_5 slip       NA         slip[5]     0.0849
#> 10 item_5 guess      NA         guess[5]    0.141 
#> 11 item_6 slip       NA         slip[6]     0.0734
#> 12 item_6 guess      NA         guess[6]    0.204 
#> 13 NA     structural NA         Vc[1]       0.646 
#> 14 NA     structural NA         Vc[2]       0.126 
#> 15 NA     structural NA         Vc[3]       0.0123
#> 16 NA     structural NA         Vc[4]       0.216 
```
