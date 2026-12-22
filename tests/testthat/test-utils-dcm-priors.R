test_that("stan distributions are parsed", {
  expect_equal(
    parse_stan_prior("normal(0, 2)", n_class = 4),
    list(name = "normal", args = list(0, 2), text = "normal(0, 2)")
  )

  args <- \(x, n_class = 4) parse_stan_prior(x, n_class = n_class)$args
  expect_equal(args("normal(-1.5, 2e-1)"), list(-1.5, 0.2))
  expect_equal(args("normal(1e-3, (1 + 2) * 3)"), list(0.001, 9))
  expect_equal(args("student_t(3, 0, 2.5)"), list(3, 0, 2.5))
  expect_equal(args("dirichlet(rep_vector(1, C))"), list(rep(1, 4)))
  expect_equal(args("dirichlet(rep_vector(1.0 / C, C))"), list(rep(0.25, 4)))
  expect_equal(args("dirichlet([1, 2, 3, 4]')"), list(1:4))
  expect_equal(args("dirichlet(to_vector({1, 2, 3, 4}))"), list(1:4))
})

test_that("integer division matches stan", {
  args <- \(x) unlist(parse_stan_prior(x, n_class = 4)$args)
  expect_equal(args("normal(0, 5 / 2)"), c(0, 2))
  expect_equal(args("normal(-5 / 2, 5.0 / 2)"), c(-2, 2.5))
  expect_equal(args("normal(0, 2^2 / 3)"), c(0, 4 / 3))
  expect_error(args("normal(0, 1 / 2)"), "dividing two integers")
})

test_that("unsupported priors are rejected", {
  parse <- \(x) parse_stan_prior(x, n_class = 4)
  expect_error(parse("skew_normal(0, 1, 2)"), "Supported distributions")
  expect_error(parse("normal(0, "), "Can't parse")
  expect_error(parse("normal(0, 1, 2)"), "must have 2 arguments, not 3")
  expect_error(parse("exponential(1, 2)"), "must have 1 argument, not 2")
  expect_error(parse("normal(0, -1)"), "outside of the values allowed")
  expect_error(parse("uniform(1, 0)"), "outside of the values allowed")
  expect_error(parse("beta_proportion(2, 1)"), "outside of the values allowed")
  expect_error(parse("dirichlet(rep_vector(1, 3))"), "4 classes")
  expect_error(parse("dirichlet(rep_vector(0, C))"), "4 classes")
})

test_that("priors can't run arbitrary code", {
  parse <- \(x) parse_stan_prior(x, n_class = 4)
  expect_error(parse("normal(0, stop('evaluated'))"), "Can't evaluate")
  expect_error(parse("normal(0, pi)"), "Problematic argument: `pi`")
  expect_error(parse("normal(0, c(1))"), "Can't evaluate")
  expect_error(parse("base::normal(0, 1)"), "Can't parse")
})

test_that("distributions use the stan parameterization", {
  # density functions, as defined in the stan functions reference
  densities <- list(
    "normal(1, 2)" = \(x) exp(-((x - 1) / 2)^2 / 2) / (2 * sqrt(2 * pi)),
    "lognormal(0, 0.5)" = \(x) {
      exp(-(log(x) / 0.5)^2 / 2) / (x * 0.5 * sqrt(2 * pi))
    },
    "student_t(3, 1, 2)" = \(x) {
      gamma(2) / gamma(1.5) / (sqrt(3 * pi) * 2) * (1 + ((x - 1) / 2)^2 / 3)^-2
    },
    "cauchy(1, 2)" = \(x) 1 / (pi * 2 * (1 + ((x - 1) / 2)^2)),
    "logistic(1, 2)" = \(x) exp(-(x - 1) / 2) / (2 * (1 + exp(-(x - 1) / 2))^2),
    "double_exponential(1, 2)" = \(x) exp(-abs(x - 1) / 2) / 4,
    "uniform(1, 3)" = \(x) ifelse(x >= 1 & x <= 3, 0.5, 0),
    "beta(2, 5)" = \(x) x * (1 - x)^4 / beta(2, 5),
    "beta_proportion(0.4, 5)" = \(x) x * (1 - x)^2 / beta(2, 3),
    "gamma(2, 3)" = \(x) 3^2 * x * exp(-3 * x),
    "inv_gamma(3, 2)" = \(x) 2^3 / gamma(3) * x^-4 * exp(-2 / x),
    "exponential(2)" = \(x) 2 * exp(-2 * x),
    "chi_square(4)" = \(x) x * exp(-x / 2) / 4,
    "weibull(2, 3)" = \(x) 2 / 3 * (x / 3) * exp(-(x / 3)^2)
  )
  names <- gsub("\\(.*", "", names(densities))
  expect_setequal(names, names(stan_distributions()))

  for (i in seq_along(densities)) {
    dist <- stan_distributions()[[names[i]]]
    prior <- parse_stan_prior(names(densities)[i], n_class = 4)
    args <- unlist(prior$args)

    prob <- c(0.01, 0.3, 0.5, 0.7, 0.99)
    for (upper in c(FALSE, TRUE)) {
      x <- dist$q(prob, args, upper = upper)
      expect_equal(dist$p(x, args, upper = upper), prob, info = names[i])
    }

    x <- dist$q(prob, args, upper = FALSE)
    for (j in 2:5) {
      area <- stats::integrate(densities[[i]], x[j - 1], x[j], rel.tol = 1e-8)
      expect_equal(
        area$value,
        prob[j] - prob[j - 1],
        tolerance = 1e-6,
        info = names[i]
      )
    }
  }
})

