test_that("DLM data follows expected structure", {
  linkage_levels <- c("ip", "dp", "pp", "tr", "sc")

  # dlm data -----
  expect_identical(ncol(dlm_data), 34L + 1L)
  expect_identical(nrow(dlm_data), 1101L)
  expect_true(colnames(dlm_data)[1] == "student_id")
  expect_all_true(grepl("^[0-9]{5}$", colnames(dlm_data)[-1]))
  expect_all_true(grepl("^[0-9]{7}$", dlm_data$student_id))
  expect_identical(anyDuplicated(dlm_data$student_id), 0L)

  for (i in 2:ncol(dlm_data)) {
    expect_true(all(dlm_data[[i]] %in% c(0L, 1L, NA_integer_)))
  }

  # dlm qmatrix -----
  expect_identical(ncol(dlm_qmatrix), 5L + 1L)
  expect_identical(nrow(dlm_qmatrix), 34L)
  expect_identical(nrow(dlm_qmatrix), ncol(dlm_data) - 1L)
  expect_identical(colnames(dlm_qmatrix), c("item_id", linkage_levels))
  expect_all_true(grepl("^[0-9]{5}$", dlm_qmatrix$item_id))
  expect_identical(dlm_qmatrix$item_id, colnames(dlm_data)[2:35])

  for (i in 2:ncol(dlm_qmatrix)) {
    expect_true(all(dlm_qmatrix[[i]] %in% c(0L, 1L)))
  }

  # each item measures exactly one linkage level
  expect_all_true(rowSums(dlm_qmatrix[linkage_levels]) == 1)

  # all students were assessed on multiple linkage levels
  levels_tested <- vapply(
    linkage_levels,
    \(x) {
      items <- dlm_qmatrix$item_id[dlm_qmatrix[[x]] == 1L]
      rowSums(!is.na(dlm_data[items])) > 0
    },
    logical(nrow(dlm_data))
  )
  expect_all_true(rowSums(levels_tested) >= 2)

  # dlm students -----
  demographics <- c("gender", "race", "hispanic", "esol")
  expect_identical(ncol(dlm_students), 6L)
  expect_identical(nrow(dlm_students), 1101L)
  expect_identical(
    colnames(dlm_students),
    c("student_id", demographics, "final_band")
  )
  expect_setequal(dlm_students$student_id, dlm_data$student_id)
  expect_identical(anyDuplicated(dlm_students$student_id), 0L)
  expect_setequal(levels(dlm_students$gender), c("Male", "Female"))
  expect_setequal(
    levels(dlm_students$race),
    c(
      "White",
      "African American",
      "Two or More Races",
      "Asian",
      "American Indian"
    )
  )
  expect_setequal(levels(dlm_students$hispanic), c("No", "Yes"))
  expect_setequal(
    levels(dlm_students$esol),
    c("Not EL eligible or monitored", "EL eligible or monitored")
  )
  expect_identical(
    levels(dlm_students$final_band),
    c("Foundational", "Band 1", "Band 2", "Band 3")
  )
  expect_false(anyNA(dlm_students$final_band))

  # demographic combinations are suppressed to groups of at least 10
  group_sizes <- table(do.call(paste, c(dlm_students[demographics], sep = "|")))
  expect_true(min(group_sizes) >= 10)
})
