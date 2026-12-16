#' Generate data from a diagnostic classification model
#'
#' Generate simulated data sets from a model specification. For each data set,
#' parameter values are drawn from the prior distributions in the specification,
#' and item responses are then generated from those parameters. The true
#' parameter values and attribute profiles are returned with the data, so that
#' they can be compared to model estimates (e.g., in a simulation study).
#'
#' @param dcm_spec A model specification created with [dcmstan::dcm_specify()].
#' @param n_respondents The number of respondents in each data set.
#' @param n_datasets The number of data sets to generate.
#'
#' @details
#' Each data set uses a new set of parameter values and a new sample of
#' respondents. Results can be reproduced by calling [set.seed()] before
#' generating data.
#'
#' The default priors in dcmstan are intended for estimating a model, and allow
#' for a wide range of parameter values. For a simulation study, consider
#' using [dcmstan::prior()] to define priors that represent the conditions you
#' are interested in.
#'
#' ## Supported priors
#'
#' Prior distributions use the 'Stan' parameterization. The supported
#' distributions are `normal`, `lognormal`, `student_t`, `cauchy`, `logistic`,
#' `double_exponential`, `uniform`, `beta`, `beta_proportion`, `gamma`,
#' `inv_gamma`, `exponential`, `chi_square`, and `weibull`. For models that
#' directly estimate the proportion of respondents in each class (i.e.,
#' [dcmstan::unconstrained()] and [dcmstan::hdcm()]), the prior for the `Vc`
#' parameter must be a `dirichlet` distribution.
#'
#' ## Parameter constraints
#'
#' Parameters follow the same constraints that are used when estimating the
#' model with 'Stan'. For example, slipping and guessing parameters are always
#' between 0 and 1, and main effects are always positive.
#' In the LCDM and Bayesian network models, interactions can be negative, but
#' mastering an additional attribute can't decrease the log-odds. These
#' constraints apply to the main effects and interactions together, so values
#' for parameters in an interaction may have a slightly different distribution
#' than the specified prior. For example, main effects tend to be larger for
#' items that also have an interaction.
#'
#' Finding values that meet the constraints is more difficult for interactions
#' that include many attributes. If values can't be found, try using different
#' priors or limiting the interactions (e.g., `lcdm(max_interaction = 2)`).
#'
#' @returns A [tibble][tibble::tibble-package] with one row per data set and
#'   5 columns.
#'   * `dataset`: The data set number.
#'   * `data`: A tibble with the item responses. There is one row per
#'     respondent, with the respondent identifier in `resp_id` and one column
#'     for each item.
#'   * `true_profiles`: A tibble with the attributes mastered by each
#'     respondent. There is one row per respondent, with the respondent
#'     identifier in `resp_id` and one column for each attribute.
#'   * `true_parameters`: A tibble with the value of each parameter. The
#'     parameters are labeled as in [dcmstan::get_parameters()], except that
#'     `Vc` has one row per class (e.g., `Vc[1]`). The item identifier is named
#'     as in the Q-matrix, or `item_id` if there is no identifier.
#'   * `true_structural`: A tibble with the proportion of respondents expected
#'     in each class. There is one row per class, with one column for each
#'     attribute and the proportion in `class_probability`.
#' @seealso [generate_qmatrix()] to generate a Q-matrix for the specification.
#' @export
#'
#' @examplesIf rlang::is_installed("dcmstan", version = "0.1.1.9001")
#' qmatrix <- data.frame(
#'   item = paste0("item_", 1:6),
#'   addition = c(1, 1, 0, 0, 1, 1),
#'   fractions = c(0, 0, 1, 1, 1, 1)
#' )
#'
#' model_spec <- dcmstan::dcm_specify(
#'   qmatrix,
#'   identifier = "item",
#'   measurement_model = dcmstan::dina(),
#'   structural_model = dcmstan::unconstrained(),
#'   priors = dcmstan::prior(beta(5, 45), type = "slip")
#' )
#'
#' sim <- generate_dcm_data(model_spec, n_respondents = 100, n_datasets = 2)
#' sim
#'
#' # responses and true parameter values for the first data set
#' sim$data[[1]]
#' sim$true_parameters[[1]]
generate_dcm_data <- function(dcm_spec, n_respondents, n_datasets = 1) {
  check_installed("dcmstan", version = "0.1.1.9001")
  check_dcm_spec(dcm_spec)
  check_number_whole(n_respondents, min = 1)
  check_number_whole(n_datasets, min = 1)

  params <- dcm_parameters(dcm_spec)
  draws <- draw_parameters(params, n = n_datasets)
  profiles <- dcmstan::create_profiles(dcm_spec)

  datasets <- lapply(seq_len(n_datasets), \(i) {
    generate_one_dataset(
      dcm_spec,
      params = params,
      values = draws$values[i, ],
      class_prob = draws$Vc[i, ],
      profiles = profiles,
      n_respondents = n_respondents
    )
  })

  tibble(
    dataset = seq_len(n_datasets),
    data = lapply(datasets, \(x) x$data),
    true_profiles = lapply(datasets, \(x) x$true_profiles),
    true_parameters = lapply(datasets, \(x) x$true_parameters),
    true_structural = lapply(datasets, \(x) x$true_structural)
  )
}

