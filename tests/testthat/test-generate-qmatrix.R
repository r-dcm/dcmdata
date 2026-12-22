attribute_matrix <- function(qmatrix) {
  unname(as.matrix(qmatrix[, names(qmatrix) != "item"]))
}

test_that("Q-matrix has the expected structure", {
  set.seed(1213)

  qmatrix <- generate_qmatrix(n_items = 20, n_attributes = 4)
  expect_s3_class(qmatrix, "tbl_df")
  expect_named(qmatrix, c("item", paste0("att", 1:4)))
  expect_identical(qmatrix$item, paste0("item_", 1:20))
  expect_true(all(vapply(qmatrix[, -1], is.integer, logical(1))))

  qmatrix <- attribute_matrix(qmatrix)
  expect_true(all(qmatrix %in% 0:1))
  expect_identical(qmatrix[1:4, ], diag(1L, 4))
  expect_setequal(rowSums(qmatrix), 1:2)
})

test_that("number of single-attribute items is exact or a minimum", {
  set.seed(1213)

  for (i in 1:20) {
    # each attribute is the target of 3 items that measure 2 or 3 attributes
    exact <- attribute_matrix(
      generate_qmatrix(15, 3, n_single = 2, prob_attributes = c(0, 0.8, 0.2))
    )
    expect_identical(exact[1:6, ], diag(1L, 3)[rep(1:3, each = 2), ])
    expect_true(all(rowSums(exact[7:15, ]) %in% 2:3))
    expect_true(all(exact[cbind(7:15, rep(1:3, each = 3))] == 1))

    minimum <- attribute_matrix(
      generate_qmatrix(15, 3, n_single = 2, prob_attributes = c(0.5, 0.5))
    )
    expect_identical(minimum[1:6, ], diag(1L, 3)[rep(1:3, each = 2), ])
    expect_true(all(colSums(minimum[rowSums(minimum) == 1, ]) >= 2))
  }

  extra_single <- attribute_matrix(
    generate_qmatrix(50, 3, n_single = 2, prob_attributes = c(0.5, 0.5))
  )
  expect_gt(sum(rowSums(extra_single) == 1), 6)
})

test_that("number of attributes follows the probabilities", {
  set.seed(1213)

  n_measured <- function(...) {
    qmatrix <- generate_qmatrix(10000, 4, n_single = 0, ...)
    tabulate(rowSums(attribute_matrix(qmatrix)), nbins = 4) / 10000
  }

  expect_equal(n_measured(), c(0.5, 0.5, 0, 0), tolerance = 0.03)
  expect_equal(n_measured(max_attributes = 1), c(1, 0, 0, 0))
  expect_equal(n_measured(max_attributes = 4), rep(0.25, 4), tolerance = 0.05)
  expect_equal(
    n_measured(prob_attributes = c(0, 0.8, 0.2)),
    c(0, 0.8, 0.2, 0),
    tolerance = 0.03
  )
  expect_equal(
    n_measured(prob_attributes = c(0.1, 0.2, 0.3, 0.4)),
    c(0.1, 0.2, 0.3, 0.4),
    tolerance = 0.05
  )
})

test_that("additional attributes are equally likely", {
  set.seed(1213)

  items <- draw_items(
    rep(2, 10000),
    n_attributes = 4,
    prob = c(0, 1),
    min_items = 0
  )
  expect_equal(colMeans(items), c(1 / 3, 1, 1 / 3, 1 / 3), tolerance = 0.05)
})

test_that("target attributes are divided evenly", {
  set.seed(1213)

  expect_identical(assign_targets(6, 3), rep(1:3, each = 2))
  expect_length(assign_targets(0, 3), 0)

  targets <- replicate(1000, tabulate(assign_targets(8, 3), nbins = 3))
  expect_true(all(targets %in% 2:3))
  expect_true(all(colSums(targets) == 8))
  expect_equal(rowMeans(targets == 3), rep(2 / 3, 3), tolerance = 0.1)
})

