

test_that("explore_pareto returns original archive with one objective", {

  # Create a minimal archive with one objective
  archive <- list(
    archive_summary = data.frame(trait1 = 0.5),
    archive_weights = matrix(1:5, nrow = 1),
    archive = data.frame(trait1 = 0.5)
  )

  result <- explore_pareto(archive, verbose = FALSE)

  expect_identical(result, archive)
})


test_that("explore_pareto expands a multi-objective archive", {

  # Run a small initial optimization
  n <- 50

  set.seed(12345)

  x = rnorm(n = n, mean = 120, sd = 2)
  y = x * 4 + rnorm(n = n, mean = 0, sd = 5)
  z = y * 2 + rnorm(n = n, mean = 0, sd = 5)

  dat_strong_p = data.frame(x = x, y = y, z = z)

  trait_list = list(
    x = as.matrix(dat_strong_p$x),
    y = as.matrix(dist(dat_strong_p$y)),
    z = as.matrix(dat_strong_p$z)
  )

  measure_list = list(
    x = wasserstein_measure,
    y = weighted_mean_of_pairwise_matrix,
    z = weighted_mean_of_vector
  )

  args_list = list(
    x = NULL,
    y = NULL,
    z = NULL
  )

  n_t = 10
  weights_max = 1


  initial <- multiopt_sa(
    trait_list = trait_list,
    measure_list = measure_list,
    measure_args_list = args_list,
    n_t = n_t,
    weights_max = weights_max,
    max_t = 2,
    max_steps = 500,
    verbose = F,
    nda = T,
    nd_samples = 20
  )


  result <- explore_pareto(
    initial$archive,
    trait_list = trait_list,
    measure_list = measure_list,
    measure_args_list = args_list,
    n_t = n_t,
    weights_max = weights_max,
    max_t = 2,
    max_steps = 500,
    nd_samples = 20,
    verbose = F
  )

  # Check output structure
  expect_type(result, "list")
  expect_named(result, names(initial$archive))

  # Check that archive contains observations
  expect_gt(nrow(result$archive_summary), 0)

})


