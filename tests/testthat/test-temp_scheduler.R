

# check inputs ------------------------------------------------------------


# Input validation -------------------------------------------------------

test_that("temp_scheduler validates s", {

  expect_error(
    temp_scheduler(s = -1, max_steps = 100, max_t = 1),
    "`s` must be a non-negative numeric scalar."
  )

  expect_error(
    temp_scheduler(s = NA, max_steps = 100, max_t = 1),
    "`s` must be a non-negative numeric scalar."
  )

  expect_error(
    temp_scheduler(s = c(1, 2), max_steps = 100, max_t = 1),
    "`s` must be a non-negative numeric scalar."
  )

  expect_error(
    temp_scheduler(s = "1", max_steps = 100, max_t = 1),
    "`s` must be a non-negative numeric scalar."
  )

})


test_that("temp_scheduler validates max_steps", {

  expect_error(
    temp_scheduler(s = 1, max_steps = 0, max_t = 1),
    "`max_steps` must be a positive numeric scalar."
  )

  expect_error(
    temp_scheduler(s = 1, max_steps = -10, max_t = 1),
    "`max_steps` must be a positive numeric scalar."
  )

  expect_error(
    temp_scheduler(s = 1, max_steps = NA, max_t = 1),
    "`max_steps` must be a positive numeric scalar."
  )

  expect_error(
    temp_scheduler(s = 1, max_steps = c(10, 20), max_t = 1),
    "`max_steps` must be a positive numeric scalar."
  )

})


test_that("temp_scheduler validates max_t", {

  expect_error(
    temp_scheduler(s = 1, max_steps = 100, max_t = -1),
    "`max_t` must be a non-negative numeric scalar."
  )

  expect_error(
    temp_scheduler(s = 1, max_steps = 100, max_t = NA),
    "`max_t` must be a non-negative numeric scalar."
  )

  expect_error(
    temp_scheduler(s = 1, max_steps = 100, max_t = c(1, 2)),
    "`max_t` must be a non-negative numeric scalar."
  )


})


test_that("temp_scheduler validates min_t", {

  expect_error(
    temp_scheduler(
      s = 1, max_steps = 100, max_t = 1, min_t = -0.1
    ),
    "`min_t` must be a non-negative numeric scalar no greater than `max_t`."
  )

  expect_error(
    temp_scheduler(
      s = 1, max_steps = 100, max_t = 1, min_t = 2
    ),
    "`min_t` must be a non-negative numeric scalar no greater than `max_t`."
  )

  expect_error(
    temp_scheduler(
      s = 1, max_steps = 100, max_t = 1, min_t = NA
    ),
    "`min_t` must be a non-negative numeric scalar no greater than `max_t`."
  )

  expect_error(
    temp_scheduler(
      s = 1, max_steps = 100, max_t = 1, min_t = c(0.1, 0.2)
    ),
    "`min_t` must be a non-negative numeric scalar no greater than `max_t`."
  )

})


test_that("temp_scheduler requires s not to exceed max_steps", {

  expect_error(
    temp_scheduler(s = 101, max_steps = 100, max_t = 1),
    "`s` must not exceed `max_steps`."
  )

})


# Basic temperature schedule ---------------------------------------------

test_that("temp_scheduler returns the maximum temperature at the start", {

  expect_equal(
    temp_scheduler(
      s = 0,
      max_steps = 100,
      max_t = 1
    ),
    1
  )

})


test_that("temp_scheduler decreases temperature linearly", {

  expect_equal(
    temp_scheduler(
      s = 25,
      max_steps = 100,
      max_t = 1
    ),
    0.75
  )

  expect_equal(
    temp_scheduler(
      s = 50,
      max_steps = 100,
      max_t = 1
    ),
    0.5
  )

  expect_equal(
    temp_scheduler(
      s = 75,
      max_steps = 100,
      max_t = 1
    ),
    0.25
  )

})


test_that("temp_scheduler reaches zero at the final time step", {

  expect_equal(
    temp_scheduler(
      s = 100,
      max_steps = 100,
      max_t = 1
    ),
    0
  )

})


test_that("temp_scheduler scales with maximum temperature", {

  expect_equal(
    temp_scheduler(
      s = 50,
      max_steps = 100,
      max_t = 2
    ),
    1
  )

  expect_equal(
    temp_scheduler(
      s = 50,
      max_steps = 100,
      max_t = 0.5
    ),
    0.25
  )

})


# Minimum temperature / NDA ----------------------------------------------

test_that("temp_scheduler respects minimum temperature when nda is TRUE", {

  expect_equal(
    temp_scheduler(
      s = 90,
      max_steps = 100,
      max_t = 1,
      min_t = 0.2,
      nda = TRUE
    ),
    0.2
  )

})


test_that("temp_scheduler does not go below minimum temperature when nda is TRUE", {

  expect_equal(
    temp_scheduler(
      s = 100,
      max_steps = 100,
      max_t = 1,
      min_t = 0.2,
      nda = TRUE
    ),
    0.2
  )

})


test_that("temp_scheduler does not apply minimum temperature when nda is FALSE", {

  expect_equal(
    temp_scheduler(
      s = 90,
      max_steps = 100,
      max_t = 1,
      min_t = 0.2,
      nda = FALSE
    ),
    0.1
  )

  expect_equal(
    temp_scheduler(
      s = 100,
      max_steps = 100,
      max_t = 1,
      min_t = 0.2,
      nda = FALSE
    ),
    0
  )

})


test_that("temp_scheduler only applies minimum temperature below the threshold", {

  expect_equal(
    temp_scheduler(
      s = 50,
      max_steps = 100,
      max_t = 1,
      min_t = 0.2,
      nda = TRUE
    ),
    0.5
  )

})


test_that("temp_scheduler handles minimum temperature equal to maximum temperature", {

  expect_equal(
    temp_scheduler(
      s = 0,
      max_steps = 100,
      max_t = 1,
      min_t = 1,
      nda = TRUE
    ),
    1
  )

})
