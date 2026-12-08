
# scale_traits ---------------------------------------------------------

test_that("scale_traits scales each trait independently", {

  x <- make_sa_inputs()

  out <- scale_traits(x$trait_list)

  expect_equal(names(out), names(x$trait_list))

  expect_equal(
    out$trait1[, 1],
    c(0, 0.25, 0.5, 0.75, 1)
  )

  expect_equal(
    out$trait2[, 1],
    c(1, 0.75, 0.5, 0.25, 0)
  )
})

test_that("scale_traits preserves dimensions and structure", {

  x <- list(
    matrix = matrix(1:6, nrow = 3),
    vector = c(2, 4, 6, 8),
    dataframe = data.frame(x = c(10, 20, 30))
  )

  out <- scale_traits(x)

  expect_named(out, names(x))

  expect_equal(dim(out$matrix), dim(x$matrix))
  expect_equal(length(out$vector), length(x$vector))
  expect_s3_class(out$dataframe, "data.frame")

  expect_equal(range(out$matrix), c(0, 1))
  expect_equal(range(out$vector), c(0, 1))
  expect_equal(range(out$dataframe$x), c(0, 1))
})


test_that("scale_traits retains missing values", {

  x <- list(
    trait1 = c(1, 2, NA, 4, 5),
    trait2 = c(NA, 2, 4, 6, 8)
  )

  expect_message(
    out <- scale_traits(x),
    "Found NAs"
  )

  expect_equal(
    out$trait1,
    c(0, 0.25, NA, 0.75, 1)
  )

  expect_equal(
    out$trait2,
    c(NA, 0, 1/3, 2/3, 1)
  )
})


# min_max_scale() ----------------------------------------------------

test_that("min_max_scale correctly scales numeric vectors", {

  x <- c(2, 4, 6, 8, 10)

  expect_equal(
    min_max_scale(x),
    c(0, 0.25, 0.5, 0.75, 1)
  )
})

test_that("min_max_scale correctly scales matrices", {

  x <- matrix(1:6, nrow = 2)

  out <- min_max_scale(x)

  expect_equal(dim(out), dim(x))
  expect_equal(min(out), 0)
  expect_equal(max(out), 1)
})

test_that("min_max_scale retains missing values and produces a message", {

  x <- c(1, 2, NA, 4, 5)

  expect_message(
    out <- min_max_scale(x),
    "Found NAs"
  )

  expect_equal(
    out,
    c(0, 0.25, NA, 0.75, 1)
  )
})

test_that("min_max_scale returns NaN for constant values", {

  out <- min_max_scale(rep(5, 4))

  expect_true(all(is.nan(out)))
})


# min_max_unscale -------------------------------------------------------

test_that("min_max_unscale restores original values", {

  original <- c(2, 4, 6, 8, 10)

  scaled <- min_max_scale(original)

  out <- min_max_unscale(
    x_scaled = scaled,
    x_unscaled = original
  )

  expect_equal(out, original)
})

test_that("min_max_unscale uses the reference dataset range", {

  reference <- c(10, 20, 30, 40, 50)

  scaled <- c(0, 0.25, 0.5, 0.75, 1)

  expect_equal(
    min_max_unscale(scaled, reference),
    reference
  )
})

test_that("min_max_unscale preserves matrix dimensions", {

  reference <- matrix(1:6, nrow = 2)
  scaled <- matrix(seq(0, 1, length.out = 6), nrow = 2)

  out <- min_max_unscale(scaled, reference)

  expect_equal(dim(out), dim(scaled))
  expect_equal(min(out), min(reference))
  expect_equal(max(out), max(reference))
})


# unscale_multiopt ------------------------------------------------------

test_that("unscale_multiopt back transforms final selection", {

  traits <- make_unscale_traits()
  output <- make_multiopt_output()

  out <- unscale_multiopt(traits, output)

  expect_equal(
    out$final_selection$measure_summary$height,
    30
  )

  expect_equal(
    out$final_selection$measure_summary$width,
    200
  )
})

