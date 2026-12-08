

# Input validation -------------------------------------------------------

test_that("multiopt_sa requires n_t or initial_weights", {

  x <- make_sa_inputs()

  expect_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_t = NULL,
      initial_weights = NULL,
      verbose = FALSE
    ),
    "Either 'n_t' or 'initial_weights' must be provided"
  )
})


test_that("multiopt_sa accepts initial_weights without n_t", {

  x <- make_sa_inputs()

  expect_no_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      initial_weights = c(1, 1, 0, 0, 0),
      max_steps = 5,
      verbose = FALSE
    )
  )
})


test_that("multiopt_sa checks consistency of n_t and initial_weights", {

  x <- make_sa_inputs()

  expect_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_t = 3, # 3 pop
      initial_weights = c(1, 1, 0, 0, 0), # 2 weights
      verbose = FALSE
    ),
    "Conflict in number of target individuals"
  )
})


test_that("multiopt_sa rejects n_t larger than number of individuals", {

  x <- make_sa_inputs()

  expect_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_t = 6,
      verbose = FALSE
    ),
    "'n_t' is larger than the number of individuals"
  )
})


test_that("multiopt_sa requires measure functions", {

  x <- make_sa_inputs()

  x$measure_list$trait1 <- "weighted_mean_of_vector"

  expect_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_t = 2,
      verbose = FALSE
    ),
    "All supplied measures must be functions"
  )
})


test_that("multiopt_sa requires matching list lengths", {

  x <- make_sa_inputs()

  x$measure_args_list <- list(trait1 = NULL)

  expect_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_t = 2,
      verbose = FALSE
    ),
    "do not have same lengths"
  )
})


test_that("multiopt_sa requires matching list names", {

  x <- make_sa_inputs()

  names(x$measure_list) <- c("trait1", "trait3")

  expect_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_t = 2,
      verbose = FALSE
    ),
    "must contain the same names"
  )
})


test_that("multiopt_sa rejects NA initial objective values", {

  x <- make_sa_inputs()

  x$measure_list$trait1 <- function(v, w) NA_real_

  expect_error(
    multiopt_sa(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_t = 2,
      verbose = FALSE
    ),
    "Initial measure value is NA or NULL"
  )
})


# Basic optimization -----------------------------------------------------

test_that("multiopt_sa returns the expected output structure", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    verbose = FALSE
  )

  expect_type(out, "list")

  expect_named(
    out,
    c("final_selection", "chain", "archive")
  )

  expect_named(
    out$final_selection,
    c("measure_summary", "individs_selected")
  )

  expect_null(out$archive)
})


test_that("multiopt_sa returns valid final weights", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    weights_max = 1,
    max_steps = 10,
    verbose = FALSE
  )

  w <- out$final_selection$individs_selected

  expect_length(w, 5)
  expect_equal(sum(w), 2) # matches provided n_t
  expect_true(all(w >= 0))
  expect_true(all(w <= 1)) # respects provided weights_max
})


test_that("multiopt_sa returns objective values consistent with final weights", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    verbose = FALSE
  )

  w <- out$final_selection$individs_selected

  expected1 <- sum(x$trait_list$trait1 * w) / sum(w)
  expected2 <- sum(x$trait_list$trait2 * w) / sum(w)

  expect_equal(
    unname(out$final_selection$measure_summary),
    c(expected1, expected2)
  )
})


# Chain behavior ---------------------------------------------------------

test_that("multiopt_sa saves the optimization chain when requested", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    save_chain = TRUE,
    verbose = FALSE
  )

  # check formatting
  expect_type(out$chain, "list")

  expect_named(
    out$chain,
    c("weight", "values", "accept")
  )

  # chain length (10) and number of individuals matches
  expect_equal(dim(out$chain$weight), c(10, length(x$trait_list[[1]])))
  expect_equal(dim(out$chain$values), c(10, length(x$trait_list)))
  expect_length(out$chain$accept, 10)

})


test_that("multiopt_sa does not save chain when save_chain is FALSE", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    save_chain = FALSE,
    verbose = FALSE
  )

  expect_null(out$chain)
})


test_that("multiopt_sa records valid weights throughout the chain", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    weights_max = 1,
    max_steps = 10,
    verbose = FALSE
  )

  expect_true(all(out$chain$weight >= 0))
  expect_true(all(out$chain$weight <= 1))

  expect_equal(
    rowSums(out$chain$weight),
    rep(2, 10)
  )
})


# Archive behavior -------------------------------------------------------

test_that("multiopt_sa returns NULL archive when nda is FALSE", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    nda = FALSE,
    verbose = FALSE
  )

  expect_null(out$archive)
})


test_that("multiopt_sa initializes archive when nda is TRUE", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    nda = TRUE,
    nd_samples = 100,
    verbose = FALSE
  )

  # check formatting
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

  # all traits are accounted for
  expect_equal(
    ncol(out$archive$archive_summary),
    2
  )
})


test_that("multiopt_sa archive contains the initial solution", {

  x <- make_sa_inputs()

  initial_weights <- c(1, 1, 0, 0, 0)

  initial_values <- c(
    sum(x$trait_list$trait1 * initial_weights) / 2,
    sum(x$trait_list$trait2 * initial_weights) / 2
  )

  set.seed(123)

  out <- multiopt_sa(
    x$trait_list,
    x$measure_list,
    x$measure_args_list,
    n_t = 2,
    initial_weights = initial_weights,
    max_steps = 10,
    nda = TRUE,
    nd_samples = 100,
    verbose = FALSE
  )

  expect_true(
    any(apply(
      out$archive$archive_weights,
      1,
      function(w) identical(as.numeric(w), initial_weights)
    ))
  )

  expect_true(
    any(apply(
      out$archive$archive_summary,
      1,
      function(v) isTRUE(all.equal(as.numeric(v), initial_values))
    ))
  )
})
