library(tidyverse)
library(here)

# original data from https://github.com/ralmond/ACEDdata (CC0)
# commit 9db81575868f75154f49bc87840658acbe89207f
#   * aced-items.csv: data/allItems.csv, without `AltID` and `Condition`
#   * aced-qmatrix.csv: data/Qmatrix.csv, with items from data/taskNames.csv
#   * aced-mini-items.csv: `Task` from data/MiniTask2EM.csv
#   * aced-students.csv: condition and scaled pretest and posttest scores from
#     data/prepost.csv, for students with item responses. Demographic variables
#     and identifiers that encode the classroom were intentionally excluded.
# The 17 students with item responses and `Level_Code == "ELL"` in
# data/prepost.csv were removed from aced-items.csv and aced-students.csv, to
# match the sample analyzed by Shute et al. (2008).

aced_data <- read_csv(
  here("data-raw", "data-files", "aced-items.csv"),
  col_types = cols(.default = col_integer(), SubjID = col_character())
) |>
  rename(id = SubjID)

aced_qmatrix <- read_csv(
  here("data-raw", "data-files", "aced-qmatrix.csv"),
  col_types = cols(.default = col_integer(), item = col_character())
) |>
  rename(
    common_ratio = commonRatio,
    distinguish_types = distinguishTypes,
    examples = examplesGeometric,
    explicit_rule = explicitGeometric,
    extend = extendGeometric,
    model = modelGeometric,
    recursive_rule = recursiveRuleGeometric,
    table = tableGeometric,
    verbal_rule = verbalGeometric,
    visual = visualGeometric
  )

mini_items <- read_csv(
  here("data-raw", "data-files", "aced-mini-items.csv"),
  col_types = cols(item = col_character())
)
aced_mini_qmatrix <- aced_qmatrix |>
  semi_join(mini_items, join_by(item)) |>
  select(item, where(\(x) is.integer(x) && any(x == 1L)))

aced_students <- read_csv(
  here("data-raw", "data-files", "aced-students.csv"),
  col_types = cols(
    .default = col_character(),
    pre_scaled = col_integer(),
    post_scaled = col_integer()
  )
) |>
  mutate(
    condition = factor(
      Cond_code,
      levels = c("adaptive_full", "adaptive_acc", "linear_full"),
      labels = c(
        "adaptive_elaborated",
        "adaptive_accuracy",
        "linear_elaborated"
      )
    ),
    sequencing = factor(
      Sequencing,
      levels = c("Adaptive", "Linear"),
      labels = c("adaptive", "linear")
    ),
    feedback = factor(
      Feedback,
      levels = c("Full", "Accuracy"),
      labels = c("elaborated", "accuracy")
    )
  ) |>
  select(
    id = SubjID,
    condition,
    sequencing,
    feedback,
    pretest = pre_scaled,
    posttest = post_scaled
  )

# remove readr attributes (column specification and problems)
aced_data <- aced_data[]
aced_qmatrix <- aced_qmatrix[]
aced_mini_qmatrix <- aced_mini_qmatrix[]
aced_students <- aced_students[]

use_data(
  aced_data,
  aced_qmatrix,
  aced_mini_qmatrix,
  aced_students,
  overwrite = TRUE
)