test_that("minimum number of items is met up to the limit", {
  set.seed(1213)

  designs <- expand.grid(
    n_attributes = 1:5,
    n_single = 0:2,
    n_remaining = c(0, 1, 4, 7, 12),
    max_attributes = 1:3
  )
  designs <- designs[designs$max_attributes <= designs$n_attributes, ]
  designs$n_items <- designs$n_attributes *
    designs$n_single +
    designs$n_remaining
  designs$limit <- designs$n_single +
    (designs$n_remaining * designs$max_attributes) %/% designs$n_attributes
  designs <- designs[designs$n_items > 0, ]

  for (i in seq_len(nrow(designs))) {
    design <- designs[i, ]
    generate <- \(min_items) {
      generate_qmatrix(
        design$n_items,
        design$n_attributes,
        n_single = design$n_single,
        min_items = min_items,
        max_attributes = design$max_attributes
      )
    }

    expect_error(generate(design$limit + 1), "enough items")
    if (design$limit == 0) {
      next
    }

    qmatrix <- attribute_matrix(generate(design$limit))
    expect_equal(dim(qmatrix), c(design$n_items, design$n_attributes))
    expect_gte(min(colSums(qmatrix)), design$limit)
    expect_gte(min(rowSums(qmatrix)), 1)
    expect_lte(max(rowSums(qmatrix)), design$max_attributes)
  }
})

test_that("minimum can be met for large Q-matrices", {
  set.seed(1213)

  qmatrix <- attribute_matrix(
    generate_qmatrix(
      50,
      10,
      n_single = 2,
      min_items = 9,
      prob_attributes = c(0, 0.8, 0.2)
    )
  )
  expect_gte(min(colSums(qmatrix)), 9)
  expect_equal(sum(rowSums(qmatrix) == 1), 20)
  expect_lte(max(rowSums(qmatrix)), 3)
})

test_that("Q-matrix can have one attribute or only single-attribute items", {
  expect_identical(attribute_matrix(generate_qmatrix(4, 1)), matrix(1L, 4, 1))
  expect_identical(
    attribute_matrix(generate_qmatrix(6, 3, n_single = 2)),
    diag(1L, 3)[rep(1:3, each = 2), ]
  )
})

test_that("Q-matrices are reproducible", {
  set.seed(1213)
  first <- generate_qmatrix(30, 5, min_items = 8)
  second <- generate_qmatrix(30, 5, min_items = 8)
  set.seed(1213)
  expect_identical(generate_qmatrix(30, 5, min_items = 8), first)
  expect_false(identical(first, second))
})

test_that("invalid arguments error", {
  expect_error(generate_qmatrix(1.5, 3), "n_items")
  expect_error(generate_qmatrix(10, 0), "n_attributes")
  expect_error(generate_qmatrix(10, 3, n_single = -1), "n_single")
  expect_error(generate_qmatrix(10, 3, min_items = 0), "min_items")
  expect_error(generate_qmatrix(10, 3, max_attributes = 4), "max_attributes")

  expect_error(generate_qmatrix(5, 3, n_single = 2), "at least 6")

  prob_error <- function(prob, regexp, ...) {
    expect_error(generate_qmatrix(10, 3, prob_attributes = prob, ...), regexp)
  }
  prob_error("a", "numeric vector")
  prob_error(numeric(), "numeric vector")
  prob_error(c(0.5, NA), "sum to 1")
  prob_error(c(1.5, -0.5), "sum to 1")
  prob_error(c(0.5, 0.4), "sum to 1")
  prob_error(c(0.5, 0.5), "has 2 values", max_attributes = 3)
  prob_error(rep(0.25, 4), "has 4 values")
})

test_that("redraws are limited", {
  expect_error(
    draw_items(
      rep(1:2, each = 5),
      n_attributes = 2,
      prob = c(1 - 1e-9, 1e-9),
      min_items = 10,
      max_redraws = 10
    ),
    "Could not generate"
  )
})

test_that("generated Q-matrix can be used to generate data", {
  skip_if_no_dcmstan()
  set.seed(1213)

  qmatrix <- generate_qmatrix(12, 3)
  spec <- test_spec(qmatrix = qmatrix, identifier = "item")
  sim <- generate_dcm_data(spec, n_respondents = 20)
  expect_named(sim$data[[1]], c("resp_id", qmatrix$item))
  expect_named(sim$true_profiles[[1]], c("resp_id", paste0("att", 1:3)))
})
