test_that("generated data has the expected structure", {
  skip_if_no_dcmstan()
  set.seed(1213)

  spec <- test_spec()
  sim <- generate_dcm_data(spec, n_respondents = 50, n_datasets = 3)
  expect_s3_class(sim, "tbl_df")
  expect_named(sim, c("dataset", "data", "true_profiles", "true_parameters",
                      "true_structural"))
  expect_identical(sim$dataset, 1:3)

  for (i in 1:3) {
    data <- sim$data[[i]]
    expect_s3_class(data, "tbl_df")
    expect_named(data, c("resp_id", paste0("q_", 1:7)))
    expect_identical(data$resp_id, 1:50)
    expect_true(all(vapply(data, is.integer, logical(1))))
    expect_true(all(unlist(data[, -1]) %in% 0:1))

    profiles <- sim$true_profiles[[i]]
    expect_s3_class(profiles, "tbl_df")
    expect_named(profiles, c("resp_id", paste0("skill", 1:3)))
    expect_identical(profiles$resp_id, 1:50)
    expect_true(all(unlist(profiles[, -1]) %in% 0:1))

    params <- sim$true_parameters[[i]]
    expect_s3_class(params, "tbl_df")
    expect_named(params, c("question", "type", "attributes", "coefficient",
                           "value"))
    model_params <- dcmstan::get_parameters(spec)$coefficient
    expect_setequal(
      params$coefficient,
      c(setdiff(model_params, "Vc"), paste0("Vc[", 1:8, "]"))
    )
    expect_false(anyNA(params$value))

    strc <- sim$true_structural[[i]]
    expect_s3_class(strc, "tbl_df")
    expect_named(strc, c(paste0("skill", 1:3), "class_probability"))
    expect_equal(nrow(strc), 8)
    expect_equal(sum(strc$class_probability), 1)
    expect_equal(
      strc$class_probability,
      params$value[match(paste0("Vc[", 1:8, "]"), params$coefficient)]
    )
  }

  # each data set has its own parameter values and respondents
  expect_false(any(
    sim$true_parameters[[1]]$value == sim$true_parameters[[2]]$value
  ))
  expect_false(identical(sim$true_profiles[[1]], sim$true_profiles[[2]]))
})

test_that("all models can be used to generate data", {
  skip_if_no_dcmstan()
  skip_on_cran()
  set.seed(1213)

  for (meas in names(measurement_models())) {
    spec <- test_spec(measurement_models()[[meas]], dcmstan::independent())
    sim <- generate_dcm_data(spec, n_respondents = 5)
    expect_equal(dim(sim$data[[1]]), c(5, 8), info = meas)
    expect_named(sim$true_parameters[[1]],
                 c("question", "type", "attributes", "coefficient", "value"),
                 info = meas)
  }
  for (strc in names(structural_models())) {
    spec <- test_spec(dcmstan::dina(), structural_models()[[strc]])
    sim <- generate_dcm_data(spec, n_respondents = 5)
    expect_equal(dim(sim$data[[1]]), c(5, 8), info = strc)
    expect_equal(
      sim$true_structural[[1]][, 1:3],
      dcmstan::create_profiles(spec),
      info = strc
    )
  }
})

test_that("small data sets and q-matrices work", {
  skip_if_no_dcmstan()

  sim <- generate_dcm_data(test_spec(), n_respondents = 1)
  expect_equal(dim(sim$data[[1]]), c(1, 8))
  expect_equal(dim(sim$true_profiles[[1]]), c(1, 4))

  # one item, one attribute, and no identifier
  qmatrix <- data.frame(skill = 1)
  spec <- test_spec(dcmstan::dina(), qmatrix = qmatrix, identifier = NULL)
  for (n in c(1, 10)) {
    sim <- generate_dcm_data(spec, n_respondents = n)
    expect_named(sim$data[[1]], c("resp_id", "1"))
    expect_equal(nrow(sim$data[[1]]), n)
    expect_named(sim$true_profiles[[1]], c("resp_id", "skill"))
    expect_equal(names(sim$true_parameters[[1]])[1], "item_id")
  }
})

