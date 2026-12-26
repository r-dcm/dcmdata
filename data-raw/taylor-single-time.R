library(tidyverse)
library(dplyr)
library(purrr)
library(stringr)
library(modelr)
library(measr)
library(mirt)
library(taylor)
library(here)
library(fs)

attributes <- 3
items_per_att <- 7
single_att_items <- 2
sample_size <- 913

set.seed(121389)

# Functions --------------------------------------------------------------------
logit <- function(x) log(x / (1 - x))
inv_logit <- function(x) exp(x) / (1 + exp(x))

# choose the respondent closest to each target theta, without assigning the same
# respondent to multiple albums. Targets are filled from lowest to highest so
# that albums with the same profile keep their relative order.
select_respondents <- function(resp, target) {
  selected <- vector("list", length(target))
  used <- integer()
  for (i in order(target)) {
    selected[[i]] <- resp[[i]] |>
      filter(!.data$resp_id %in% used) |>
      slice_min(
        order_by = abs(.data$theta - target[i]),
        n = 1,
        with_ties = FALSE
      )
    used <- c(used, selected[[i]]$resp_id)
  }
  selected
}

# Generate Q-matrix ------------------------------------------------------------
possible_items <- create_profiles(attributes) |>
  rowwise() |>
  filter(between(sum(c_across(everything())), 1, 2)) |>
  ungroup()

qmatrix <- map(
  paste0("att", seq_len(attributes)),
  \(x, items, s_wt = 0.3, total, single) {
    bind_rows(
      items |>
        rowwise() |>
        filter(!!sym(x) == 1, sum(c_across(everything())) == 1) |>
        ungroup() |>
        slice_sample(n = single_att_items, replace = TRUE),
      items |>
        rowwise() |>
        filter(!!sym(x) == 1) |>
        ungroup() |>
        mutate(weight = c(s_wt, rep((1 - s_wt) / (n() - 1), n() - 1))) |>
        slice_sample(
          n = (items_per_att - single_att_items),
          weight_by = weight,
          replace = TRUE
        ) |>
        select(-weight)
    )
  },
  items = possible_items,
  total = items_per_att,
  single = single_att_items
) |>
  list_rbind() |>
  slice_sample(n = (items_per_att * attributes), replace = FALSE)

# Generate item parameters -----------------------------------------------------
all_params <- qmatrix |>
  model_matrix(~ .^2) |>
  rowid_to_column(var = "item_id") |>
  pivot_longer(cols = -item_id, names_to = "parameter", values_to = "needed") |>
  filter(needed == 1)

intercepts <- all_params |>
  filter(parameter == "(Intercept)") |>
  mutate(prob = runif(n = n(), min = 0.05, max = 0.45), value = logit(prob))

maineffects <- all_params |>
  filter(parameter != "(Intercept)", !str_detect(parameter, ":")) |>
  add_count(item_id, name = "num_att") |>
  left_join(select(intercepts, item_id, prob, value), by = join_by(item_id)) |>
  rename(int_prob = prob, int_value = value) |>
  mutate(
    prob = map2_dbl(num_att, int_prob, \(att, prob) {
      cur_min <- ifelse(att == 1, max(prob, 0.60), max(prob, 0.2))
      cur_max <- ifelse(att == 1, 0.95, .7)
      runif(1, cur_min, cur_max)
    }),
    value = logit(prob) - int_value
  ) |>
  select(-c(num_att:int_value))

interactions <- all_params |>
  filter(str_detect(parameter, ":")) |>
  left_join(select(intercepts, item_id, value), by = join_by(item_id)) |>
  rename(int_value = value) |>
  left_join(select(maineffects, item_id, prob, value), by = join_by(item_id)) |>
  rename(mef_prob = prob, mef_value = value) |>
  nest(params = c(int_value, mef_prob, mef_value)) |>
  mutate(
    ints = map(params, \(x) {
      int_prob <- runif(n = 1, min = max(max(x$mef_prob, 0.6)), max = 0.95)
      tibble(
        prob = int_prob,
        value = logit(int_prob) - unique(x$int_value) - sum(x$mef_value)
      )
    })
  ) |>
  select(-params) |>
  unnest(ints)

item_params <- bind_rows(intercepts, maineffects, interactions) |>
  select(-prob, -needed) |>
  arrange(item_id)

# Generate profiles ------------------------------------------------------------
true_profiles <- create_profiles(attributes) |>
  slice_sample(n = sample_size, replace = TRUE) |>
  rowid_to_column(var = "resp_id")

# Generate data ----------------------------------------------------------------
prof_profiles <- true_profiles |>
  select(-resp_id) |>
  model_matrix(~ .^2) |>
  rowid_to_column(var = "resp_id")