test_that("unscale_multiopt back transforms chain values", {

  traits <- make_unscale_traits()
  output <- make_multiopt_output()

  out <- unscale_multiopt(traits, output)

  expect_equal(
    out$chain$values[, "height"],
    c(10, 30, 50)
  )

  expect_equal(
    out$chain$values[, "width"],
    c(200, 400, 300)
  )
})

test_that("unscale_multiopt back transforms archive when present", {

  traits <- make_unscale_traits()
  output <- make_multiopt_output()

  out <- unscale_multiopt(traits, output)

  expect_equal(
    out$archive$archive_summary$height,
    c(10, 30, 50)
  )

  expect_equal(
    out$archive$archive_summary$width,
    c(500, 300, 100)
  )

  expect_equal(
    out$archive$weights,
    output$archive$weights
  )
})

test_that("unscale_multiopt skips specified traits", {

  traits <- make_unscale_traits()
  output <- make_multiopt_output()

  out <- unscale_multiopt(
    traits,
    output,
    skip_traits = "height"
  )

  expect_equal(
    out$final_selection$measure_summary$height,
    output$final_selection$measure_summary$height
  )

  expect_equal(
    out$final_selection$measure_summary$width,
    200
  )

  expect_equal(
    out$chain$values[, "height"],
    output$chain$values[, "height"]
  )

  expect_equal(
    out$chain$values[, "width"],
    c(200, 400, 300)
  )

  expect_equal(
    out$archive$archive_summary$height,
    output$archive$archive_summary$height
  )
})

test_that("unscale_multiopt works without an archive", {

  traits <- make_unscale_traits()
  output <- make_multiopt_output()

  output$archive <- NULL

  out <- unscale_multiopt(traits, output)

  expect_null(out$archive)
  expect_equal(
    out$final_selection$measure_summary$height,
    30
  )
})

test_that("unscale_multiopt warns about invalid skip_traits", {

  traits <- make_unscale_traits()
  output <- make_multiopt_output()

  expect_warning(
    unscale_multiopt(
      traits,
      output,
      skip_traits = "invalid_trait"
    ),
    "skip_traits are not present"
  )
})

test_that("unscale_multiopt errors when trait names do not match", {

  traits <- make_unscale_traits()
  output <- make_multiopt_output()

  output$final_selection$measure_summary <-
    data.frame(other_trait = 0.5)

  expect_error(
    unscale_multiopt(traits, output),
    "Original trait names don't line up"
  )
})


# unscale_rand_multiopt -------------------------------------------------

test_that("unscale_rand_multiopt back transforms measure summaries", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  out <- unscale_rand_multiopt(traits, output)

  expect_equal(
    out$measure_summaries$height,
    c(10, 30, 50)
  )

  expect_equal(
    out$measure_summaries$width,
    c(500, 300, 100)
  )
})

test_that("unscale_rand_multiopt back transforms archive", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  out <- unscale_rand_multiopt(traits, output)

  expect_equal(
    out$archive$archive_summary$height,
    c(10, 30, 50)
  )

  expect_equal(
    out$archive$archive_summary$width,
    c(500, 300, 100)
  )

  expect_equal(
    out$archive$weights,
    output$archive$weights
  )
})

test_that("unscale_rand_multiopt skips specified traits", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  out <- unscale_rand_multiopt(
    traits,
    output,
    skip_traits = "height"
  )

  expect_equal(
    out$measure_summaries$height,
    output$measure_summaries$height
  )

  expect_equal(
    out$measure_summaries$width,
    c(500, 300, 100)
  )

  expect_equal(
    out$archive$archive_summary$height,
    output$archive$archive_summary$height
  )
})

test_that("unscale_rand_multiopt works without an archive", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  output$archive <- NULL

  out <- unscale_rand_multiopt(traits, output)

  expect_null(out$archive)

  expect_equal(
    out$measure_summaries$height,
    c(10, 30, 50)
  )
})

test_that("unscale_rand_multiopt warns about invalid skip_traits", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  expect_warning(
    unscale_rand_multiopt(
      traits,
      output,
      skip_traits = "invalid_trait"
    ),
    "skip_traits are not present"
  )
})

