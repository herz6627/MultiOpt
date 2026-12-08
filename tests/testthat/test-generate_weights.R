

# check_weights -----------------------------------------------------------


test_that(".check_weights returns correctly sized default weights", {

  out <- .check_weights(
    n_g = 5,
    n_t = 10,
    w_min = NULL,
    w_max = NULL
  )

  expect_equal(out$w_min, rep(0, 5))
  expect_equal(out$w_max, rep(10, 5))

})


test_that(".check_weights allows unlimited maximum when n_t is NULL", {

  out <- .check_weights(
    n_g = 4,
    n_t = NULL,
    w_min = NULL,
    w_max = NULL
  )

  expect_equal(out$w_min, rep(0, 4))
  expect_equal(out$w_max, rep(Inf, 4))

})


test_that(".check_weights recycles scalar constraints", {

  out <- .check_weights(
    n_g = 4,
    n_t = 10,
    w_min = 1,
    w_max = 5
  )

  expect_equal(out$w_min, rep(1, 4))
  expect_equal(out$w_max, rep(5, 4))

})


test_that(".check_weights accepts individual constraints", {

  out <- .check_weights(
    n_g = 4,
    n_t = 10,
    w_min = c(0, 1, 2, 0),
    w_max = c(2, 3, 4, 5)
  )

  expect_equal(out$w_min, c(0, 1, 2, 0))
  expect_equal(out$w_max, c(2, 3, 4, 5))

})


test_that(".check_weights handles NULL minimum and maximum independently", {

  out_min <- .check_weights(
    n_g = 3,
    n_t = 5,
    w_min = NULL,
    w_max = c(2, 2, 2)
  )

  expect_equal(out_min$w_min, rep(0, 3))

  out_max <- .check_weights(
    n_g = 3,
    n_t = 5,
    w_min = c(1, 1, 1),
    w_max = NULL
  )

  expect_equal(out_max$w_max, rep(5, 3))

})


test_that(".check_weights rejects invalid maximum constraints", {

  expect_error(
    .check_weights(4, 10, NULL, c(1, 2)),
    "w_max must have length 1 or n_g"
  )

  expect_error(
    .check_weights(4, 10, NULL, c(3, -1, 3, 3)),
    "w_max cannot contain negative values"
  )

  expect_error(
    .check_weights(4, 10, NULL, c(2, 2, 2, 2)),
    "Infeasible: sum\\(w_max\\) < n_t"
  )

})


test_that(".check_weights rejects invalid minimum constraints", {

  expect_error(
    .check_weights(4, 10, c(1, 2), NULL),
    "w_min must have length 1 or n_g"
  )

  expect_error(
    .check_weights(4, 10, c(1, -1, 1, 1), NULL),
    "w_min cannot contain negative values"
  )

  expect_error(
    .check_weights(4, 10, c(3, 3, 3, 3), NULL),
    "Infeasible: sum\\(w_min\\) > n_t"
  )

})


test_that(".check_weights rejects minimum weights exceeding maximum weights", {

  expect_error(
    .check_weights(
      n_g = 3,
      n_t = 10,
      w_min = c(1, 3, 2),
      w_max = c(2, 2, 3)
    ),
    "Infeasible"
  )

})


# propose_initial_weights -------------------------------------------------

test_that("propose_initial_weights returns valid unconstrained weights", {

  set.seed(123)

  w <- propose_initial_weights(
    n_g = 10,
    n_t = 50
  )

  expect_type(w, "integer")
  expect_length(w, 10)
  expect_equal(sum(w), 50)
  expect_true(all(w >= 0))

})


test_that("propose_initial_weights respects scalar constraints", {

  set.seed(123)

  w <- propose_initial_weights(
    n_g = 10,
    n_t = 50,
    w_min = 2,
    w_max = 8
  )

  expect_type(w, "double")
  expect_length(w, 10)
  expect_equal(sum(w), 50)
  expect_true(all(w >= 2))
  expect_true(all(w <= 8))

})


test_that("propose_initial_weights respects individual constraints", {

  set.seed(123)

  w_min <- c(1, 2, 0, 1, 0)
  w_max <- c(5, 5, 4, 6, 5)

  w <- propose_initial_weights(
    n_g = 5,
    n_t = 15,
    w_min = w_min,
    w_max = w_max
  )

  expect_type(w, "double")
  expect_length(w, 5)
  expect_equal(sum(w), 15)
  expect_true(all(w >= w_min))
  expect_true(all(w <= w_max))

})


test_that("propose_initial_weights handles exact minimum allocation", {

  w <- propose_initial_weights(
    n_g = 3,
    n_t = 6,
    w_min = c(1, 2, 3),
    w_max = c(3, 3, 3)
  )

  expect_equal(w, c(1L, 2L, 3L))

})


