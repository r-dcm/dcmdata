skip_if_no_dcmstan <- function() {
  testthat::skip_if_not_installed("dcmstan", "0.1.1.9001")
}

# one item for each attribute, and then items that measure multiple attributes
test_qmatrix <- function(n_att = 3, att_names = paste0("skill", seq_len(n_att)),
                         max_att = n_att) {
  combos <- lapply(
    seq_len(max_att),
    \(x) utils::combn(n_att, x, simplify = FALSE)
  )
  combos <- unlist(combos, recursive = FALSE)
  qmatrix <- t(vapply(
    combos,
    \(x) as.integer(seq_len(n_att) %in% x),
    integer(n_att)
  ))
  colnames(qmatrix) <- att_names
  tibble::as_tibble(qmatrix) |>
    tibble::add_column(
      question = paste0("q_", seq_len(nrow(qmatrix))),
      .before = 1
    )
}

test_spec <- function(measurement = dcmstan::lcdm(),
                      structural = dcmstan::unconstrained(),
                      qmatrix = test_qmatrix(), identifier = "question",
                      priors = NULL) {
  dcmstan::dcm_specify(
    qmatrix,
    identifier = identifier,
    measurement_model = measurement,
    structural_model = structural,
    priors = priors
  )
}

measurement_models <- function() {
  list(
    lcdm = dcmstan::lcdm(),
    lcdm_2 = dcmstan::lcdm(max_interaction = 2),
    dina = dcmstan::dina(),
    dino = dcmstan::dino(),
    nida = dcmstan::nida(),
    nido = dcmstan::nido(),
    ncrum = dcmstan::ncrum(),
    crum = dcmstan::crum()
  )
}

structural_models <- function() {
  chain <- "skill3 -> skill1 -> skill2"
  converge <- "skill3 -> skill1  skill2 -> skill1"
  diverge <- "skill1 -> skill2  skill1 -> skill3"
  list(
    unconstrained = dcmstan::unconstrained(),
    independent = dcmstan::independent(),
    loglinear = dcmstan::loglinear(),
    loglinear_2 = dcmstan::loglinear(max_interaction = 2),
    hdcm_chain = dcmstan::hdcm(chain),
    hdcm_converge = dcmstan::hdcm(converge),
    hdcm_diverge = dcmstan::hdcm(diverge),
    bayesnet = dcmstan::bayesnet(),
    bayesnet_chain = dcmstan::bayesnet(chain),
    bayesnet_converge = dcmstan::bayesnet(converge),
    bayesnet_diverge = dcmstan::bayesnet(diverge)
  )
}

stan_lines <- function(spec) {
  strsplit(paste(dcmstan::stan_code(spec), collapse = "\n"), "\n")[[1]]
}

# extract a block of code, e.g., "parameters"
stan_block <- function(spec, block) {
  code <- stan_lines(spec)
  start <- which(code == paste(block, "{"))
  end <- which(code == "}")
  code <- code[(start + 1):(min(end[end > start]) - 1)]
  trimws(gsub("//.*$", "", code))
}

# calculate `pi` and `Vc` by running the "transformed parameters" block of the
# stan code in R. this only supports the syntax that is used by dcmstan
stan_probabilities <- function(spec, values, class_prob = NULL) {
  stan_data <- dcmstan::stan_data(
    spec,
    data = test_responses(spec),
    identifier = NULL
  )
  profiles <- dcmstan::create_profiles(spec)
  env <- new.env(parent = baseenv())
  env$C <- nrow(profiles)
  env$I <- nrow(spec@qmatrix)
  env$A <- ncol(spec@qmatrix)
  env$Xi <- stan_data$Xi
  env$Alpha <- stan_data$Alpha
  env$inv_logit <- stats::plogis
  env$log_sum_exp <- \(x) log(sum(exp(x)))
  env$Vc <- class_prob %||% double(env$C)
  env$mu <- double(env$C)
  env$pi <- matrix(NA_real_, nrow = env$I, ncol = env$C)

  # define parameters, combining arrays (e.g., slip[1] and slip[2])
  base <- gsub("\\[.*$", "", names(values))
  for (i in setdiff(unique(base), "Vc")) {
    env[[i]] <- unname(values[base == i])
  }

  code <- stan_block(spec, "transformed parameters")
  # remove declarations, unless a value is also defined
  code <- code[!grepl("^(simplex|vector|matrix)[^=]*;$", code)]
  code <- gsub("^vector\\[C\\] ", "", code)
  code <- gsub("for \\((.) in 1:(.)\\)", "for (\\1 in seq_len(\\2))", code)
  eval(parse(text = gsub(";$", "", code)), env)

  list(pi = env$pi, Vc = env$Vc)
}

test_responses <- function(spec) {
  items <- names(spec@qmatrix_meta$item_names)
  responses <- matrix(rep(0:1, each = length(items)), nrow = 2, byrow = TRUE)
  colnames(responses) <- items
  tibble::as_tibble(responses)
}

# compare our calculations to the stan code, using generated parameter values
expect_matches_stan <- function(spec, info, n = 3) {
  params <- dcm_parameters(spec)
  draws <- draw_parameters(params, n = n)
  profiles <- as.matrix(dcmstan::create_profiles(spec))
  qmatrix <- as.matrix(spec@qmatrix)

  for (i in seq_len(n)) {
    stan <- stan_probabilities(spec, draws$values[i, ], draws$Vc[i, ])
    item_prob <- item_probabilities(
      params,
      draws$values[i, ],
      profiles = profiles,
      qmatrix = qmatrix,
      model = spec@measurement_model@model
    )
    class_prob <- class_probabilities(
      params,
      draws$values[i, ],
      class_prob = draws$Vc[i, ],
      profiles = profiles,
      model = spec@structural_model@model
    )

    testthat::expect_false(anyNA(stan$pi), info = info)
    testthat::expect_equal(item_prob, stan$pi, info = info)
    testthat::expect_equal(class_prob, stan$Vc, info = info)
    testthat::expect_equal(sum(class_prob), 1, info = info)
  }
}
