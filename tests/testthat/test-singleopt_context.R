
# Input validation -------------------------------------------------------

test_that("singleopt_context requires a positive integer n_runs", {

  x <- make_sa_inputs()

  expect_error(
    singleopt_context(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_runs = 0
    ),
    "`n_runs` must be positive and an integer."
  )

  expect_error(
    singleopt_context(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_runs = -1
    ),
    "`n_runs` must be positive and an integer."
  )

  expect_error(
    singleopt_context(
      x$trait_list,
      x$measure_list,
      x$measure_args_list,
      n_runs = 1.5
    ),
    "`n_runs` must be positive and an integer."
  )

})


test_that("singleopt_context requires matching list names", {

  x <- make_sa_inputs()

  # Incorrect measure_list names
  bad_measure <- x$measure_list
  names(bad_measure) <- c("trait1", "trait3")

  expect_error(
    singleopt_context(
      x$trait_list,
      bad_measure,
      x$measure_args_list
    ),
    "must contain the same names"
  )

  # Incorrect measure_args_list names
  bad_args <- x$measure_args_list
  names(bad_args) <- c("trait1", "trait3")

  expect_error(
    singleopt_context(
      x$trait_list,
      x$measure_list,
      bad_args
    ),
    "must contain the same names"
  )

})


test_that("singleopt_context handles differently ordered input lists", {

  x <- make_sa_inputs()

  # Reverse the order of the two lists
  measure_list <- rev(x$measure_list)
  measure_args_list <- rev(x$measure_args_list)

  set.seed(123)

  out <- singleopt_context(
    trait_list = x$trait_list,
    measure_list = measure_list,
    measure_args_list = measure_args_list,
    n_t = 2,
    max_steps = 5,
    verbose = FALSE
  )

  expect_named(
    out$measure_summaries,
    names(x$trait_list)
  )

  expect_named(
    out$individs_selected,
    names(x$trait_list)
  )

})


# Single run -------------------------------------------------------------

test_that("singleopt_context works with a single run", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- singleopt_context(
    trait_list = x$trait_list,
    measure_list = x$measure_list,
    measure_args_list = x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    verbose = FALSE
  )

  # Output structure
  expect_named(
    out,
    c("measure_summaries", "individs_selected")
  )

  expect_named(
    out$measure_summaries,
    names(x$trait_list)
  )

  expect_named(
    out$individs_selected,
    names(x$trait_list)
  )

  # One summary row per single-objective optimization
  for (nm in names(x$trait_list)) {

    expect_s3_class(
      out$measure_summaries[[nm]],
      "data.frame"
    )

    expect_equal(
      nrow(out$measure_summaries[[nm]]),
      1
    )

    expect_named(
      out$measure_summaries[[nm]],
      names(x$trait_list)
    )

    expect_length(
      out$individs_selected[[nm]],
      nrow(x$trait_list[[nm]])
    )

    expect_true(
      all(out$individs_selected[[nm]] %in% c(0, 1))
    )

  }

})


test_that("singleopt_context evaluates all traits for each selection", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- singleopt_context(
    trait_list = x$trait_list,
    measure_list = x$measure_list,
    measure_args_list = x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    verbose = FALSE
  )

  # Independently calculate the expected trait summaries
  for (nm in names(x$trait_list)) {

    expected <- calculate_measure(
      list_of_trait_data = x$trait_list,
      list_of_measures = x$measure_list,
      list_of_args  = x$measure_args_list,
      w = out$individs_selected[[nm]]
    )

    expect_equal(
      as.numeric(out$measure_summaries[[nm]][1, ]),
      as.numeric(unlist(expected))
    )

  }

})


# Multiple runs ----------------------------------------------------------

test_that("singleopt_context works with multiple runs", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- singleopt_context(
    trait_list = x$trait_list,
    measure_list = x$measure_list,
    measure_args_list = x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    n_runs = 3,
    verbose = FALSE
  )

  expect_named(
    out,
    c("measure_summaries", "individs_selected")
  )

  expect_named(
    out$measure_summaries,
    names(x$trait_list)
  )

  expect_named(
    out$individs_selected,
    names(x$trait_list)
  )

  for (nm in names(x$trait_list)) {

    # One row per simulated annealing run
    expect_equal(
      nrow(out$measure_summaries[[nm]]),
      3
    )

    expect_named(
      out$measure_summaries[[nm]],
      names(x$trait_list)
    )

    # One selection per run
    expect_equal(
      nrow(out$individs_selected[[nm]]),
      3
    )

    expect_equal(
      ncol(out$individs_selected[[nm]]),
      nrow(x$trait_list[[nm]])
    )

    expect_true(
      all(out$individs_selected[[nm]] %in% c(0, 1))
    )

  }

})


test_that("singleopt_context calculates trait summaries for every replicate", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- singleopt_context(
    trait_list = x$trait_list,
    measure_list = x$measure_list,
    measure_args_list = x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    n_runs = 3,
    verbose = FALSE
  )

  for (nm in names(x$trait_list)) {

    selected <- out$individs_selected[[nm]]
    summaries <- out$measure_summaries[[nm]]

    for (i in seq_len(nrow(selected))) {

      expected <- calculate_measure(
        x$trait_list,
        x$measure_list,
        x$measure_args_list,
        w = selected[i, ]
      )

      expect_equal(
        as.numeric(summaries[i, ]),
        as.numeric(unlist(expected))
      )

    }

  }

})


# Parallel execution -----------------------------------------------------

test_that("singleopt_context supports parallel multiple runs", {

  x <- make_sa_inputs()

  set.seed(123)

  out <- singleopt_context(
    trait_list = x$trait_list,
    measure_list = x$measure_list,
    measure_args_list = x$measure_args_list,
    n_t = 2,
    max_steps = 10,
    n_runs = 2,
    parallel = TRUE,
    verbose = FALSE
  )

  expect_named(
    out$measure_summaries,
    names(x$trait_list)
  )

  for (nm in names(x$trait_list)) {

    expect_equal(
      nrow(out$measure_summaries[[nm]]),
      2
    )

    expect_equal(
      nrow(out$individs_selected[[nm]]),
      2
    )

  }

})
