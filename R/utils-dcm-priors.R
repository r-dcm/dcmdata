# Stan distributions -----------------------------------------------------------

#' Supported univariate 'Stan' distributions
#'
#' Each element defines the cumulative distribution function (`p`) and quantile
#' function (`q`) for a distribution, using the same parameterization as 'Stan'.
#' `positive` indicates which arguments must be greater than 0. Additional
#' requirements can be defined with `valid`.
#'
#' @returns A named list of distributions.
#' @noRd
stan_distributions <- function() {
  list(
    normal = list(
      positive = c(FALSE, TRUE),
      p = \(x, a, upper) stats::pnorm(x, a[1], a[2], lower.tail = !upper),
      q = \(p, a, upper) stats::qnorm(p, a[1], a[2], lower.tail = !upper)
    ),
    lognormal = list(
      positive = c(FALSE, TRUE),
      p = \(x, a, upper) stats::plnorm(x, a[1], a[2], lower.tail = !upper),
      q = \(p, a, upper) stats::qlnorm(p, a[1], a[2], lower.tail = !upper)
    ),
    student_t = list(
      positive = c(TRUE, FALSE, TRUE),
      p = \(x, a, upper) {
        stats::pt((x - a[2]) / a[3], df = a[1], lower.tail = !upper)
      },
      q = \(p, a, upper) {
        a[2] + a[3] * stats::qt(p, df = a[1], lower.tail = !upper)
      }
    ),
    cauchy = list(
      positive = c(FALSE, TRUE),
      p = \(x, a, upper) stats::pcauchy(x, a[1], a[2], lower.tail = !upper),
      q = \(p, a, upper) stats::qcauchy(p, a[1], a[2], lower.tail = !upper)
    ),
    logistic = list(
      positive = c(FALSE, TRUE),
      p = \(x, a, upper) stats::plogis(x, a[1], a[2], lower.tail = !upper),
      q = \(p, a, upper) stats::qlogis(p, a[1], a[2], lower.tail = !upper)
    ),
    double_exponential = list(
      positive = c(FALSE, TRUE),
      # symmetric, so the upper tail is the lower tail reflected around `mu`
      p = \(x, a, upper) {
        z <- (x - a[1]) / a[2]
        if (upper) {
          z <- -z
        }
        ifelse(z < 0, exp(z) / 2, 1 - exp(-z) / 2)
      },
      q = \(p, a, upper) {
        z <- ifelse(p < 0.5, log(2 * p), -log(2 * (1 - p)))
        a[1] + a[2] * if (upper) -z else z
      }
    ),
    uniform = list(
      positive = c(FALSE, FALSE),
      valid = \(a) a[1] < a[2],
      p = \(x, a, upper) stats::punif(x, a[1], a[2], lower.tail = !upper),
      q = \(p, a, upper) stats::qunif(p, a[1], a[2], lower.tail = !upper)
    ),
    beta = list(
      positive = c(TRUE, TRUE),
      p = \(x, a, upper) stats::pbeta(x, a[1], a[2], lower.tail = !upper),
      q = \(p, a, upper) stats::qbeta(p, a[1], a[2], lower.tail = !upper)
    ),
    beta_proportion = list(
      positive = c(TRUE, TRUE),
      valid = \(a) a[1] < 1,
      p = \(x, a, upper) {
        stats::pbeta(x, a[1] * a[2], (1 - a[1]) * a[2], lower.tail = !upper)
      },
      q = \(p, a, upper) {
        stats::qbeta(p, a[1] * a[2], (1 - a[1]) * a[2], lower.tail = !upper)
      }
    ),
    gamma = list(
      positive = c(TRUE, TRUE),
      p = \(x, a, upper) {
        stats::pgamma(x, shape = a[1], rate = a[2], lower.tail = !upper)
      },
      q = \(p, a, upper) {
        stats::qgamma(p, shape = a[1], rate = a[2], lower.tail = !upper)
      }
    ),
    inv_gamma = list(
      positive = c(TRUE, TRUE),
      # the lower tail of 1 / x is the upper tail of x
      p = \(x, a, upper) {
        stats::pgamma(
          1 / pmax(x, 0),
          shape = a[1],
          rate = a[2],
          lower.tail = upper
        )
      },
      q = \(p, a, upper) {
        1 / stats::qgamma(p, shape = a[1], rate = a[2], lower.tail = upper)
      }
    ),
    exponential = list(
      positive = TRUE,
      p = \(x, a, upper) stats::pexp(x, rate = a[1], lower.tail = !upper),
      q = \(p, a, upper) stats::qexp(p, rate = a[1], lower.tail = !upper)
    ),
    chi_square = list(
      positive = TRUE,
      p = \(x, a, upper) stats::pchisq(x, df = a[1], lower.tail = !upper),
      q = \(p, a, upper) stats::qchisq(p, df = a[1], lower.tail = !upper)
    ),
    weibull = list(
      positive = c(TRUE, TRUE),
      p = \(x, a, upper) {
        stats::pweibull(x, shape = a[1], scale = a[2], lower.tail = !upper)
      },
      q = \(p, a, upper) {
        stats::qweibull(p, shape = a[1], scale = a[2], lower.tail = !upper)
      }
    )
  )
}