test_that("propose_initial_weights handles exact maximum allocation", {

  set.seed(123)
  w <- propose_initial_weights(
    n_g = 3,
    n_t = 6,
    w_max = c(1, 2, 3)
  )

  expect_equal(w, c(1L, 2L, 3L))

})


test_that("propose_initial_weights works when all weights are fixed", {

  w <- propose_initial_weights(
    n_g = 4,
    n_t = 10,
    w_min = c(1, 2, 3, 4),
    w_max = c(1, 2, 3, 4)
  )

  expect_equal(w, c(1L, 2L, 3L, 4L))

})


test_that("propose_initial_weights rejects infeasible constraints", {

  expect_error(
    propose_initial_weights(
      n_g = 4,
      n_t = 10,
      w_max = 2
    ),
    "Infeasible: sum\\(w_max\\) < n_t"
  )

  expect_error(
    propose_initial_weights(
      n_g = 4,
      n_t = 10,
      w_min = 3
    ),
    "Infeasible: sum\\(w_min\\) > n_t"
  )

})


test_that("propose_initial_weights rejects invalid constraint lengths", {

  expect_error(
    propose_initial_weights(
      n_g = 5,
      n_t = 10,
      w_min = c(1, 2)
    ),
    "w_min must have length 1 or n_g"
  )

  expect_error(
    propose_initial_weights(
      n_g = 5,
      n_t = 10,
      w_max = c(1, 2)
    ),
    "w_max must have length 1 or n_g"
  )

})


test_that("propose_initial_weights produces reproducible results with a seed", {

  set.seed(123)
  w1 <- propose_initial_weights(10, 50)

  set.seed(123)
  w2 <- propose_initial_weights(10, 50)

  expect_equal(w1, w2)

})


# modify_weights ----------------------------------------------------------

test_that("modify_weights preserves total population size", {

  set.seed(123)

  w <- c(3, 4, 2, 1)

  w_new <- modify_weights(w, n_t = 10)

  expect_equal(sum(w_new), sum(w))
  expect_length(w_new, length(w))

})


test_that("modify_weights changes exactly two individuals", {

  set.seed(123)

  w <- c(3, 4, 2, 1)

  w_new <- modify_weights(w, n_t = 10)

  differences <- w_new - w

  expect_equal(sum(differences), 0)
  expect_equal(sum(differences == -1), 1)
  expect_equal(sum(differences == 1), 1)
  expect_equal(sum(differences != 0), 2)

})


test_that("modify_weights respects minimum constraints", {

  set.seed(123)

  w <- c(2, 3, 4, 1)
  w_min <- c(1, 2, 3, 1)

  w_new <- modify_weights(
    w,
    w_min = w_min,
    n_t = 10
  )

  expect_true(all(w_new >= w_min))
  expect_equal(sum(w_new), sum(w))

})


test_that("modify_weights respects maximum constraints", {

  set.seed(123)

  w <- c(2, 3, 4, 1)
  w_max <- c(3, 4, 5, 2)

  w_new <- modify_weights(
    w,
    w_max = w_max,
    n_t = 10
  )

  expect_true(all(w_new <= w_max))
  expect_equal(sum(w_new), sum(w))

})


test_that("modify_weights respects individual minimum and maximum constraints", {

  set.seed(123)

  w <- c(2, 3, 4, 1)

  w_min <- c(1, 2, 3, 0)
  w_max <- c(3, 4, 5, 2)

  w_new <- modify_weights(
    w,
    w_min = w_min,
    w_max = w_max,
    n_t = 10
  )

  expect_true(all(w_new >= w_min))
  expect_true(all(w_new <= w_max))
  expect_equal(sum(w_new), 10)

})


test_that("modify_weights does not make null moves when alternatives exist", {

  set.seed(123)

  w <- c(2, 2, 2)

  w_new <- modify_weights(
    w,
    w_min = 0,
    w_max = 4,
    n_t = 6
  )

  expect_false(identical(w, w_new))

})


test_that("modify_weights errors when no weights can be decreased", {

  expect_error(
    modify_weights(
      w = c(1, 1, 1),
      w_min = c(1, 1, 1),
      n_t = 3
    ),
    "No weights can be decreased"
  )

})


test_that("modify_weights errors when no weights can be increased", {

  expect_error(
    modify_weights(
      w = c(1, 1, 1),
      w_max = c(1, 1, 1),
      n_t = 3
    ),
    "No weights can be increased"
  )

})


test_that("modify_weights rejects invalid constraints", {

  expect_error(
    modify_weights(
      w = c(2, 3, 4),
      w_min = c(1, 2),
      n_t = 9
    ),
    "w_min must have length 1 or n_g"
  )

  expect_error(
    modify_weights(
      w = c(2, 3, 4),
      w_max = c(2, 3, -1),
      n_t = 9
    ),
    "w_max cannot contain negative values"
  )

})




