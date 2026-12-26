# Taylor Swift album evaluations

This is a simulated data set in which music albums are the respondents.
Each album is evaluated on 21 items that measure three attributes of the
album: songwriting, production, and vocals. The data was simulated from
the loglinear cognitive diagnostic model (LCDM). The album names are
real, but the responses are entirely simulated and do not reflect actual
reviews or evaluations of any album. Reproducible code for generating
the simulated data is available in the [GitHub
repository](https://github.com/r-dcm/dcmdata) for this package.

## Usage

``` r
taylor_data

taylor_qmatrix
```

## Format

`taylor_data` is a
[tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
containing simulated response data with 913 rows and 22 variables.

- `album`: Album name, which serves as the respondent identifier.

- `1`-`21`: Simulated dichotomous item responses to the 21 items.

`taylor_qmatrix` is a
[tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
that identifies which attributes are measured by each item. There are 21
items measuring 3 attributes. The `taylor_qmatrix` correspondingly is
made up of 21 rows and 4 variables.

- `item`: Item identifier, corresponds to `1`-`21` in `taylor_data`.

- `songwriting`, `production`, and `vocals`: Dichotomous indicator for
  whether or not the attribute is measured by each item. A value of `1`
  indicates the attribute is measured by the item and a value of `0`
  indicates the attribute is not measured by the item.

## Details

The attributes correspond to the quality of an album's:

1.  Songwriting

2.  Production

3.  Vocals

After simulating the item responses, album names were assigned to the
respondents. The 16 Taylor Swift albums were assigned to respondents
based on a desired profile and overall ability. Only respondents whose
true profile matched the profile estimated by an LCDM were eligible to
be a Taylor Swift album. All other respondents were randomly assigned
the name of an album by another artist, and their estimated profiles may
differ from their true profiles.

## Examples

``` r
# responses for the Taylor Swift albums
head(taylor_data, n = 16)
#> # A tibble: 16 × 22
#>    album   `1`   `2`   `3`   `4`   `5`   `6`   `7`   `8`   `9`  `10`  `11`
#>    <chr> <int> <int> <int> <int> <int> <int> <int> <int> <int> <int> <int>
#>  1 Tayl…     0     0     0     0     0     0     0     0     0     0     0
#>  2 Fear…     0     0     1     0     0     0     0     0     0     0     1
#>  3 Spea…     0     0     0     1     0     0     0     1     1     1     0
#>  4 Red       0     0     0     0     1     1     1     1     1     1     1
#>  5 1989      0     1     0     0     0     1     1     1     1     0     0
#>  6 repu…     0     1     1     0     1     0     1     1     1     1     0
#>  7 Lover     0     1     0     0     1     1     0     1     1     1     0
#>  8 folk…     1     0     1     1     1     0     1     1     1     1     1
#>  9 ever…     0     1     0     1     1     1     1     0     0     0     1
#> 10 Fear…     1     0     0     0     0     1     1     1     1     0     0
#> 11 Red …     1     1     1     1     1     1     1     1     1     1     1
#> 12 Midn…     1     1     1     0     1     0     0     1     1     1     1
#> 13 Spea…     1     0     1     1     1     0     0     1     0     1     1
#> 14 1989…     0     1     0     1     1     1     1     0     1     1     1
#> 15 THE …     1     1     1     1     1     0     1     1     0     1     1
#> 16 The …     0     1     0     0     1     1     1     1     1     0     1
#> # ℹ 10 more variables: `12` <int>, `13` <int>, `14` <int>, `15` <int>,
#> #   `16` <int>, `17` <int>, `18` <int>, `19` <int>, `20` <int>,
#> #   `21` <int>
```
