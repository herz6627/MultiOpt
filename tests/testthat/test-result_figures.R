

# plot_chain --------------------------------------------------------------

test_that("plot_chain returns a ggplot object", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("tidyr")

  chain_list <- list(
    values = data.frame(
      height = c(1, 2, 3, 2, 4),
      width = c(5, 4, 3, 4, 2)
    )
  )

  p <- plot_chain(chain_list)

  expect_s3_class(p, "ggplot")
})


test_that("plot_chain correctly formats trait trajectories", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("tidyr")

  chain_list <- list(
    values = data.frame(
      height = c(1, 2, 3, 4),
      width = c(5, 4, 3, 2),
      flowering = c(2, 3, 2, 5)
    )
  )

  p <- plot_chain(chain_list)

  # One observation per iteration per trait
  expect_equal(nrow(p$data), 12)

  # Iteration numbers should be sequential
  expect_equal(
    sort(unique(p$data$t)),
    1:4
  )

  # All traits should be represented
  expect_setequal(
    unique(p$data$trait),
    c("height", "width", "flowering")
  )

  # Correct axis labels and title
  expect_equal(p$labels$x, "Step")
  expect_equal(p$labels$y, "Trait value")
  expect_equal(p$labels$title, "Chain")
})


test_that("plot_chain handles a single trait", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("tidyr")

  chain_list <- list(
    values = data.frame(height = c(1, 2, 3))
  )

  p <- plot_chain(chain_list)

  expect_s3_class(p, "ggplot")
  expect_equal(nrow(p$data), 3)
  expect_equal(unique(p$data$trait), "height")
})


# plot_selection ----------------------------------------------------------

test_that("plot_selection returns a ggplot for a single trait", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  skip_if(
    utils::packageVersion("patchwork") < "1.3.0"
  )

  dat <- make_plot_data()

  p <- plot_selection(
    individs_selected = dat$selected,
    trait_list = dat$trait_list[1]
  )

  expect_s3_class(p, "ggplot")

  # One bar per individual
  expect_equal(nrow(p$data), 5)

  # Number of replicates in which each individual was selected
  expect_equal(
    p$data$n_selected,
    c(3, 3, 2, 2, 2)
  )

  expect_equal(p$labels$x, "Individual")
  expect_equal(p$labels$y, "height")
})


test_that("plot_selection returns a patchwork for multiple traits", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  skip_if(
    utils::packageVersion("patchwork") < "1.3.0"
  )

  dat <- make_plot_data()

  p <- plot_selection(
    individs_selected = dat$selected,
    trait_list = dat$trait_list
  )

  expect_s3_class(p, "patchwork")
})


test_that("plot_selection rejects multi-column trait data", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  skip_if(
    utils::packageVersion("patchwork") < "1.3.0"
  )

  trait_list <- list(
    height = data.frame(
      height = 1:5,
      height2 = 6:10
    )
  )

  selected <- matrix(1, nrow = 3, ncol = 5)

  expect_error(
    plot_selection(selected, trait_list),
    "Trait data should only have 1 column"
  )
})


# plot_selection_single ---------------------------------------------------

test_that("plot_selection_single returns a named list of ggplots for one trait", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_plot_data()

  selected_list <- list(
    scenario_1 = dat$selected,
    scenario_2 = dat$selected[c(1, 3, 2, 4), ]
  )

  p <- plot_selection_single(
    individs_selected = selected_list,
    trait_list = dat$trait_list[1]
  )

  expect_type(p, "list")

  expect_named(
    p,
    c("scenario_1", "scenario_2")
  )

  expect_true(
    all(vapply(p, inherits, logical(1), what = "ggplot"))
  )

  # One bar per individual in each scenario
  expect_equal(
    unname(vapply(p, function(x) nrow(x$data), integer(1))),
    c(5L, 5L)
  )
})


test_that("plot_selection_single calculates selection frequency separately for each scenario", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  selected_list <- list(

    scenario_1 = matrix(
      c(
        1, 1, 0, 0, 0,
        1, 0, 1, 0, 0,
        0, 1, 1, 0, 0
      ),
      nrow = 3,
      byrow = TRUE
    ),

    scenario_2 = matrix(
      c(
        1, 0, 0, 1, 0,
        0, 0, 1, 1, 0,
        0, 0, 0, 1, 1
      ),
      nrow = 3,
      byrow = TRUE
    )
  )

  trait_list <- list(
    height = data.frame(height = 1:5)
  )

  p <- plot_selection_single(
    individs_selected = selected_list,
    trait_list = trait_list
  )

  expect_equal(
    p$scenario_1$data$n_selected,
    c(2, 2, 2, 0, 0)
  )

  expect_equal(
    p$scenario_2$data$n_selected,
    c(1, 0, 1, 3, 1)
  )
})