test_that("responses are generated from the true parameters", {
  skip_if_no_dcmstan()
  set.seed(1213)

  spec <- test_spec(
    dcmstan::dina(),
    dcmstan::hdcm("skill1 -> skill2 -> skill3"),
    priors = dcmstan::prior("dirichlet(rep_vector(10, C))",
                            type = "structural")
  )
  sim <- generate_dcm_data(spec, n_respondents = 50000)
  data <- sim$data[[1]]
  profiles <- sim$true_profiles[[1]]
  params <- sim$true_parameters[[1]]
  strc <- sim$true_structural[[1]]
  expect_equal(nrow(strc), 4)

  # only profiles that are consistent with the hierarchy are included
  label <- \(x) paste0(x$skill1, x$skill2, x$skill3)
  observed <- prop.table(table(label(profiles)))
  expect_setequal(names(observed), c("000", "100", "110", "111"))
  expect_equal(as.vector(observed[label(strc)]), strc$class_probability,
               tolerance = 0.03)

  # q_5 measures skill1 and skill3
  mastery <- profiles$skill1 == 1 & profiles$skill3 == 1
  value <- \(x) params$value[params$coefficient == x]
  expect_equal(mean(data$q_5[mastery]), 1 - value("slip[5]"), tolerance = 0.03)
  expect_equal(mean(data$q_5[!mastery]), value("guess[5]"), tolerance = 0.05)
})

test_that("results are reproducible", {
  skip_if_no_dcmstan()

  spec <- test_spec(structural = dcmstan::bayesnet())
  set.seed(1213)
  sim1 <- generate_dcm_data(spec, n_respondents = 20, n_datasets = 2)
  set.seed(1213)
  sim2 <- generate_dcm_data(spec, n_respondents = 20, n_datasets = 2)
  expect_identical(sim1, sim2)
})

test_that("generated data can be used to estimate the model", {
  skip_if_no_dcmstan()

  spec <- test_spec()
  data <- generate_dcm_data(spec, n_respondents = 20)$data[[1]]
  stan_data <- dcmstan::stan_data(spec, data = data, identifier = "resp_id")
  expect_equal(stan_data$R, 20)
  expect_equal(stan_data$N, 20 * 7)
  expect_equal(stan_data$y, as.vector(t(as.matrix(data[, -1]))))

  spec <- test_spec(qmatrix = test_qmatrix()[, -1], identifier = NULL)
  data <- generate_dcm_data(spec, n_respondents = 20)$data[[1]]
  stan_data <- dcmstan::stan_data(spec, data = data, identifier = "resp_id")
  expect_equal(stan_data$N, 20 * 7)
})

test_that("attribute names are preserved", {
  skip_if_no_dcmstan()

  spec <- test_spec(
    qmatrix = test_qmatrix(2, att_names = c("skill__a", "skill__b"))
  )
  sim <- generate_dcm_data(spec, n_respondents = 5)
  expect_named(sim$true_profiles[[1]], c("resp_id", "skill__a", "skill__b"))
  params <- sim$true_parameters[[1]]
  expect_equal(params$attributes[params$coefficient == "l3_212"],
               "skill__a__skill__b")
})

test_that("invalid inputs give an error", {
  skip_if_no_dcmstan()

  expect_error(generate_dcm_data("lcdm", 10), "must be a model specification")
  expect_error(generate_dcm_data(dcmstan::lcdm(), 10),
               "must be a model specification")
  expect_error(generate_dcm_data(test_spec(), 0), "n_respondents")
  expect_error(generate_dcm_data(test_spec(), 10.5), "n_respondents")
  expect_error(generate_dcm_data(test_spec(), 10, n_datasets = 0),
               "n_datasets")

  spec <- test_spec(
    priors = dcmstan::prior("skew_normal(0, 1, 2)", type = "intercept")
  )
  expect_error(generate_dcm_data(spec, 10), "Supported distributions")

  qmatrix <- test_qmatrix()
  qmatrix$question[2] <- "resp_id"
  expect_error(generate_dcm_data(test_spec(qmatrix = qmatrix), 10),
               "name of an item")
  spec <- test_spec(
    qmatrix = test_qmatrix(2, att_names = c("a", "class_probability"))
  )
  expect_error(generate_dcm_data(spec, 10), "name of an attribute")

  qmatrix <- test_qmatrix()
  names(qmatrix)[1] <- "value"
  spec <- test_spec(qmatrix = qmatrix, identifier = "value")
  expect_error(generate_dcm_data(spec, 10), "name of the item identifier")
})
