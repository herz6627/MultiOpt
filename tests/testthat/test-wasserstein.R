
# Input validation -------------------------------------------------------

test_that("wasserstein requires numeric observations", {

  expect_error(
    wasserstein("a", c(1, 2))
  )

  expect_error(
    wasserstein(c(1, 2), "a")
  )

})


test_that("wasserstein requires non-empty observations", {

  expect_error(
    wasserstein(numeric(0), c(1, 2))
  )

  expect_error(
    wasserstein(c(1, 2), numeric(0))
  )

})


test_that("wasserstein requires a valid p value", {

  expect_error(
    wasserstein(c(1, 2), c(2, 3), p = 0)
  )

  expect_error(
    wasserstein(c(1, 2), c(2, 3), p = -1)
  )

  expect_error(
    wasserstein(c(1, 2), c(2, 3), p = c(1, 2))
  )

})


test_that("wasserstein requires weights to match observation lengths", {

  expect_error(
    wasserstein(
      c(1, 2, 3),
      c(2, 3, 4),
      weights_a = c(1, 1)
    )
  )

  expect_error(
    wasserstein(
      c(1, 2, 3),
      c(2, 3, 4),
      weights_b = c(1, 1)
    )
  )

})


# Basic calculations -----------------------------------------------------

test_that("wasserstein returns zero for identical distributions", {

  x <- c(1, 2, 3, 4, 5)

  expect_equal(
    wasserstein(x, x),
    0
  )

})


test_that("wasserstein calculates known distances for equal-sized samples", {

  x <- c(1, 2, 3)
  y <- c(2, 3, 4)

  # Every observation is shifted by one
  expect_equal(
    wasserstein(x, y),
    1
  )

  # Every observation is shifted by two
  expect_equal(
    wasserstein(x, y + 1),
    2
  )

})


test_that("wasserstein is symmetric", {

  x <- c(1, 3, 5, 7)
  y <- c(2, 4, 6, 8)

  expect_equal(
    wasserstein(x, y),
    wasserstein(y, x)
  )

})


test_that("wasserstein is invariant to observation ordering", {

  x <- c(1, 2, 3, 4, 5)
  y <- c(2, 4, 6, 8, 10)

  expect_equal(
    wasserstein(x, y),
    wasserstein(rev(x), sample(y))
  )

})


test_that("wasserstein responds correctly to p", {

  x <- c(1, 2, 3)
  y <- c(2, 4, 6)

  # p = 1
  expect_equal(
    wasserstein(x, y, p = 1),
    mean(abs(sort(x) - sort(y)))
  )

  # p = 2
  expect_equal(
    wasserstein(x, y, p = 2),
    sqrt(mean((sort(x) - sort(y))^2))
  )

})


test_that("wasserstein scales linearly with trait values", {

  x <- c(1, 2, 3, 4)
  y <- c(2, 3, 4, 5)

  expect_equal(
    wasserstein(x * 2, y * 2),
    2 * wasserstein(x, y)
  )

})


test_that("wasserstein handles different sample sizes", {

  x <- c(1, 2, 3)
  y <- c(2, 3, 4, 5)

  # Both empirical distributions have a mean displacement of 1
  expect_equal(
    wasserstein(x, y),
    1.5
  )

})


# weighted observations ---------------------------------------------------

test_that("wasserstein handles equally weighted observations", {

  x <- c(1, 2, 3)
  y <- c(2, 3, 4)

  expect_equal(
    wasserstein(
      x, y,
      weights_a = rep(1, 3),
      weights_b = rep(1, 3)
    ),
    1
  )

})


test_that("wasserstein handles unequal observation weights", {

  x <- c(0, 10)
  y <- c(0, 10)

  # Distribution A: 75% at 0, 25% at 10
  # Distribution B: 50% at 0, 50% at 10

  expect_equal(
    wasserstein(
      x, y,
      weights_a = c(3, 1),
      weights_b = c(1, 1)
    ),
    2.5
  )

})


test_that("wasserstein normalizes weights", {

  x <- c(0, 10)
  y <- c(0, 10)

  expect_equal(
    wasserstein(
      x, y,
      weights_a = c(3, 1),
      weights_b = c(1, 1)
    ),
    wasserstein(
      x, y,
      weights_a = c(30, 10),
      weights_b = c(10, 10)
    )
  )

})


test_that("wasserstein handles different sample sizes with weights", {

  x <- c(0, 10)
  y <- c(0, 5, 10)

  expect_equal(
    wasserstein(
      x, y,
      weights_a = c(1, 1),
      weights_b = c(1, 1, 1)
    ),
    5 / 3
  )

})


test_that("wasserstein ignores zero-weight observations", {

  x <- c(0, 10, 100)
  y <- c(0, 10)

  expect_equal(
    wasserstein(
      x, y,
      weights_a = c(1, 1, 0),
      weights_b = c(1, 1)
    ),
    0
  )

})


test_that("wasserstein handles one observation per distribution", {
  expect_no_warning(
    expect_equal(
      wasserstein(
        observations_a = 5,
        observations_b = 10
      ),
      5
    )
  )
})

test_that("wasserstein handles one weighted observation per distribution", {
  expect_no_warning(
    expect_equal(
      wasserstein(
        observations_a = 5,
        observations_b = 10,
        weights_a = 2,
        weights_b = 3
      ),
      5
    )
  )
})

test_that("wasserstein handles distributions reduced to one observation by zero weights", {
  expect_equal(
    wasserstein(
      observations_a = c(5, 8),
      observations_b = c(10, 12),
      weights_a = c(1, 0),
      weights_b = c(3, 0)
    ),
    5
  )
})


# Missing observations ---------------------------------------------------

test_that("wasserstein removes missing observations", {

  x <- c(1, 2, NA, 4)
  y <- c(2, 3, 4, 5)

  expect_equal(
    wasserstein(x, y),
    wasserstein(c(1, 2, 4), y)
  )

})


test_that("wasserstein removes missing observations and corresponding weights", {

  x <- c(0, 10, NA)
  y <- c(0, 10)

  expect_equal(
    wasserstein(
      x, y,
      weights_a = c(1, 1, 100),
      weights_b = c(1, 1)
    ),
    0
  )

})


test_that("wasserstein handles missing observations in both distributions", {

  x <- c(1, 2, NA, 4)
  y <- c(NA, 2, 3, 4)

  expect_equal(
    wasserstein(x, y),
    2 / 3
  )

})