test_that("plot_selection_single returns patchwork objects for multiple traits", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_plot_data()

  selected_list <- list(
    scenario_1 = dat$selected,
    scenario_2 = dat$selected
  )

  p <- plot_selection_single(
    individs_selected = selected_list,
    trait_list = dat$trait_list
  )

  expect_type(p, "list")

  expect_named(
    p,
    c("scenario_1", "scenario_2")
  )

  expect_true(
    all(vapply(p, inherits, logical(1), what = "patchwork"))
  )
})


test_that("plot_selection_single rejects multi-column trait data", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  selected_list <- list(
    scenario_1 = matrix(1, nrow = 3, ncol = 5)
  )

  trait_list <- list(
    height = data.frame(
      height = 1:5,
      height2 = 6:10
    )
  )

  expect_error(
    plot_selection_single(selected_list, trait_list),
    "Trait data should only have 1 column"
  )
})


# plot_pareto -------------------------------------------------------------


test_that("plot_pareto returns a patchwork object", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  p <- plot_pareto(
    archive_list = dat$archive_list
  )

  expect_s3_class(p, "patchwork")
})


test_that("plot_pareto generates all pairwise trait combinations", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  p <- plot_pareto(
    archive_list = dat$archive_list
  )

  # Three traits should generate three pairwise plots
  expect_length(
    p,
    3
  )
})


test_that("plot_pareto accepts multi-objective results", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  # Standard multi-objective output
  p <- plot_pareto(
    archive_list = dat$archive_list,
    multi_list = dat$multi_list
  )

  expect_s3_class(p, "patchwork")
})


test_that("plot_pareto accepts alternative multi-objective output structure", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  multi_list <- list(
    final_selection = list(
      measure_summary = dat$multi_list$measure_summaries
    )
  )

  p <- plot_pareto(
    archive_list = dat$archive_list,
    multi_list = multi_list
  )

  expect_s3_class(p, "patchwork")
})


test_that("plot_pareto accepts single-objective results", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  p <- plot_pareto(
    archive_list = dat$archive_list,
    single_list = dat$single_list
  )

  expect_s3_class(p, "patchwork")
})


test_that("plot_pareto accepts both multi- and single-objective results", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  p <- plot_pareto(
    archive_list = dat$archive_list,
    multi_list = dat$multi_list,
    single_list = dat$single_list
  )

  expect_s3_class(p, "patchwork")
})


test_that("plot_pareto accepts all optimization directions", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  measure_type <- list(
    height = "maximize",
    width = "minimize",
    flowering = "diversify"
  )

  p <- plot_pareto(
    archive_list = dat$archive_list,
    measure_type = measure_type
  )

  expect_s3_class(p, "patchwork")
})


test_that("plot_pareto rejects invalid optimization directions", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  measure_type <- list(
    height = "maximize",
    width = "minimize",
    flowering = "random"
  )

  expect_error(
    plot_pareto(
      archive_list = dat$archive_list,
      measure_type = measure_type
    ),
    "measure_type list must contain only values"
  )
})


test_that("plot_pareto rejects mismatched measure_type names", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  measure_type <- list(
    height = "maximize",
    width = "minimize",
    other = "diversify"
  )

  expect_error(
    plot_pareto(
      archive_list = dat$archive_list,
      measure_type = measure_type
    ),
    "List names for measure_type do not match"
  )
})


test_that("plot_pareto rejects NULL archive input", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  expect_error(
    plot_pareto(archive_list = NULL),
    "Archive is NULL"
  )
})


test_that("plot_pareto rejects incorrectly formatted multi-objective results", {

  skip_if_not_installed("ggplot2")
  skip_if_not_installed("dplyr")
  skip_if_not_installed("patchwork")

  dat <- make_pareto_data()

  expect_error(
    plot_pareto(
      archive_list = dat$archive_list,
      multi_list = list(other = data.frame(x = 1:3))
    ),
    "There is an issue with the multi_list formatting"
  )
})