test_that("unscale_rand_multiopt errors when trait names do not match", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  output$measure_summaries <- data.frame(
    other_trait = c(0, 0.5, 1)
  )

  expect_error(
    unscale_rand_multiopt(traits, output),
    "Original trait names don't line up"
  )
})


# unscale_archive -----------------------------------------------------------

test_that("unscale_archive back transforms archive summaries", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  out <- unscale_archive(
    traits,
    output$archive
  )

  expect_equal(
    out$archive_summary$height,
    c(10, 30, 50)
  )

  expect_equal(
    out$archive_summary$width,
    c(500, 300, 100)
  )
})

test_that("unscale_archive skips specified traits", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  out <- unscale_archive(
    traits,
    output$archive,
    skip_traits = "height"
  )

  expect_equal(
    out$archive_summary$height,
    output$archive$archive_summary$height
  )

  expect_equal(
    out$archive_summary$width,
    c(500, 300, 100)
  )
})

test_that("unscale_archive preserves unrelated archive components", {

  traits <- make_unscale_traits()
  output <- make_rand_multiopt_output()

  out <- unscale_archive(traits, output$archive)

  expect_equal(
    out$weights,
    output$archive$weights
  )
})

test_that("unscale_archive errors when archive is NULL", {

  expect_error(
    unscale_archive(make_unscale_traits(), NULL),
    "Archive is NULL"
  )
})

test_that("unscale_archive errors when trait names do not match", {

  traits <- make_unscale_traits()

  archive <- list(
    archive_summary = data.frame(
      other_trait = c(0, 0.5, 1)
    )
  )

  expect_error(
    unscale_archive(traits, archive),
    "Original trait names don't line up"
  )
})


# unscale_singleopt ------------------------------------------------------

test_that("unscale_singleopt back transforms all measure summaries", {

  traits <- make_unscale_traits()
  output <- make_singleopt_output()

  out <- unscale_singleopt(traits, output)

  expect_equal(
    out$measure_summaries$height$height,
    c(30, 50)
  )

  expect_equal(
    out$measure_summaries$height$width,
    c(200, 300)
  )

  expect_equal(
    out$measure_summaries$width$height,
    c(10, 30)
  )

  expect_equal(
    out$measure_summaries$width$width,
    c(300, 500)
  )
})

test_that("unscale_singleopt skips specified traits", {

  traits <- make_unscale_traits()
  output <- make_singleopt_output()

  out <- unscale_singleopt(
    traits,
    output,
    skip_traits = "height"
  )

  expect_equal(
    out$measure_summaries$height$height,
    output$measure_summaries$height$height
  )

  expect_equal(
    out$measure_summaries$height$width,
    c(200, 300)
  )

  expect_equal(
    out$measure_summaries$width$height,
    output$measure_summaries$width$height
  )

  expect_equal(
    out$measure_summaries$width$width,
    c(300, 500)
  )
})

test_that("unscale_singleopt preserves unrelated output components", {

  traits <- make_unscale_traits()
  output <- make_singleopt_output()

  out <- unscale_singleopt(traits, output)

  expect_equal(
    out$other_output,
    output$other_output
  )
})

test_that("unscale_singleopt errors when output is NULL", {

  expect_error(
    unscale_singleopt(make_unscale_traits(), singleopt_output = NULL),
    "Archive is NULL"
  )
})

test_that("unscale_singleopt errors when trait names do not match", {

  traits <- make_unscale_traits()

  output <- list(
    measure_summaries = list(
      other_trait = data.frame(
        height = c(0, 1),
        width = c(0, 1)
      )
    )
  )

  expect_error(
    unscale_singleopt(traits, output),
    "Original trait names don't line up"
  )
})


test_that("unscale_singleopt errors when a trait is missing from an individual summary", {

  traits <- make_unscale_traits()

  output <- list(
    measure_summaries = list(

      height = data.frame(
        height = c(0, 1),
        width = c(0, 1)
      ),

      width = data.frame(
        height = c(0, 1)
      )
    )
  )

  expect_error(
    unscale_singleopt(traits, output),
    "Trait 'width' was not found"
  )
})

