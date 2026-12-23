# Adaptive content with evidence-based diagnosis (ACED)

ACED is an assessment for learning system for algebra content that
combined diagnostic assessment with feedback and adaptive item
sequencing. This data set includes responses to the 63 items measuring
geometric sequences, which were collected during an evaluation of the
system (Shute et al., 2008). The items were developed using
evidence-centered design, and the Q-matrix was specified by experts as
part of the assessment design. The data were published by Russell Almond
in the [ACED data repository](https://ecd.ralmond.net/ACED/) and are
reformatted here.

## Usage

``` r
aced_data

aced_qmatrix

aced_mini_qmatrix

aced_students
```

## Format

`aced_data` is a
[tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
containing ACED response data with 213 rows and 64 variables.

- `id`: Respondent identifier.

- `tCommonRatio1a`-`tVisualExtendVerbalRuleModelGeometric2a`:
  Dichotomous item responses to the 63 ACED items. A value of `1`
  indicates a correct response, a value of `0` indicates an incorrect
  response, and `NA` indicates the student did not respond to the item.

`aced_qmatrix` is a
[tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
that identifies which skills are measured by each ACED item. There are
63 items measuring 10 skills. The `aced_qmatrix` therefore has 63 rows
and 11 variables:

- `item`: Item identifier, corresponds to item response columns in
  `aced_data`.

- Attribute columns: 10 columns, one for each skill. Each is a
  dichotomous indicator for whether or not the skill is measured by each
  item. A value of `1` indicates the skill is measured by the item and a
  value of `0` indicates the skill is not measured by the item. See
  Details for a complete list of skills.

`aced_mini_qmatrix` is a
[tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
containing the subset of `aced_qmatrix` that corresponds to the smaller
"MiniACED" model defined in the ACED data repository. There are 30 items
measuring 5 skills. The `aced_mini_qmatrix` therefore has 30 rows and 6
variables:

- `item`: Item identifier, corresponds to item response columns in
  `aced_data`.

- `common_ratio`, `examples`, `extend`, `model`, `table`: Dichotomous
  indicator for whether or not the skill is measured by each item,
  defined as in `aced_qmatrix`.

`aced_students` is a
[tibble](https://tibble.tidyverse.org/reference/tibble-package.html)
containing the experimental condition and external test scores for each
of the students in `aced_data`, with 213 rows and 6 variables.

- `id`: Respondent identifier, corresponds to `id` in `aced_data`.

- `condition`: Experimental condition (`adaptive_elaborated`,
  `adaptive_accuracy`, `linear_elaborated`).

- `sequencing`: How items were sequenced (`adaptive`, `linear`).

- `feedback`: Feedback provided for incorrect responses (`elaborated`,
  `accuracy`).

- `pretest`, `posttest`: Scaled scores on the 25-item pretest and
  posttest. Two students are missing both scores.

## Details

### Skills

The ACED items measure 10 skills related to geometric sequences:

- `common_ratio`: Find the common ratio.

- `distinguish_types`: Distinguish types of sequences.

- `examples`: Work with examples.

- `explicit_rule`: Use explicit rules.

- `extend`: Extend the sequence.

- `model`: Use models.

- `recursive_rule`: Use recursive rules.

- `table`: Use tables.

- `verbal_rule`: Use verbal rules.

- `visual`: Use pictures.

Item names describe the skills measured by the item, followed by the
intended difficulty (`1` = easy, `2` = medium, `3` = hard) and a letter
that distinguishes similar items. The exception is the
`tSolveGeometricProblems` items, which measure `distinguish_types`.

### Study Design

Students completed a pretest, were randomly assigned to a condition for
a one hour session, and then completed a posttest. There were three ACED
conditions, which varied in how items were sequenced (`adaptive` or
`linear`) and the feedback provided after an incorrect response
(`elaborated` explanations or `accuracy` only). Students in a fourth
control condition did not use ACED.

Shute et al. (2008) analyzed 268 students. `aced_data` includes the 213
of those students who used ACED. The remaining 55 students were in the
control condition and have no item responses. The ACED data repository
also contains 22 English language learner (ELL) students. Shute et al.
(2008) removed these students from their analysis because a teacher
assisted them during the posttest, and they are likewise not included
here.

### Considerations for Modeling

- The complete Q-matrix defines 1,024 possible profiles, which is large
  relative to the 213 students. `aced_mini_qmatrix` is a smaller
  alternative with 32 possible profiles.

- The `model`, `table`, `verbal_rule`, and `visual` skills are only
  measured in combination with other skills.

- ACED was designed to support learning during the assessment, so a
  student's proficiency may have changed while they were responding to
  items.

- Missing responses are items that a student skipped or did not reach.
  For students in the adaptive conditions, the order of the items
  depended on their previous responses.

### Conditions of Use

The authors ask that anyone using these data cite one of the ACED
[publications](https://ecd.ralmond.net/ACED/Publications.html),
acknowledge the support of National Science Foundation Grant No. 0313202
for ACED development and data collection, and send a copy of any
resulting paper or presentation to Val Shute and Russell Almond. See the
[ACED data repository](https://ecd.ralmond.net/ACED/Data.html) for
contact information.

## References

Shute, V. J., Hansen, E. G., & Almond, R. G. (2008). You can't fatten a
hog by weighing it–Or can you? Evaluating an assessment for learning
system called ACED. *International Journal of Artificial Intelligence in
Education, 18*(4), 289-316.
[doi:10.3233/IRG-2008-18(4)02](https://doi.org/10.3233/IRG-2008-18%284%2902)

## Examples

``` r
# item responses for the reduced Q-matrix
aced_data[c("id", aced_mini_qmatrix$item)]
#> # A tibble: 213 × 31
#>    id    tCommonRatio1a tCommonRatio1b tCommonRatio2a tCommonRatio2b
#>    <chr>          <int>          <int>          <int>          <int>
#>  1 S241               1              1              1              1
#>  2 S230               1              1              1              1
#>  3 S232               1              1              0              0
#>  4 S233               1              1              1              1
#>  5 S236               0              1              0              0
#>  6 S235               1              1              0              1
#>  7 S240               1              1              1              1
#>  8 S239               1              1              1              1
#>  9 S234               0              0              0              0
#> 10 S231               0              0              1              1
#> # ℹ 203 more rows
#> # ℹ 26 more variables: tCommonRatio3a <int>, tCommonRatio3b <int>,
#> #   tExamplesGeometric1a <int>, tExamplesGeometric1b <int>,
#> #   tExamplesGeometric2a <int>, tExamplesGeometric2b <int>,
#> #   tExamplesGeometric3a <int>, tExamplesGeometric3b <int>,
#> #   tExtendGeometric1a <int>, tExtendGeometric1c <int>,
#> #   tExtendGeometric2a <int>, tExtendGeometric2c <int>, …
```
