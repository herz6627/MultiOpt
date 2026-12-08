

# input validation --------------------------------------------------------


test_that("rand_multiopt requires positive integer n_runs", {

  args <- make_rand_inputs()

  expect_error(
    rand_multiopt(
      n_runs = -1,
      multiopt_args = args,
      verbose = FALSE
    ),
    "`n_runs` must be positive and an integer"
  )

  expect_error(
    rand_multiopt(
      n_runs = 1.5,
      multiopt_args = args,
      verbose = FALSE
    ),
    "`n_runs` must be positive and an integer"
  )

  expect_error(
    rand_multiopt(
      n_runs = 0,
      multiopt_args = args,
      verbose = FALSE
    ),
    "`n_runs` must be positive and an integer"
  )
})


# input validation --------------------------------------------------------

test_that("rand_multiopt requires positive integer n_runs", {

  args <- make_rand_inputs()

  expect_error(
    rand_multiopt(
      n_runs = -1,
      multiopt_args = args,
      verbose = FALSE
    ),
    "`n_runs` must be positive and an integer"
  )

  expect_error(
    rand_multiopt(
      n_runs = 1.5,
      multiopt_args = args,
      verbose = FALSE
    ),
    "`n_runs` must be positive and an integer"
  )

  expect_error(
    rand_multiopt(
      n_runs = 0,
      multiopt_args = args,
      verbose = FALSE
    ),
    "`n_runs` must be positive and an integer"
  )
})


# check output structure --------------------------------------------------
test_that("rand_multiopt returns the expected output structure", {

  args <- make_rand_inputs()

  set.seed(123)

  out <- rand_multiopt(
    n_runs = 3,
    multiopt_args = args,
    verbose = FALSE
  )

  expect_type(out, "list")

  expect_named(
    out,
    c("measure_summaries", "individs_selected", "archive")
  )

  expect_null(out$archive)

  expect_true(is.matrix(out$measure_summaries))
  expect_true(is.matrix(out$individs_selected))

  expect_equal(dim(out$measure_summaries), c(3, 2))
  expect_equal(dim(out$individs_selected), c(3, 5))
})


# confirm replicates ------------------------------------------------------
test_that("rand_multiopt runs the requested number of replicates", {

  args <- make_rand_inputs()

  for (n in c(1, 2, 5)) {

    set.seed(123)

    out <- rand_multiopt(
      n_runs = n,
      multiopt_args = args,
      verbose = FALSE
    )

    expect_equal(nrow(out$measure_summaries), n)
    expect_equal(nrow(out$individs_selected), n)
  }
})


# check weights -----------------------------------------------------------

test_that("rand_multiopt returns valid selection weights", {

  args <- make_rand_inputs()

  set.seed(123)

  out <- rand_multiopt(
    n_runs = 5,
    multiopt_args = args,
    verbose = FALSE
  )

  w <- out$individs_selected

  expect_equal(ncol(w), 5)

  expect_true(all(w >= 0))
  expect_true(all(w <= 1))

  expect_equal(
    rowSums(w),
    rep(2, 5)
  )
})


# check measures -----------------------------------------------------------

test_that("rand_multiopt returns objective values consistent with selected weights", {

  args <- make_rand_inputs()

  set.seed(123)

  out <- rand_multiopt(
    n_runs = 5,
    multiopt_args = args,
    verbose = FALSE
  )

  w <- out$individs_selected

  expected1 <- as.numeric(
    w %*% as.matrix(args$trait_list$trait1)
  ) / rowSums(w)

  expected2 <- as.numeric(
    w %*% as.matrix(args$trait_list$trait2)
  ) / rowSums(w)

  expect_equal(
    as.numeric(out$measure_summaries[, "trait1"]),
    expected1
  )

  expect_equal(
    as.numeric(out$measure_summaries[, "trait2"]),
    expected2
  )
})


# archive -----------------------------------------------------------------
test_that("rand_multiopt returns NULL archive when nda is FALSE", {

  args <- make_rand_inputs(nda = FALSE)

  set.seed(123)

  out <- rand_multiopt(
    n_runs = 3,
    multiopt_args = args,
    verbose = FALSE
  )

  expect_null(out$archive)
})


test_that("rand_multiopt combines archives when nda is TRUE", {

  args <- make_rand_inputs(nda = TRUE)

  set.seed(123)

  out <- rand_multiopt(
    n_runs = 3,
    multiopt_args = args,
    verbose = FALSE
  )

  expect_type(out$archive, "list")

  expect_named(
    out$archive,
    c("archive_summary", "archive_weights")
  )

  expect_true(nrow(out$archive$archive_summary) >= 1)

  expect_equal(
    nrow(out$archive$archive_summary),
    nrow(out$archive$archive_weights)
  )

  expect_equal(
    ncol(out$archive$archive_summary),
    2
  )

  expect_equal(
    colnames(out$archive$archive_summary),
    names(args$trait_list)
  )
})


test_that("rand_multiopt archive contains solutions from the replicates", {

  args <- make_rand_inputs(nda = TRUE)

  set.seed(123)

  out <- rand_multiopt(
    n_runs = 3,
    multiopt_args = args,
    verbose = FALSE
  )

  # All archived solutions should have valid weights
  expect_true(all(out$archive$archive_weights >= 0))
  expect_true(all(out$archive$archive_weights <= 1))

  # All archived solutions should maintain the target selection
  expect_equal(
    rowSums(out$archive$archive_weights),
    rep(2, nrow(out$archive$archive_weights))
  )
})


# parallel ----------------------------------------------------------------
# using future::plan(sequential) rather than launching multiple workers
# still tests parallel branch of your function without the overhead of separate R sessions
test_that("rand_multiopt runs with parallel execution", {

  args <- make_rand_inputs()

  old_plan <- future::plan()
  on.exit(future::plan(old_plan), add = TRUE)

  future::plan(future::sequential)

  set.seed(123)

  out <- rand_multiopt(
    n_runs = 3,
    multiopt_args = args,
    parallel = TRUE,
    verbose = FALSE
  )

  expect_equal(dim(out$measure_summaries), c(3, 2))
  expect_equal(dim(out$individs_selected), c(3, 5))
  expect_null(out$archive)
})



