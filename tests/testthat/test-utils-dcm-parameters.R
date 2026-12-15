test_that("parameters match the stan code", {
  skip_if_no_dcmstan()

  for (meas in names(measurement_models())) {
    for (strc in names(structural_models())) {
      info <- paste(meas, strc)
      spec <- test_spec(measurement_models()[[meas]],
                        structural_models()[[strc]])
      params <- dcm_parameters(spec)

      # priors are defined for every parameter in the model
      code <- grep(" ~ ", stan_block(spec, "model"), value = TRUE)
      code <- strsplit(gsub(";$", "", code), " ~ ")
      stan_prior <- vapply(code, `[`, character(1), 2)
      names(stan_prior) <- vapply(code, `[`, character(1), 1)

      expect_setequal(params$coefficient, names(stan_prior))
      expect_equal(
        vapply(params$prior, \(x) x$text, character(1)),
        unname(stan_prior[params$coefficient]),
        info = info
      )

      # bounds are as declared in the model
      code <- grep("^(array\\[.*\\] )?real", stan_block(spec, "parameters"),
                   value = TRUE)
      name <- gsub("^.* ([^ ]+);$", "\\1", code)
      bound <- gsub("^(array\\[.*\\] )?real(<(.*)>)? .*$", "\\3", code)
      stan_bound <- bound[match(gsub("\\[.*$", "", params$coefficient), name)]

      our_bound <- ifelse(
        params$conditional,
        "conditional",
        paste(params$lower, params$upper)
      )
      stan_bound[grepl("min", stan_bound)] <- "conditional"
      stan_bound[is.na(stan_bound) | stan_bound == ""] <- "-Inf Inf"
      stan_bound[stan_bound == "lower=0"] <- "0 Inf"
      stan_bound[stan_bound == "lower=0,upper=1"] <- "0 1"
      expect_equal(our_bound, stan_bound, info = info)
    }
  }
})

test_that("parameters are linked to items and attributes", {
  skip_if_no_dcmstan()

  params <- dcm_parameters(
    test_spec(structural = dcmstan::bayesnet("skill3 -> skill1 -> skill2"))
  )
  row <- \(x) params[params$coefficient == x, ]

  expect_equal(row("l7_0")$item, "q_7")
  expect_equal(row("l7_0")$item_id, 7)
  expect_equal(row("l7_0")$att_id, list(integer()))
  expect_equal(row("l7_223")$attributes, "skill2__skill3")
  expect_equal(row("l7_223")$att_id, list(2:3))
  expect_equal(row("g1_13")$child_id, 1)
  expect_equal(row("g1_13")$att_id, list(3L))
  expect_equal(row("g1_13")$item_id, NA_integer_)

  # without an item identifier
  params <- dcm_parameters(
    test_spec(dcmstan::ncrum(), qmatrix = test_qmatrix()[, -1],
              identifier = NULL)
  )
  expect_equal(nrow(row("rstar_52")), 0)
  expect_equal(row("rstar_53")$item, "5")
  expect_equal(row("rstar_53")$item_id, 5)
  expect_equal(row("rstar_53")$att_id, list(3L))
})

test_that("attribute labels are matched", {
  att_names <- c("a", "b__c", "b", "d", "a__d")
  expect_equal(match_attributes(NA, att_names), integer())
  expect_equal(match_attributes("a", att_names), 1)
  expect_equal(match_attributes("b__c", att_names), 2)
  expect_equal(match_attributes("a__b__c__b", att_names), 1:3)
  expect_equal(match_attributes("b__c__d", att_names), c(2, 4))
  expect_error(match_attributes("z", att_names), "Can't find the attributes")
})

test_that("priors for coefficients take precedence over types", {
  skip_if_no_dcmstan()

  spec <- test_spec(
    priors = c(
      dcmstan::prior("normal(0, 1)", type = "intercept"),
      dcmstan::prior("normal(5, 1)", type = "intercept", coefficient = "l2_0",
                     lower_bound = 4),
      dcmstan::prior("lognormal(0, 1)", type = "maineffect", lower_bound = -2,
                     upper_bound = 3),
      dcmstan::prior("dirichlet(rep_vector(9, C))", type = "structural")
    )
  )
  params <- dcm_parameters(spec)
  row <- \(x) params[params$coefficient == x, ]

  expect_equal(row("l1_0")$prior[[1]]$text, "normal(0, 1)")
  expect_equal(row("l2_0")$prior[[1]]$text, "normal(5, 1)")
  expect_equal(c(row("l2_0")$lower, row("l2_0")$upper), c(4, Inf))
  expect_equal(c(row("l1_11")$lower, row("l1_11")$upper), c(0, 3))
  expect_equal(row("Vc")$prior[[1]]$args, list(rep(9, 8)))

  spec <- test_spec(
    priors = c(
      dcmstan::prior("dirichlet(rep_vector(9, C))", type = "structural"),
      dcmstan::prior("dirichlet(rep_vector(2, C))", type = "structural",
                     coefficient = "Vc")
    )
  )
  params <- dcm_parameters(spec)
  expect_equal(row("Vc")$prior[[1]]$args, list(rep(2, 8)))
})

test_that("priors that don't fit the model are rejected", {
  skip_if_no_dcmstan()

  spec <- test_spec(
    priors = dcmstan::prior("normal(0, 1)", type = "structural")
  )
  expect_error(dcm_parameters(spec), "can't be used for \"Vc\"")

  spec <- test_spec(
    priors = dcmstan::prior("dirichlet(rep_vector(1, C))", type = "intercept")
  )
  expect_error(dcm_parameters(spec), "can't be used for \"l1_0\"")

  spec <- test_spec()
  spec@priors <- dcmstan::default_dcm_priors(dcmstan::lcdm())
  expect_error(dcm_parameters(spec), "no prior for \"Vc\"")
})