# Parsing ----------------------------------------------------------------------

#' Parse a 'Stan' distribution statement
#'
#' @param x A character string with a 'Stan' distribution statement (e.g.,
#'   `"normal(0, 2)"`).
#' @param n_class The number of classes, which can be used in the arguments of
#'   the distribution as `C`.
#' @param call The environment to report in error messages.
#'
#' @returns A list with the `name` of the distribution, the evaluated `args`,
#'   and the original `text`.
#' @noRd
parse_stan_prior <- function(x, n_class, call = caller_env()) {
  expr <- tryCatch(str2lang(stan_to_r(x)), error = \(e) NULL)
  if (!is_call(expr) || !is.symbol(expr[[1]])) {
    cli::cli_abort(
      "Can't parse the prior distribution {.val {x}}.",
      call = call
    )
  }

  name <- as.character(expr[[1]])
  supported <- c(names(stan_distributions()), "dirichlet")
  if (!name %in% supported) {
    cli::cli_abort(
      c(
        "Can't generate parameters from the prior {.val {x}}.",
        i = "Supported distributions are {.or {.val {supported}}}."
      ),
      call = call
    )
  }

  args <- lapply(as.list(expr)[-1], \(arg) {
    value <- eval_stan_arg(arg, n_class = n_class)
    if (is.null(value)) {
      cli::cli_abort(
        c(
          "Can't evaluate the arguments of the prior {.val {x}}.",
          i = "Arguments can include numbers, arithmetic, vectors, and
               {.code C} (the number of classes).",
          x = "Problematic argument: {.code {deparse_stan(arg)}}."
        ),
        call = call
      )
    }
    as.double(value)
  })
  args <- unname(args)

  check_stan_args(name, args, text = x, n_class = n_class, call = call)
  list(name = name, args = args, text = x)
}

#' Convert 'Stan' syntax to syntax that can be parsed by 'R'
#'
#' Vectors (`[1, 2]'`) and arrays (`{1, 2}`) are converted to a `.vector()`
#' call. Integers are explicitly marked, because 'Stan' uses integer division
#' when both values are integers (e.g., `5 / 2` is 2, but `5.0 / 2` is 2.5).
#'
#' @param x A character string of 'Stan' code.
#'
#' @returns A character string.
#' @noRd
stan_to_r <- function(x) {
  x <- gsub("[\\[{]", ".vector(", x, perl = TRUE)
  x <- gsub("\\]'?|\\}", ")", x, perl = TRUE)
  gsub(
    "(?<![\\w.]|[0-9.][eE][+-])([0-9]+)(?![\\w.])",
    "\\1L",
    x,
    perl = TRUE
  )
}

deparse_stan <- function(x) {
  x <- gsub(".vector(", "c(", deparse1(x), fixed = TRUE)
  gsub("(?<![\\w.])([0-9]+)L\\b", "\\1", x, perl = TRUE)
}

#' Evaluate an argument of a 'Stan' distribution
#'
#' Only a small set of functions is supported, and everything else is rejected.
#' This means that a prior can never be used to run arbitrary R code.
#'
#' @param expr An expression.
#' @param n_class The number of classes.
#'
#' @returns A numeric vector, or `NULL` if the argument can't be evaluated.
#' @noRd
eval_stan_arg <- function(expr, n_class) {
  if (is.numeric(expr)) {
    return(expr)
  }
  if (identical(expr, quote(C))) {
    return(as.integer(n_class))
  }
  if (!is_call(expr) || !is.symbol(expr[[1]])) {
    return(NULL)
  }

  args <- lapply(unname(as.list(expr)[-1]), eval_stan_arg, n_class = n_class)
  if (any(vapply(args, is.null, logical(1)))) {
    return(NULL)
  }

  fun <- paste0(as.character(expr[[1]]), "/", length(args))
  switch(
    fun,
    "(/1" = ,
    "+/1" = ,
    "to_vector/1" = args[[1]],
    "-/1" = -args[[1]],
    "+/2" = args[[1]] + args[[2]],
    "-/2" = args[[1]] - args[[2]],
    "*/2" = args[[1]] * args[[2]],
    "//2" = divide_stan(args[[1]], args[[2]]),
    "^/2" = args[[1]]^args[[2]],
    "rep_vector/2" = rep_stan(args[[1]], args[[2]]),
    if (is_call(expr, ".vector")) as.double(unlist(args))
  )
}