test_that("samples follow the truncated distribution", {
  set.seed(1213)
  ks <- function(text, lower, upper, n = 5000) {
    prior <- parse_stan_prior(text, n_class = 4)
    x <- sample_prior(n, prior, lower = lower, upper = upper)
    expect_length(x, n)
    expect_true(all(x >= lower & x <= upper), info = text)

    dist <- stan_distributions()[[prior$name]]
    args <- unlist(prior$args)
    bounds <- dist$p(c(lower, upper), args, upper = FALSE)
    p <- (dist$p(x, args, upper = FALSE) - bounds[1]) / diff(bounds)
    stats::ks.test(p, "punif")$p.value
  }

  for (text in c(
    "normal(1, 2)",
    "lognormal(0, 1)",
    "student_t(3, 1, 2)",
    "cauchy(1, 2)",
    "logistic(1, 2)",
    "double_exponential(1, 2)",
    "uniform(0, 3)",
    "gamma(2, 3)",
    "inv_gamma(3, 2)",
    "exponential(2)",
    "chi_square(4)",
    "weibull(2, 3)"
  )) {
    expect_gt(ks(text, lower = -Inf, upper = Inf), 1e-4)
    expect_gt(ks(text, lower = 0, upper = Inf), 1e-4)
    expect_gt(ks(text, lower = 0.5, upper = 2), 1e-4)
  }
  for (text in c("beta(5, 25)", "beta_proportion(0.4, 5)")) {
    expect_gt(ks(text, lower = 0, upper = 1), 1e-4)
    expect_gt(ks(text, lower = 0.2, upper = 0.5), 1e-4)
  }
})

test_that("samples are accurate far from the center of the distribution", {
  set.seed(1213)
  prior <- parse_stan_prior("normal(-20, 1)", n_class = 4)
  x <- sample_prior(5000, prior, lower = 0)
  expect_true(all(x >= 0 & is.finite(x)))
  # mean of a truncated normal, with upper tail probabilities
  expect_equal(
    mean(x),
    -20 + dnorm(20) / pnorm(20, lower.tail = FALSE),
    tolerance = 0.05
  )

  expect_error(
    sample_prior(
      1,
      parse_stan_prior("uniform(-2, -1)", n_class = 4),
      lower = 0
    ),
    "no probability between the bounds"
  )
})

test_that("dirichlet samples are correct", {
  set.seed(1213)
  alpha <- c(1, 2, 5)
  x <- sample_dirichlet(20000, alpha)
  expect_equal(dim(x), c(20000, 3))
  expect_equal(rowSums(x), rep(1, 20000))
  expect_equal(colMeans(x), alpha / 8, tolerance = 0.02)
  expect_equal(
    apply(x, 2, var),
    alpha * (8 - alpha) / (8^2 * 9),
    tolerance = 0.05
  )

  expect_equal(dim(sample_dirichlet(1, alpha)), c(1, 3))
  small <- sample_dirichlet(100, rep(0.0001, 4))
  expect_false(anyNA(small))
  expect_equal(rowSums(small), rep(1, 100))
})
