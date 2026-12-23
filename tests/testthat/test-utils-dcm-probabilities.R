test_that("probabilities match the stan code", {
  skip_if_no_dcmstan()
  skip_on_cran()
  set.seed(1213)

  for (meas in names(measurement_models())) {
    for (strc in names(structural_models())) {
      expect_matches_stan(
        test_spec(measurement_models()[[meas]], structural_models()[[strc]]),
        info = paste(meas, strc)
      )
    }
  }
})

test_that("probabilities match the stan code with one attribute", {
  skip_if_no_dcmstan()
  skip_on_cran()
  set.seed(1213)

  qmatrix <- test_qmatrix(1)[c(1, 1, 1), ]
  qmatrix$question <- paste0("q_", 1:3)
  for (meas in names(measurement_models())) {
    for (strc in c("unconstrained", "independent", "loglinear", "bayesnet")) {
      expect_matches_stan(
        test_spec(
          measurement_models()[[meas]],
          structural_models()[[strc]],
          qmatrix = qmatrix
        ),
        info = paste(meas, strc)
      )
    }
  }
})

test_that("probabilities match the stan code with 10 attributes", {
  skip_if_no_dcmstan()
  skip_on_cran()
  set.seed(1213)

  # names that contain each other, and generic names in a different order
  for (att_names in list(letters[1:10], paste0("att", 10:1))) {
    chain <- paste(att_names, collapse = " -> ")
    qmatrix <- test_qmatrix(10, att_names = att_names, max_att = 2)
    qmatrix <- qmatrix[c(1:10, 11, 19, 55), ]

    expect_matches_stan(
      test_spec(dcmstan::lcdm(), dcmstan::hdcm(chain), qmatrix = qmatrix),
      info = "lcdm, hdcm",
      n = 1
    )
    expect_matches_stan(
      test_spec(dcmstan::ncrum(), dcmstan::bayesnet(chain), qmatrix = qmatrix),
      info = "ncrum, bayesnet",
      n = 1
    )
  }
})

test_that("unknown models give an error", {
  expect_error(
    item_probabilities(NULL, NULL, NULL, NULL, model = "new"),
    "Can't generate data"
  )
  expect_error(
    class_probabilities(NULL, NULL, NULL, NULL, model = "new"),
    "Can't generate data"
  )
})