divide_stan <- function(x, y) {
  if (is.integer(x) && is.integer(y)) {
    return(as.integer(trunc(x / y)))
  }
  x / y
}

rep_stan <- function(x, times) {
  valid_times <- is.integer(times) && length(times) == 1 && isTRUE(times >= 0)
  if (length(x) != 1 || !valid_times) {
    return(NULL)
  }
  rep(as.double(x), times)
}

check_stan_args <- function(name, args, text, n_class, call = caller_env()) {
  if (name == "dirichlet") {
    good <- length(args) == 1 &&
      length(args[[1]]) == n_class &&
      all(is.finite(args[[1]])) &&
      all(args[[1]] > 0)
    if (!good) {
      cli::cli_abort(
        c(
          "The prior {.val {text}} is not valid.",
          i = "{.val dirichlet} must have one positive value for each of the
               {n_class} class{?es} in the model."
        ),
        call = call
      )
    }
    return(invisible(NULL))
  }

  dist <- stan_distributions()[[name]]
  if (length(args) != length(dist$positive)) {
    cli::cli_abort(
      c(
        "The prior {.val {text}} is not valid.",
        i = "{.val {name}} must have {length(dist$positive)} argument{?s},
             not {length(args)}."
      ),
      call = call
    )
  }

  good <- all(lengths(args) == 1) && all(is.finite(unlist(args)))
  if (good) {
    values <- unlist(args)
    good <- all(values[dist$positive] > 0) &&
      (is.null(dist$valid) || dist$valid(values))
  }
  if (!good) {
    cli::cli_abort(
      c(
        "The prior {.val {text}} is not valid.",
        i = "The arguments are outside of the values allowed for
             {.val {name}}.",
        i = "In {.pkg Stan}, dividing two integers drops the remainder (e.g.,
             {.code 1/2} is 0). Use {.code 1.0/2} for decimal division."
      ),
      call = call
    )
  }

  invisible(NULL)
}


# Sampling ---------------------------------------------------------------------

#' Generate values from a truncated univariate prior distribution
#'
#' @param n The number of values to generate.
#' @param prior A parsed prior, from `parse_stan_prior()`.
#' @param lower,upper The bounds of the distribution.
#' @param call The environment to report in error messages.
#'
#' @returns A numeric vector of length `n`.
#' @noRd
sample_prior <- function(
  n,
  prior,
  lower = -Inf,
  upper = Inf,
  call = caller_env()
) {
  dist <- stan_distributions()[[prior$name]]
  args <- unlist(prior$args)

  # use the upper tail when the bounds are in the upper half of the
  # distribution, where the probabilities would otherwise round to 1
  upper_tail <- dist$p(lower, args, upper = FALSE) > 0.5
  prob <- sort(c(
    dist$p(lower, args, upper = upper_tail),
    dist$p(upper, args, upper = upper_tail)
  ))

  if (!(prob[2] > prob[1])) {
    cli::cli_abort(
      c(
        "Can't generate parameters from the prior {.val {prior$text}}.",
        x = "The prior has no probability between the bounds of the parameter
             ({lower} and {upper})."
      ),
      call = call
    )
  }

  values <- dist$q(
    stats::runif(n, min = prob[1], max = prob[2]),
    args,
    upper = upper_tail
  )
  pmin(pmax(values, lower), upper)
}

#' Generate values from a Dirichlet distribution
#'
#' Values are calculated on the log scale so that small values of `alpha` don't
#' result in all classes having a probability of 0.
#'
#' @param n The number of values to generate.
#' @param alpha The concentration parameters of the Dirichlet distribution.
#'
#' @concept Dirichlet
#' @returns A numeric matrix with `n` rows and one column for each `alpha`.
#' @noRd
sample_dirichlet <- function(n, alpha) {
  log_gamma <- vapply(
    alpha,
    \(x) log(stats::rgamma(n, shape = x + 1)) + log(stats::runif(n)) / x,
    double(n)
  ) |>
    matrix(nrow = n)

  values <- exp(log_gamma - apply(log_gamma, 1, max))
  values / rowSums(values)
}