check_dcm_spec <- function(dcm_spec, arg = caller_arg(dcm_spec),
                           call = caller_env()) {
  if (!inherits(dcm_spec, "dcmstan::dcm_specification")) {
    cli::cli_abort(
      "{.arg {arg}} must be a model specification created with
       {.fun dcmstan::dcm_specify}, not {obj_type_friendly(dcm_spec)}.",
      call = call
    )
  }

  # names that are used for other columns in the output
  check_reserved_names(names(dcm_spec@qmatrix_meta$item_names), "resp_id",
                       what = "an item", call = call)
  check_reserved_names(names(dcm_spec@qmatrix_meta$attribute_names),
                       c("resp_id", "class_probability"),
                       what = "an attribute", call = call)
  check_reserved_names(dcm_spec@qmatrix_meta$item_identifier,
                       c("type", "attributes", "coefficient", "value"),
                       what = "the item identifier column", call = call)
}

check_reserved_names <- function(x, reserved, what, call = caller_env()) {
  bad_name <- intersect(x, reserved)
  if (length(bad_name) > 0) {
    cli::cli_abort(
      c("The Q-matrix can't use {.val {bad_name}} as the name of {what}.",
        i = "This name is used for a different column in the generated data."),
      call = call
    )
  }

  invisible(NULL)
}

#' Generate one data set from a set of parameter values
#'
#' @param params Model parameters, from `dcm_parameters()`.
#' @param values The value of each parameter.
#' @param class_prob The value of `Vc`, if this is a parameter in the model.
#' @param profiles The attribute profiles, from [dcmstan::create_profiles()].
#' @inheritParams generate_dcm_data
#'
#' @returns A list with the data and true values.
#' @noRd
generate_one_dataset <- function(dcm_spec, params, values, class_prob,
                                 profiles, n_respondents) {
  profile_matrix <- as.matrix(profiles)
  item_prob <- item_probabilities(
    params,
    values,
    profiles = profile_matrix,
    qmatrix = as.matrix(dcm_spec@qmatrix),
    model = dcm_spec@measurement_model@model
  )
  class_prob <- class_probabilities(
    params,
    values,
    class_prob = class_prob,
    profiles = profile_matrix,
    model = dcm_spec@structural_model@model
  )

  resp_id <- seq_len(n_respondents)
  class <- sample.int(
    nrow(profiles),
    size = n_respondents,
    replace = TRUE,
    prob = class_prob
  )

  n_response <- n_respondents * nrow(item_prob)
  responses <- matrix(
    as.integer(stats::runif(n_response) < t(item_prob)[class, ]),
    nrow = n_respondents,
    dimnames = list(NULL, names(dcm_spec@qmatrix_meta$item_names))
  )

  list(
    data = tibble(resp_id = resp_id, tibble::as_tibble(responses)),
    true_profiles = tibble(resp_id = resp_id, profiles[class, ]),
    true_parameters = format_parameters(params, values, class_prob, dcm_spec),
    true_structural = tibble(profiles, class_probability = class_prob)
  )
}

#' Create a table with the true value of each parameter
#' @noRd
format_parameters <- function(params, values, class_prob, dcm_spec) {
  true_params <- tibble(
    item = params$item,
    type = params$type,
    attributes = params$attributes,
    coefficient = params$coefficient,
    value = unname(values)
  )

  is_class <- true_params$coefficient == "Vc"
  if (any(is_class)) {
    n_class <- length(class_prob)
    class_params <- true_params[rep(which(is_class), n_class), ]
    class_params$coefficient <- paste0("Vc[", seq_len(n_class), "]")
    class_params$value <- class_prob
    true_params <- rbind(true_params[!is_class, ], class_params)
  }

  names(true_params)[1] <- dcm_spec@qmatrix_meta$item_identifier %||% "item_id"
  true_params
}