example_dat <- expand_grid(
  resp_id = seq_len(nrow(true_profiles)),
  item_id = seq_len(nrow(qmatrix))
) |>
  left_join(prof_profiles, by = join_by(resp_id)) |>
  pivot_longer(
    -c(resp_id, item_id),
    names_to = "parameter",
    values_to = "proficient"
  ) |>
  left_join(item_params, by = join_by(item_id, parameter)) |>
  mutate(final_value = value * proficient) |>
  summarize(
    log_odds = sum(final_value, na.rm = TRUE),
    .by = c(resp_id, item_id)
  ) |>
  mutate(
    prob = inv_logit(log_odds),
    rand = runif(n = n()),
    score = case_when(rand < prob ~ 1L, rand >= prob ~ 0L)
  ) |>
  select(resp_id, item_id, score) |>
  pivot_wider(names_from = item_id, values_from = score)

# Estimate models --------------------------------------------------------------
## DCM
initial_dcm <- dcm_estimate(
  dcm_specify(qmatrix = qmatrix),
  data = example_dat,
  identifier = "resp_id",
  backend = "cmdstanr",
  method = "mcmc",
  chains = 4,
  parallel_chains = 4,
  seed = 121389,
  iter_warmup = 1500,
  iter_sampling = 500,
  file = here("data-raw", "fits", "taylor-initial-lcdm"),
  file_refit = "on_change"
)

## IRT
mirt_type_2pl <- rep("2PL", nrow(qmatrix))
model_spec_2pl <- mirt.model(
  paste(
    paste0("F1 = 1-", attributes * items_per_att),
    paste0("PRIOR = (1-", attributes * items_per_att, ", a1, lnorm, 0, 1),"),
    paste0("        ", "(1-", attributes * items_per_att, ", d, norm, 0, 2)"),
    sep = "\n"
  )
)
initial_irt <- mirt(
  data = select(example_dat, -resp_id),
  model = model_spec_2pl,
  itemtype = mirt_type_2pl,
  technical = list(set.seed = 121389)
)

# Identify albums --------------------------------------------------------------
irt_theta <- fscores(initial_irt) |>
  as_tibble(.name_repair = ~"theta") |>
  rowid_to_column(var = "resp_id") |>
  mutate(theta = as.numeric(theta))

dcm_profile <- score(initial_dcm, summary = FALSE) |>
  pluck("attribute_probabilities") |>
  mutate(across(where(posterior::is_rvar), posterior::E)) |>
  mutate(across(where(is.double), \(x) case_when(x < 0.5 ~ 0L, x >= 0.5 ~ 1L)))

# only keep respondents whose estimated profile matches their true profile, so
# that the target, estimated, and true profiles are the same for all albums
profiles <- dcm_profile |>
  mutate(resp_id = as.integer(as.character(resp_id))) |>
  semi_join(true_profiles, join_by(resp_id, att1, att2, att3)) |>
  left_join(irt_theta, join_by(resp_id)) |>
  nest(resp = c(resp_id, theta)) |>
  mutate(
    min_theta = map_dbl(resp, \(x) min(x$theta)),
    max_theta = map_dbl(resp, \(x) max(x$theta)),
    range = max_theta - min_theta
  )


resp_albums <- tribble(
  ~album                          , ~era             , ~songwriting , ~production , ~vocals ,
  "Taylor Swift"                  , "Debut"          , "xmark"      , "xmark"     , "xmark" ,
  "Fearless"                      , "Fearless"       , "check"      , "xmark"     , "xmark" ,
  "Fearless (Taylor's Version)"   , "Fearless (TV)"  , "check"      , "xmark"     , "xmark" ,
  "Speak Now"                     , "Speak Now"      , "check"      , "xmark"     , "xmark" ,
  "Speak Now (Taylor's Version)"  , "Speak Now (TV)" , "check"      , "xmark"     , "xmark" ,
  "Red"                           , "Red"            , "check"      , "check"     , "check" ,
  "Red (Taylor's Version)"        , "Red (TV)"       , "check"      , "check"     , "check" ,
  "1989"                          , "1989"           , "xmark"      , "check"     , "check" ,
  "1989 (Taylor's Version)"       , "1989 (TV)"      , "xmark"      , "check"     , "check" ,
  "reputation"                    , "reputation"     , "check"      , "xmark"     , "check" ,
  "Lover"                         , "Lover"          , "xmark"      , "xmark"     , "check" ,
  "folklore"                      , "folklore"       , "check"      , "check"     , "check" ,
  "evermore"                      , "evermore"       , "check"      , "check"     , "check" ,
  "Midnights"                     , "Midnights"      , "check"      , "xmark"     , "check" ,
  "THE TORTURED POETS DEPARTMENT" , "TTPD"           , "check"      , "xmark"     , "check" ,
  "The Life of a Showgirl"        , "TLOAS"          , "xmark"      , "check"     , "check"
) |>
  mutate(across(-c(album, era), \(x) {
    case_when(x == "xmark" ~ 0L, x == "check" ~ 1L)
  })) |>
  mutate(
    target_theta = case_when(
      era == "Fearless" ~ -2.500,
      era == "Debut" ~ -2.080,
      era == "Red" ~ -1.670,
      era == "Speak Now" ~ -1.400,
      era == "1989" ~ -1.000,
      era == "reputation" ~ -0.4170,
      era == "evermore" ~ -0.200,
      era == "TLOAS" ~ 0.100,
      era == "Fearless (TV)" ~ 0.317,
      era == "Lover" ~ 0.817,
      era == "Midnights" ~ 1.350,
      era == "TTPD" ~ 1.450,
      era == "folklore" ~ 1.500,
      era == "Speak Now (TV)" ~ 1.750,
      era == "1989 (TV)" ~ 2.000,
      era == "Red (TV)" ~ 2.500
    )
  ) |>
  left_join(
    profiles,
    join_by(songwriting == att1, production == att2, vocals == att3)
  ) |>
  mutate(
    selection = select_respondents(resp, target_theta)
  ) |>
  unnest(selection) |>
  select(
    resp_id,
    album,
    era,
    songwriting,
    production,
    vocals,
    target_theta,
    theta
  )

