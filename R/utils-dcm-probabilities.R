#' Calculate the probability of a correct response for each item and class
#'
#' @param params Model parameters, from `dcm_parameters()`.
#' @param values A vector of parameter values, in the order of `params`.
#' @param profiles A matrix of attribute profiles, with one row per class.
#' @param qmatrix A Q-matrix, with one row per item.
#' @param model The name of the measurement model.
#'
#' @returns A matrix with one row per item and one column per class.
#' @noRd
item_probabilities <- function(params, values, profiles, qmatrix, model) {
  switch(
    model,
    lcdm = ,
    crum = prob_lcdm(params, values, profiles),
    dina = prob_dina(params, values, class_mastery(profiles, qmatrix, "all")),
    dino = prob_dina(params, values, class_mastery(profiles, qmatrix, "any")),
    nida = prob_nida(params, values, profiles, qmatrix),
    nido = prob_nido(params, values, profiles, qmatrix),
    ncrum = prob_ncrum(params, values, profiles, qmatrix),
    cli::cli_abort(
      "Can't generate data for a {.val {model}} measurement
                    model."
    )
  )
}

prob_lcdm <- function(params, values, profiles) {
  is_item <- !is.na(params$item_id)
  log_odds <- values[is_item] *
    valid_parameters(params$att_id[is_item], profiles)
  prob <- stats::plogis(rowsum(log_odds, params$item_id[is_item]))
  unname(prob)
}

prob_dina <- function(params, values, mastery) {
  slip <- values[params$type == "slip"]
  guess <- values[params$type == "guess"]
  ifelse(mastery, 1 - slip, guess)
}

prob_nida <- function(params, values, profiles, qmatrix) {
  slip <- values[params$type == "slip"]
  guess <- values[params$type == "guess"]

  prob <- matrix(1, nrow = nrow(qmatrix), ncol = nrow(profiles))
  for (att in seq_len(ncol(qmatrix))) {
    att_prob <- ifelse(profiles[, att] == 1, 1 - slip[att], guess[att])
    prob <- prob * outer(qmatrix[, att], att_prob, \(q, p) p^q)
  }
  prob
}

prob_nido <- function(params, values, profiles, qmatrix) {
  intercept <- values[params$type == "intercept"]
  maineffect <- values[params$type == "maineffect"]
  att_log_odds <- intercept + maineffect * t(profiles)
  unname(stats::plogis(qmatrix %*% att_log_odds))
}

prob_ncrum <- function(params, values, profiles, qmatrix) {
  baseline <- values[params$type == "baseline"]
  prob <- matrix(baseline, nrow = nrow(qmatrix), ncol = nrow(profiles))

  for (i in which(params$type == "penalty")) {
    item <- params$item_id[i]
    not_mastered <- profiles[, params$att_id[[i]]] == 0
    prob[item, not_mastered] <- prob[item, not_mastered] * values[i]
  }
  prob
}


#' Calculate the proportion of respondents in each class
#'
#' @inheritParams item_probabilities
#' @param class_prob If `Vc` is a parameter of the model, the generated values.
#' @param model The name of the structural model.
#'
#' @returns A vector with one value per class.
#' @noRd
class_probabilities <- function(params, values, class_prob, profiles, model) {
  switch(
    model,
    unconstrained = ,
    hdcm = class_prob,
    independent = prob_independent(params, values, profiles),
    loglinear = prob_loglinear(params, values, profiles),
    bayesnet = prob_bayesnet(params, values, profiles),
    cli::cli_abort(
      "Can't generate data for a {.val {model}} structural
                    model."
    )
  )
}

prob_independent <- function(params, values, profiles) {
  mastery <- values[params$type == "structural"]
  prob <- ifelse(t(profiles) == 1, mastery, 1 - mastery)
  apply(matrix(prob, ncol = nrow(profiles)), 2, prod)
}

prob_loglinear <- function(params, values, profiles) {
  is_strc <- startsWith(params$type, "structural_")
  mu <- colSums(
    values[is_strc] * valid_parameters(params$att_id[is_strc], profiles)
  )
  # subtract the largest value to avoid overflow
  prob <- exp(mu - max(mu))
  prob / sum(prob)
}

prob_bayesnet <- function(params, values, profiles) {
  is_strc <- !is.na(params$child_id)
  # the attribute label for an intercept is the child, not a parent
  att_id <- params$att_id
  att_id[params$type == "structural_intercept"] <- list(integer())

  log_odds <- values[is_strc] * valid_parameters(att_id[is_strc], profiles)
  mastery <- stats::plogis(rowsum(log_odds, params$child_id[is_strc]))
  prob <- ifelse(t(profiles) == 1, mastery, 1 - mastery)
  apply(prob, 2, prod)
}


# Utilities --------------------------------------------------------------------

#' Identify the parameters that apply to each class
#'
#' @param att_id A list with the attributes that are included in each parameter.
#' @param profiles A matrix of attribute profiles, with one row per class.
#'
#' @returns A matrix with one row per parameter and one column per class. Values
#'   are 1 if the class has mastered all attributes for the parameter.
#' @noRd
valid_parameters <- function(att_id, profiles) {
  valid <- vapply(
    att_id,
    \(x) as.numeric(rowSums(profiles[, x, drop = FALSE]) == length(x)),
    double(nrow(profiles))
  )
  t(matrix(valid, nrow = nrow(profiles)))
}

#' Identify whether each class has mastered the attributes for each item
#'
#' @param type Whether `"all"` attributes must be mastered, or `"any"`.
#'
#' @returns A logical matrix with one row per item and one column per class.
#' @noRd
class_mastery <- function(profiles, qmatrix, type) {
  n_mastered <- unname(qmatrix %*% t(profiles))
  if (type == "any") {
    return(n_mastered > 0)
  }
  n_mastered == rowSums(qmatrix)
}
