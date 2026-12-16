# Generate a Q-matrix

Generate a Q-matrix that defines which attributes are measured by each
item. The number of attributes measured by each item and the number of
items measuring each attribute can both be controlled, for example, to
define the conditions of a simulation study.

## Usage

``` r
generate_qmatrix(
  n_items,
  n_attributes,
  n_single = 1,
  min_items = 1,
  max_attributes = NULL,
  prob_attributes = NULL
)
```

## Arguments

- n_items:

  The total number of items.

- n_attributes:

  The number of attributes.

- n_single:

  The number of single-attribute items for each attribute. Every
  attribute is guaranteed to have at least this many items that measure
  only that attribute.

- min_items:

  The minimum number of items measuring each attribute. This includes
  both single-attribute items and items that measure the attribute along
  with other attributes.

- max_attributes:

  The maximum number of attributes measured by an item. The default is
  the length of `prob_attributes`. If `prob_attributes` is also not
  specified, items measure up to 2 attributes.

- prob_attributes:

  A vector of probabilities for the number of attributes measured by
  each of the remaining items (i.e., the items that are not included in
  `n_single`). The first value is the probability of measuring 1
  attribute, the second value is the probability of measuring 2
  attributes, and so on. The probabilities must sum to 1. The default is
  an equal probability for 1 to `max_attributes` attributes.

## Value

A [tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
with one row per item. The item identifier is in `item`, and there is
one column for each attribute (`att1`, `att2`, etc.). Values are 1 if
the item measures the attribute and 0 otherwise. The single-attribute
items from `n_single` are first, followed by the remaining items in
order of their target attribute.

## Details

The Q-matrix is generated in two parts. First, `n_single` items are
created for each attribute. Each of the remaining items is then assigned
a target attribute, with the items divided as evenly as possible across
the attributes. The number of attributes measured by each of these items
is drawn using `prob_attributes`, and any attributes in addition to the
target are chosen at random.

The remaining items can also measure a single attribute. To have exactly
`n_single` single-attribute items for each attribute, use a probability
of 0 for the first value of `prob_attributes`.

If an attribute is measured by fewer than `min_items` items, the
remaining items are randomly redrawn until the minimum is met. When
`min_items` is high, this means that items may measure more attributes
than would be expected from `prob_attributes`.

Results can be reproduced by calling
[`set.seed()`](https://rdrr.io/r/base/Random.html) before generating a
Q-matrix.

## See also

[`generate_dcm_data()`](https://dcmdata.r-dcm.org/dev/reference/generate_dcm_data.md)
to generate item responses.

## Examples

``` r
generate_qmatrix(n_items = 10, n_attributes = 3)
#> # A tibble: 10 × 4
#>    item     att1  att2  att3
#>    <chr>   <int> <int> <int>
#>  1 item_1      1     0     0
#>  2 item_2      0     1     0
#>  3 item_3      0     0     1
#>  4 item_4      1     0     0
#>  5 item_5      1     0     1
#>  6 item_6      1     0     0
#>  7 item_7      0     1     0
#>  8 item_8      0     1     0
#>  9 item_9      0     0     1
#> 10 item_10     0     0     1

# Each attribute is measured by 2 single-attribute items, and is the target
# of 3 items that have a .8 probability of measuring 2 attributes and a .2
# probability of measuring 3 attributes
generate_qmatrix(
  n_items = 15,
  n_attributes = 3,
  n_single = 2,
  prob_attributes = c(0, 0.8, 0.2)
)
#> # A tibble: 15 × 4
#>    item     att1  att2  att3
#>    <chr>   <int> <int> <int>
#>  1 item_1      1     0     0
#>  2 item_2      1     0     0
#>  3 item_3      0     1     0
#>  4 item_4      0     1     0
#>  5 item_5      0     0     1
#>  6 item_6      0     0     1
#>  7 item_7      1     1     1
#>  8 item_8      1     0     1
#>  9 item_9      1     1     0
#> 10 item_10     0     1     1
#> 11 item_11     0     1     1
#> 12 item_12     1     1     0
#> 13 item_13     1     1     1
#> 14 item_14     1     0     1
#> 15 item_15     0     1     1

# Each attribute is measured by at least 8 items
generate_qmatrix(
  n_items = 20,
  n_attributes = 4,
  min_items = 8,
  max_attributes = 3
)
#> # A tibble: 20 × 5
#>    item     att1  att2  att3  att4
#>    <chr>   <int> <int> <int> <int>
#>  1 item_1      1     0     0     0
#>  2 item_2      0     1     0     0
#>  3 item_3      0     0     1     0
#>  4 item_4      0     0     0     1
#>  5 item_5      1     0     0     0
#>  6 item_6      1     0     1     1
#>  7 item_7      1     1     1     0
#>  8 item_8      1     0     0     0
#>  9 item_9      0     1     0     0
#> 10 item_10     1     1     0     0
#> 11 item_11     0     1     1     1
#> 12 item_12     0     1     0     1
#> 13 item_13     1     1     1     0
#> 14 item_14     1     1     1     0
#> 15 item_15     0     0     1     1
#> 16 item_16     1     0     1     0
#> 17 item_17     0     0     0     1
#> 18 item_18     1     0     1     1
#> 19 item_19     0     0     1     1
#> 20 item_20     0     0     1     1
```
