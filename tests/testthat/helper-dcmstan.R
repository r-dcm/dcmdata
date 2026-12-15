skip_if_no_dcmstan <- function() {
  skip_if_not_installed("dcmstan", "0.1.1.9001")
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
