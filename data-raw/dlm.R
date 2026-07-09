library(tidyverse)
library(here)
library(fs)

# format original data----------------------------------------------------------
library(ratlas)
library(glue)
library(bit64)
devtools::load_all()

## identify testlets that were operational in 2022 or later -----
all_testlets <- dir_ls(
  paste0(
    "~/Documents/GIT/projects/ATLAS/dlm-scoring-reporting/",
    "02-masterpull/data/Rally/"
  )
) |>
  as_tibble() |>
  separate_wider_regex(
    value,
    patterns = c(
      ".*Operational_Testlets_",
      year = "[0-9]{4}",
      "\\.csv"
    ),
    cols_remove = FALSE
  ) |>
  mutate(year = as.integer(year)) |>
  filter(year >= 2022) |>
  pull(value) |>
  map(\(x) {
    read_csv(x) |>
      filter(is.na(writing_level)) |>
      pull(cb_id) |>
      unique() |>
      as.character()
  }) |>
  list_c()

## read in all data -----
years <- 2018:2026

full_dat <- map(
  years,
  \(x, data_loc, demo_loc) {
    dat <- read_rds(glue("{data_loc}/All_{x}_Rescored.rds")) |>
      as_tibble() |>
      filter(
        testletexternalid %in% all_testlets,
      ) |>
      filter(contentframeworkdetailcode == "M.EE.4.NBT.2") |>
      select(
        id,
        externalid,
        contentframeworkdetailcode,
        essentialelementlinkage,
        contentareaname,
        window,
        score
      ) |>
      distinct() |>
      add_count(id, externalid) |>
      filter(n == 1) |>
      select(-n) |>
      mutate(id = as.character(id), id = paste0(id, "_", x)) |>
      add_count(id, contentframeworkdetailcode, essentialelementlinkage) |>
      filter(n >= 3) |>
      select(-n) |>
      rename(ee = contentframeworkdetailcode, ll = essentialelementlinkage) |>
      add_count(id, externalid) |>
      filter(n == 1) |>
      select(-n) |>
      add_count(id, window) |>
      filter(n >= 3) |>
      select(-n)

    demo <- dir_ls(
      demo_loc,
      regexp = glue("Full_{x}_GRF_[0-9]{{8}}\\.rds")
    ) |>
      read_rds() |>
      as_tibble() |>
      only_if(x <= 2018)(rename)(Kite_Student_Identifier = Studentid) |>
      select(
        id = Kite_Student_Identifier,
        gender = Gender,
        race = Comprehensive_Race,
        ethnicity = Hispanic_Ethnicity,
        ell = ESOL_Participation_Code
      ) |>
      distinct() |>
      mutate(id = as.character(id), id = paste0(id, "_", x))

    left_join(dat, demo, join_by(id), relationship = "many-to-one") |>
      relocate(gender, race, ethnicity, ell, .after = id)
  },
  data_loc = paste0(
    "~/Documents/GIT/projects/ATLAS/dlm-scoring-reporting/",
    "00-data/01-calibration/01-rescore/rescore-objects"
  ),
  demo_loc = "~/Documents/GIT/projects/ATLAS/full-grf"
) |>
  list_rbind()

filtered_dat <- full_dat |>
  semi_join(
    read_rds("~/Desktop/keep-data.rds"),
    by = join_by(id, externalid)
  ) |>
  mutate(
    gender = na_if(gender, ""),
    race = na_if(race, ""),
    race = as.integer(race),
    race = race |>
      recode_values(
        1 ~ "White",
        2 ~ "Black or African American",
        3 ~ NA_character_,
        4 ~ "Asian",
        5 ~ "American Indian or Alaska Native",
        6 ~ "American Indian or Alaska Native",
        7 ~ "Two or more races",
        8 ~ "Native Hawaiian or Pacific Islander",
        10 ~ "Middle Eastern or North African",
        NA ~ NA_character_,
        unmatched = "error"
      ),
    ethnicity = na_if(ethnicity, ""),
    ethnicity = as.integer(ethnicity),
    ethnicity = ethnicity |>
      recode_values(
        0 ~ "Non-Hispanic",
        1 ~ "Hispanic",
        NA ~ NA_character_,
        unmatched = "error"
      ),
    ell = as.integer(ell),
    ell = ell |>
      recode_values(
        0 ~ "Not EL eligible or monitored",
        1 ~ "EL eligible or monitored",
        2 ~ "EL eligible or monitored",
        3 ~ "EL eligible or monitored",
        4 ~ "EL eligible or monitored",
        5 ~ "EL eligible or monitored",
        6 ~ "EL eligible or monitored",
        NA ~ NA_character_,
        unmatched = "error"
      ),
    window = case_when(
      str_detect(window, "_Fall") ~ "Fall",
      str_detect(window, "_Spring") ~ "Spring"
    ),
    window = factor(window, levels = c("Fall", "Spring"))
  ) |>
  nest(item_dat = -c(id, gender, race, ethnicity, ell)) |>
  drop_na(gender, race, ethnicity, ell) |>
  filter(map_int(item_dat, nrow) >= 3) |>
  add_count(gender, race, ethnicity, ell) |>
  filter(n >= 20) |>
  select(-n)


## save csv for posterity -----
set.seed(121389)
students <- filtered_dat |>
  distinct(id) |>
  mutate(new_stu_id = generate_ids(n = n(), characters = 7))
items <- filtered_dat |>
  unnest(item_dat) |>
  distinct(externalid) |>
  mutate(new_item_id = generate_ids(n = n(), characters = 5))

filtered_dat |>
  mutate(rand_row = sample(1:n(), size = n(), replace = FALSE)) |>
  arrange(rand_row) |>
  select(-rand_row) |>
  unnest(item_dat) |>
  left_join(students, join_by(id), relationship = "many-to-one") |>
  left_join(items, join_by(externalid), relationship = "many-to-one") |>
  select(-c(id, externalid)) |>
  rename(id = new_stu_id, externalid = new_item_id) |>
  relocate(id, .before = 1) |>
  relocate(externalid, .before = ee) |>
  mutate(id = as.character(id), id = fct_inorder(id)) |>
  arrange(id, window) |>
  write_csv(here("data-raw", "data-files", "dlm.csv"))

# create data ------------------------------------------------------------------
dlm <- read_csv(here("data-raw", "data-files", "dlm.csv")) |>
  mutate(
    gender = fct_infreq(gender),
    race = fct_infreq(race),
    ethnicity = fct_infreq(ethnicity),
    ell = fct_infreq(ell),
    ll = factor(
      ll,
      levels = c(
        "Initial Precursor",
        "Distal Precursor",
        "Proximal Precursor",
        "Target",
        "Successor"
      ),
      labels = c(
        "initial_precursor",
        "distal_precursor",
        "proximal_precursor",
        "target",
        "successor"
      )
    ),
    window = factor(window, levels = c("Fall", "Spring"))
  )

dlm_data <- dlm |>
  select(student_id = id, window, externalid, score) |>
  distinct()

dlm_qmatrix <- dlm |>
  distinct(item_id = externalid, ll) |>
  mutate(measured = 1L) |>
  pivot_wider(
    names_from = ll,
    names_sort = TRUE,
    values_from = measured,
    values_fill = 0L
  )

dlm_students <- dlm |>
  distinct(student_id = id, gender, race, ethnicity, ell)

use_data(dlm_data, dlm_qmatrix, dlm_students, overwrite = TRUE)
