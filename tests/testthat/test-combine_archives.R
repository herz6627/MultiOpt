
test_that("combines two archives", {

  archive1 <- list(
    archive_summary = data.frame(
      trait1 = c(1, 3),
      trait2 = c(4, 2)
    ),
    archive_weights = matrix(
      c(1, 0, 0, 1),
      nrow = 2
    )
  )

  archive2 <- list(
    archive_summary = data.frame(
      trait1 = c(2, 4),
      trait2 = c(3, 1)
    ),
    archive_weights = matrix(
      c(0.5, 0.5, 0.2, 0.8),
      nrow = 2
    )
  )

  out <- combine_archives(archive1, archive2)

  expect_equal(nrow(out$archive_summary), 4)
  expect_equal(nrow(out$archive_weights), 4)
  expect_equal(ncol(out$archive_summary), 2)
})


test_that("removes dominated solutions", {

  archive1 <- list(
    archive_summary = data.frame(
      trait1 = c(1, 2),
      trait2 = c(1, 2)
    ),
    archive_weights = matrix(
      c(1, 0, 0, 1),
      nrow = 2
    )
  )

  archive2 <- list(
    archive_summary = data.frame(
      trait1 = 3,
      trait2 = 3
    ),
    archive_weights = matrix(c(0.5, 0.5), nrow = 1)
  )

  out <- combine_archives(archive1, archive2)

  expect_equal(
    out$archive_summary,
    data.frame(
      trait1 = 3,
      trait2 = 3
    )
  )

  expect_equal(
    out$archive_weights,
    archive2$archive_weights
  )
})


test_that("combining archives is independent of archive order", {

  archive1 <- list(
    archive_summary = data.frame(
      trait1 = c(1, 3),
      trait2 = c(3, 1)
    ),
    archive_weights = diag(2)
  )

  archive2 <- list(
    archive_summary = data.frame(
      trait1 = c(2, 4),
      trait2 = c(4, 2)
    ),
    archive_weights = diag(2)
  )

  out1 <- combine_archives(archive1, archive2)
  out2 <- combine_archives(archive2, archive1)

  expect_equal(
    out1$archive_summary,
    out2$archive_summary
  )

  expect_equal(
    out1$archive_weights,
    out2$archive_weights
  )
})


test_that("preserves the archive structure", {

  archive1 <- list(
    archive_summary = data.frame(
      trait1 = c(1, 2),
      trait2 = c(2, 1)
    ),
    archive_weights = matrix(c(1, 0, 0, 1), nrow = 2),
    extra_info = "test"
  )

  archive2 <- list(
    archive_summary = data.frame(
      trait1 = 3,
      trait2 = 3
    ),
    archive_weights = matrix(c(0.5, 0.5), nrow = 1),
    extra_info = "other"
  )

  out <- combine_archives(archive1, archive2)

  expect_true(all(c(
    "archive_summary",
    "archive_weights",
    "extra_info"
  ) %in% names(out)))

  expect_equal(out$extra_info, archive1$extra_info)
})


test_that("handles a single-solution archive", {

  archive1 <- list(
    archive_summary = data.frame(
      trait1 = 1,
      trait2 = 2
    ),
    archive_weights = matrix(c(1, 0), nrow = 1)
  )

  archive2 <- list(
    archive_summary = data.frame(
      trait1 = 2,
      trait2 = 1
    ),
    archive_weights = matrix(c(0, 1), nrow = 1)
  )

  out <- combine_archives(archive1, archive2)

  expect_equal(nrow(out$archive_summary), 2)
  expect_equal(nrow(out$archive_weights), 2)
})


test_that("all solution non-dominated", {

  archive1 <- list(
    archive_summary = data.frame(
      trait1 = c(1, 3),
      trait2 = c(4, 2)
    ),
    archive_weights = diag(2)
  )

  archive2 <- list(
    archive_summary = data.frame(
      trait1 = c(2, 4),
      trait2 = c(3, 1)
    ),
    archive_weights = diag(2)
  )

  out <- combine_archives(archive1, archive2)

  expect_equal(nrow(out$archive_summary), 4)
  expect_equal(nrow(out$archive_weights), 4)
})
