test_that("ACED data follows expected structure", {
  skills <- c(
    "common_ratio",
    "distinguish_types",
    "examples",
    "explicit_rule",
    "extend",
    "model",
    "recursive_rule",
    "table",
    "verbal_rule",
    "visual"
  )
  mini_skills <- c("common_ratio", "examples", "extend", "model", "table")

  # aced data -----
  expect_identical(ncol(aced_data), 63L + 1L)
  expect_identical(nrow(aced_data), 213L)
  expect_true(colnames(aced_data)[1] == "id")
  expect_all_true(grepl("^t[A-Za-z]+[1-3][a-c]$", colnames(aced_data)[-1]))
  expect_all_true(grepl("^S[0-9]{3}$", aced_data$id))
  expect_identical(anyDuplicated(aced_data$id), 0L)
  expect_all_true(rowSums(!is.na(aced_data[-1])) > 0)

  for (i in 2:ncol(aced_data)) {
    expect_true(all(aced_data[[i]] %in% c(0L, 1L, NA_integer_)))
  }

  # aced qmatrix -----
  expect_identical(ncol(aced_qmatrix), 10L + 1L)
  expect_identical(nrow(aced_qmatrix), 63L)
  expect_identical(colnames(aced_qmatrix), c("item", skills))
  expect_identical(aced_qmatrix$item, colnames(aced_data)[-1])

  for (i in 2:ncol(aced_qmatrix)) {
    expect_true(all(aced_qmatrix[[i]] %in% c(0L, 1L)))
  }

  # six skills are measured in isolation, each by six items
  single_skill <- aced_qmatrix[rowSums(aced_qmatrix[skills]) == 1, skills]
  isolated <- setdiff(skills, c("model", "table", "verbal_rule", "visual"))
  expect_identical(nrow(single_skill), 36L)
  expect_all_true(colSums(single_skill[isolated]) == 6)

  # skills match those described by the item names
  name_patterns <- c(
    common_ratio = "CommonRatio",
    distinguish_types = "SolveGeometricProblems",
    examples = "Examples",
    explicit_rule = "Explicit",
    extend = "Extend",
    model = "Model",
    recursive_rule = "RecursiveRule",
    table = "Table",
    verbal_rule = "VerbalRule",
    visual = "Visual"
  )
  for (i in skills) {
    expect_identical(
      aced_qmatrix[[i]] == 1L,
      grepl(name_patterns[[i]], aced_qmatrix$item)
    )
  }

  # aced mini qmatrix -----
  expect_identical(ncol(aced_mini_qmatrix), 5L + 1L)
  expect_identical(nrow(aced_mini_qmatrix), 30L)
  expect_identical(colnames(aced_mini_qmatrix), c("item", mini_skills))

  # mini qmatrix is a subset of the full qmatrix, with no skills dropped from
  # the included items
  mini_rows <- aced_qmatrix$item %in% aced_mini_qmatrix$item
  expect_identical(
    aced_qmatrix[mini_rows, c("item", mini_skills)],
    aced_mini_qmatrix
  )
  expect_all_true(
    rowSums(aced_qmatrix[mini_rows, setdiff(skills, mini_skills)]) == 0
  )

  # aced students -----
  expect_identical(nrow(aced_students), 213L)
  expect_identical(
    colnames(aced_students),
    c("id", "condition", "sequencing", "feedback", "pretest", "posttest")
  )
  expect_identical(aced_students$id, aced_data$id)
  expect_identical(
    c(table(aced_students$condition)),
    c(
      adaptive_elaborated = 71L,
      adaptive_accuracy = 75L,
      linear_elaborated = 67L
    )
  )
  expect_identical(
    as.character(aced_students$condition),
    paste(aced_students$sequencing, aced_students$feedback, sep = "_")
  )
  expect_identical(sum(is.na(aced_students$pretest)), 2L)
  expect_identical(
    is.na(aced_students$pretest),
    is.na(aced_students$posttest)
  )
})
