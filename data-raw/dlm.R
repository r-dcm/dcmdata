library(tidyverse)
library(here)
library(glue)

# original data from r-dcm/dlm-dcmdata
dlm_data <- read_csv(
  here("data-raw", "data-files", "dlm-dat.csv"),
  col_types = cols(
    .default = col_character(),
    score = col_integer()
  )
) |>
  select(-linkage_level) |>
  pivot_wider(names_from = "item_id", values_from = "score")
dlm_qmatrix <- read_csv(
  here("data-raw", "data-files", "dlm-dat.csv"),
  col_types = cols(
    .default = col_character(),
    score = col_integer()
  )
) |>
  distinct(item_id, linkage_level) |>
  mutate(
    linkage_level = factor(
      linkage_level,
      levels = c(
        "Initial Precursor",
        "Distal Precursor",
        "Proximal Precursor",
        "Target",
        "Successor"
      ),
      labels = c("ip", "dp", "pp", "tr", "sc")
    ),
    measured = 1L
  ) |>
  pivot_wider(
    names_from = linkage_level,
    names_sort = TRUE,
    values_from = measured,
    values_fill = 0L
  )
dlm_students <- read_csv(
  here("data-raw", "data-files", "dlm-stu.csv"),
  col_types = cols(
    .default = col_character()
  )
) |>
  mutate(
    across(c(gender, race, hispanic, esol), \(x) {
      fct_infreq(x, ordered = FALSE)
    }),
    final_band = factor(
      final_band,
      levels = c("Foundational", "Band 1", "Band 2", "Band 3")
    )
  )

use_data(dlm_data, dlm_qmatrix, dlm_students, overwrite = TRUE)
