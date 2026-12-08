

test_that("candidate is added to an empty archive", {

  archive <- list(
    archive_summary = matrix(numeric(0), nrow = 0, ncol = 2),
    archive_weights = matrix(numeric(0), nrow = 0, ncol = 3)
  )

  result <- clean_archive(
    summary = c(x = 1, y = 2),
    wts = c(0.2, 0.3, 0.5),
    archive = archive
  )

  expect_equal(result$archive_summary, matrix(c(1, 2), nrow = 1))
  expect_equal(result$archive_weights, matrix(c(0.2, 0.3, 0.5), nrow = 1))
})


test_that("candidate is added when it is not dominated", {

  archive <- list(
    archive_summary = matrix(
      c(1, 3,
        3, 1),
      ncol = 2,
      byrow = TRUE
    ),
    archive_weights = matrix(
      c(0.1, 0.2,
        0.3, 0.4),
      ncol = 2,
      byrow = TRUE
    )
  )

  result <- clean_archive(
    summary = c(2, 2),
    wts = c(0.5, 0.5),
    archive = archive
  )

  # ensure new result was added
  expect_equal(nrow(result$archive_summary), 3)
  expect_equal(nrow(result$archive_weights), 3)

  # check that added values are correct
  expect_equal(
    result$archive_summary[3, ],
    c(2, 2)
  )
  expect_equal(
    result$archive_weights[3, ],
    c(0.5, 0.5)
  )
})


test_that("candidate is rejected when dominated by an archived solution", {

  archive <- list(
    archive_summary = matrix(
      c(3, 3,
        2, 4),
      ncol = 2,
      byrow = TRUE
    ),
    archive_weights = matrix(
      c(0.1, 0.2,
        0.3, 0.4),
      ncol = 2,
      byrow = TRUE
    )
  )

  result <- clean_archive(
    summary = c(2, 2),
    wts = c(0.5, 0.5),
    archive = archive
  )

  expect_equal(result, archive)
})


test_that("candidate replaces archived solutions that it dominates", {

  archive <- list(
    archive_summary = matrix(
      c(1, 1,
        2, 1,
        1, 2),
      ncol = 2,
      byrow = TRUE
    ),
    archive_weights = matrix(
      c(0.1, 0.2,
        0.3, 0.4,
        0.5, 0.6),
      ncol = 2,
      byrow = TRUE
    )
  )

  result <- clean_archive(
    summary = c(3, 3),
    wts = c(0.7, 0.8),
    archive = archive
  )

  expect_equal(
    result$archive_summary,
    matrix(c(3, 3), nrow = 1)
  )

  expect_equal(
    result$archive_weights,
    matrix(c(0.7, 0.8), nrow = 1)
  )
})


test_that("candidate removes only the archived solutions it dominates", {

  archive <- list(
    archive_summary = matrix(
      c(1, 1,
        2, 4,
        4, 2),
      ncol = 2,
      byrow = TRUE
    ),
    archive_weights = matrix(
      c(0.1, 0.1,
        0.2, 0.2,
        0.3, 0.3),
      ncol = 2,
      byrow = TRUE
    )
  )

  result <- clean_archive(
    summary = c(3, 3),
    wts = c(0.9, 0.9),
    archive = archive
  )

  expect_equal(
    result$archive_summary,
    matrix(
      c(2, 4,
        4, 2,
        3, 3),
      ncol = 2,
      byrow = TRUE
    )
  )

  expect_equal(
    result$archive_weights,
    matrix(
      c(0.2, 0.2,
        0.3, 0.3,
        0.9, 0.9),
      ncol = 2,
      byrow = TRUE
    )
  )
})


test_that("exact duplicate candidates are not added", {

  archive <- list(
    archive_summary = matrix(
      c(1, 2,
        3, 1),
      ncol = 2,
      byrow = TRUE
    ),
    archive_weights = matrix(
      c(0.1, 0.2,
        0.3, 0.4),
      ncol = 2,
      byrow = TRUE
    )
  )

  result <- clean_archive(
    summary = c(1, 2),
    wts = c(0.9, 0.9),
    archive = archive
  )

  expect_equal(result, archive)
})


test_that("candidate equal in one objective is not considered dominated", {

  archive <- list(
    archive_summary = matrix(
      c(2, 1),
      nrow = 1
    ),
    archive_weights = matrix(
      c(0.1, 0.2),
      nrow = 1
    )
  )

  result <- clean_archive(
    summary = c(2, 2),
    wts = c(0.3, 0.4),
    archive = archive
  )

  expect_equal(nrow(result$archive_summary), 1)
  expect_equal(result$archive_summary[1, ], c(2, 2))
  expect_equal(result$archive_weights[1, ], c(0.3, 0.4))
})


test_that("row names are removed from the returned archive", {

  archive <- list(
    archive_summary = matrix(
      c(1, 3,
        3, 1),
      ncol = 2,
      byrow = TRUE,
      dimnames = list(c("a", "b"), c("x", "y"))
    ),
    archive_weights = matrix(
      c(0.1, 0.2,
        0.3, 0.4),
      ncol = 2,
      byrow = TRUE,
      dimnames = list(c("a", "b"), c("w1", "w2"))
    )
  )

  result <- clean_archive(
    summary = c(2, 2),
    wts = c(0.5, 0.5),
    archive = archive
  )

  expect_null(rownames(result$archive_summary))
  expect_null(rownames(result$archive_weights))
})


test_that("list summaries are coerced to numeric vectors", {

  archive <- list(
    archive_summary = matrix(numeric(0), nrow = 0, ncol = 2),
    archive_weights = matrix(numeric(0), nrow = 0, ncol = 2)
  )

  result <- clean_archive(
    summary = list(x = 1, y = 2),
    wts = c(0.5, 0.5),
    archive = archive
  )

  expect_equal(result$archive_summary, matrix(c(1, 2), nrow = 1))
})
