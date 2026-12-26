attributes <- c("songwriting", "production", "vocals")

test_that("Taylor data follows expected structure", {
  # taylor data
  expect_identical(ncol(taylor_data), 21L + 1L)
  expect_identical(nrow(taylor_data), 913L)
  expect_identical(colnames(taylor_data), c("album", 1:21))
  expect_type(taylor_data$album, "character")
  expect_false(anyNA(taylor_data$album))
  expect_identical(anyDuplicated(taylor_data$album), 0L)

  for (i in 2:ncol(taylor_data)) {
    expect_true(all(taylor_data[[i]] %in% c(0L, 1L)))
  }

  # taylor swift albums are listed first
  expect_identical(taylor_data$album[1], "Taylor Swift")
  expect_identical(taylor_data$album[16], "The Life of a Showgirl")

  # each album has its own respondent
  expect_identical(anyDuplicated(taylor_data[1:16, -1]), 0L)

  # taylor qmatrix
  expect_identical(ncol(taylor_qmatrix), 3L + 1L)
  expect_identical(nrow(taylor_qmatrix), 21L)
  expect_identical(colnames(taylor_qmatrix), c("item", attributes))
  expect_identical(taylor_qmatrix$item, colnames(taylor_data)[-1])

  for (i in 2:ncol(taylor_qmatrix)) {
    expect_true(all(taylor_qmatrix[[i]] %in% c(0L, 1L)))
  }
  expect_all_true(rowSums(taylor_qmatrix[attributes]) %in% 1:2)
})