# Taylor-fy the data -----------------------------------------------------------
library(rvest)
library(glue)

scrape_year_old <- function(year) {
  url <- glue(
    "https://bestsellingalbums.org/year-end/Billboard_Top_Albums_{year}"
  )
  message("Fetching ", year)

  page <- read_html(url)

  page |>
    html_element("table") |>
    html_table(header = TRUE) |>
    mutate(
      across(where(is.character), str_squish),
      across(where(is.character), str_to_title)
    )
}
scrape_year_new <- function(year, n_albums = 200) {
  message("Fetching ", year)

  url <- glue("https://bestsellingalbums.org/year/{year}")
  pages <- list()

  # 50 albums per page, so keep following pagination until we have enough
  while (!is.na(url) && sum(map_int(pages, nrow)) < n_albums) {
    page <- read_html(url)

    rows <- page |>
      html_element("table.artist-album-table") |>
      html_elements("tbody tr")

    pages <- append(
      pages,
      list(tibble(
        Rank = rows |>
          html_element("td.artist-rank") |>
          html_text2(),
        Artist = rows |>
          html_element("td.artist-album-title span a") |>
          html_text2(),
        Album = rows |>
          html_element("td.artist-album-title b") |>
          html_text2(),
        Released = rows |>
          html_element("span.artist-album-year") |>
          html_text2()
      ))
    )

    next_page <- page |>
      html_element("nav.pagination a[rel='next']") |>
      html_attr("href")
    url <- if (is.na(next_page)) NA_character_ else url_absolute(next_page, url)
  }

  pages |>
    list_rbind() |>
    mutate(across(c("Rank", "Released"), as.integer)) |>
    filter(.data$Rank <= n_albums) |>
    mutate(
      across(where(is.character), str_squish),
      across(where(is.character), str_to_title)
    )
}

billboard <- map(2010:2022, \(x) {
  scrape_year_old(x) |>
    filter(Released == x)
}) |>
  list_rbind()

bsa <- map(2023:2025, \(x) {
  scrape_year_new(x) |>
    filter(Released == x) |>
    semi_join(billboard, join_by(Artist))
}) |>
  list_rbind()

albums <- bind_rows(billboard, bsa) |>
  filter(!str_detect(Artist, "[^ -~]"), !str_detect(Artist, "Taylor Swift")) |>
  distinct() |>
  select(artist = Artist, album = Album) |>
  distinct() |>
  add_count(album) |>
  filter(n == 1)

taylor_data <- example_dat |>
  mutate(
    album = sample(albums$album, size = n(), replace = FALSE),
    .after = resp_id
  ) |>
  left_join(select(resp_albums, resp_id, ts_alb = album), join_by(resp_id)) |>
  mutate(album = case_when(is.na(ts_alb) ~ album, !is.na(ts_alb) ~ ts_alb)) |>
  select(-resp_id, -ts_alb) |>
  mutate(
    album = factor(
      album,
      levels = c(taylor::album_levels, sample(albums$album))
    )
  ) |>
  arrange(album) |>
  mutate(album = as.character(album))

taylor_qmatrix <- qmatrix |>
  rename(songwriting = att1, production = att2, vocals = att3) |>
  mutate(item = as.character(row_number()), .before = 1)

use_data(taylor_data, taylor_qmatrix, overwrite = TRUE)
