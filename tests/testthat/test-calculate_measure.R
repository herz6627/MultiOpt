
test_that("calculate_measure applies multiple measures correctly", {

  trait_data <- list(
    genetic = matrix(c(0, 1, 2, 1), ncol = 1),
    size = matrix(c(1, 2, 3, 4), ncol = 1)
  )

  measures <- list(
    genetic = function(v, w) sum(v * w),
    size = function(v, w) mean(v)
  )

  w <- c(1, 1, 0, 1)

  out <- calculate_measure(
    list_of_trait_data = trait_data,
    list_of_measures = measures,
    w = w
  )

  expect_named(out, c("genetic", "size"))
  expect_equal(out$genetic, 2)
  expect_equal(out$size, 2.5)
})

test_that("calculate_measure passes additional arguments", {

  trait_data <- list(
    size = matrix(c(1, 2, 3), ncol = 1)
  )

  measures <- list(
    size = weighted_mean_of_vector
  )

  args <- list(
    size = list(disp = 2)
  )

  out <- calculate_measure(
    trait_data,
    measures,
    args,
    w = c(1, 1, 1)
  )

  expect_equal(out$size, 0)
})

test_that("calculate_measure overwrites supplied weights with common weights", {

  trait_data <- list(
    size = matrix(c(1, 2, 3), ncol = 1)
  )

  measures <- list(
    size = weighted_mean_of_vector
  )

  args <- list(
    size = list(disp = 2, w = c(10, 10, 10))
  )

  out <- calculate_measure(
    trait_data,
    measures,
    args,
    w = c(1, 1, 0)
  )

  expect_equal(out$size, 0.5)
})

test_that("calculate_measure errors when a measure is missing", {

  trait_data <- list(
    genetic = matrix(c(0, 1, 2), ncol = 1)
  )

  measures <- list()

  expect_error(
    calculate_measure(trait_data, measures, w = c(1, 1, 1)),
    "No measure supplied for: genetic"
  )
})

test_that("calculate_measure errors when a measure is not a function", {

  trait_data <- list(
    genetic = matrix(c(0, 1, 2), ncol = 1)
  )

  measures <- list(genetic = 10)

  expect_error(
    calculate_measure(trait_data, measures, w = c(1, 1, 1)),
    "must be a function"
  )
})

# genetic measures ------------------------------------------------

test_that("nei_diversity calculates expected heterozygosity", {

  geno <- matrix(c(0, 1, 2, 1), ncol = 1)

  expect_equal(nei_diversity(geno), 0.5)
})

test_that("nei_diversity handles monomorphic loci", {

  geno <- matrix(c(0, 0, 0, 0), ncol = 1)

  expect_equal(nei_diversity(geno), 0)
})

test_that("nei_diversity incorporates individual weights", {

  geno <- matrix(c(0, 0, 2, 2), ncol = 1)

  # Equal weights: allele frequency = 0.5
  expect_equal(nei_diversity(geno), 0.5)

  # Only the first two individuals selected
  expect_equal(
    nei_diversity(geno, w = c(1, 1, 0, 0)),
    0
  )
})

test_that("nei_diversity gives consistent results across chunk sizes", {

  set.seed(123)

  geno <- matrix(
    sample(0:2, 100 * 25, replace = TRUE),
    nrow = 100
  )

  expect_equal(
    nei_diversity(geno, chunk_size = 5),
    nei_diversity(geno, chunk_size = 100)
  )
})

test_that("nei_diversity checks weight length", {

  geno <- matrix(c(0, 1, 2, 1), ncol = 1)

  expect_error(
    nei_diversity(geno, w = c(1, 1)),
    "nrow\\(v\\) does not equal length\\(w\\)"
  )
})


# Shannon diversity -------------------------------------------------------
test_that("shannon_diversity calculates q = 0, 1, and 2", {

  geno <- matrix(c(0, 1, 2, 1), ncol = 1)

  expect_equal(shannon_diversity(geno, q = 0), 2)
  expect_equal(shannon_diversity(geno, q = 1), 2)
  expect_equal(shannon_diversity(geno, q = 2), 2)
})

test_that("shannon_diversity handles monomorphic loci", {

  geno <- matrix(c(0, 0, 0, 0), ncol = 1)

  expect_equal(shannon_diversity(geno, q = 0), 1)
  expect_equal(shannon_diversity(geno, q = 1), 1)
  expect_equal(shannon_diversity(geno, q = 2), 1)
})

test_that("shannon_diversity reverses direction", {

  geno <- matrix(c(0, 1, 2, 1), ncol = 1)

  expect_equal(
    shannon_diversity(geno, q = 1, direction = -1),
    -shannon_diversity(geno, q = 1)
  )
})

test_that("shannon_diversity rejects invalid inputs", {

  expect_error(
    shannon_diversity(c(0, 1, 2)),
    "v must be a matrix"
  )

  expect_error(
    shannon_diversity(matrix(c(0, 1)), direction = 0),
    "direction"
  )
})


# allele enrichment -------------------------------------------------------
test_that("allele_enrichment calculates mean allele frequency", {

  geno <- matrix(c(0, 1, 2, 1), ncol = 1)

  expect_equal(allele_enrichment(geno), 0.5)
})

test_that("allele_enrichment incorporates locus weights", {

  geno <- matrix(
    c(0, 0,
      2, 2,
      0, 2,
      0, 0),
    nrow = 4,
    byrow = TRUE
  )

  # no weights
  expect_equal(
    allele_enrichment(geno),
    0.375
  )

  # yes weights
  expect_equal(
    allele_enrichment(geno, loc = c(1, 3)),
    0.43750
  )
})

test_that("allele_enrichment supports recessive inheritance", {

  geno <- matrix(c(0, 1, 2, 1), ncol = 1)

  expect_equal(allele_enrichment(geno), 0.5)
  expect_equal(allele_enrichment(geno, rec = TRUE), 0.25)
})

test_that("allele_enrichment reverses direction", {

  geno <- matrix(c(0, 1, 2, 1), ncol = 1)

  expect_equal(
    allele_enrichment(geno, direction = -1),
    -allele_enrichment(geno)
  )
})

# generic trait measures --------------------------------------------------

test_that("weighted_mean_of_vector calculates weighted deviation", {

  v <- matrix(c(1, 2, 3), ncol = 1)
  w <- c(1, 2, 1)

  expect_equal(
    weighted_mean_of_vector(v, w, disp = 2),
    0
  )

  expect_equal(
    weighted_mean_of_vector(v, w, disp = 0),
    2
  )
})

test_that("sum_of_squared_difference calculates weighted squared deviation", {

  v <- matrix(c(1, 2, 3), ncol = 1)
  w <- c(1, 2, 1)

  expect_equal(
    sum_of_squared_difference(v, w, disp = 2),
    2
  )
})

test_that("weighted_mean_of_absolute_difference calculates correctly", {

  v <- matrix(c(1, 2, 3), ncol = 1)
  w <- c(1, 2, 1)

  expect_equal(
    weighted_mean_of_absolute_difference(v, w, disp = 2),
    0.5
  )

  # measures reverse
  expect_equal(
    weighted_mean_of_vector(v, w, disp = 0, direction = -1),
    -2
  )
})


test_that("weighted trait measures reject incorrect dimensions", {

  v <- matrix(1:4, nrow = 2)
  w <- c(1, 1)

  expect_error(weighted_mean_of_vector(v, w), "only 1 column")
  expect_error(sum_of_squared_difference(v, w), "only 1 column")
  expect_error(weighted_mean_of_absolute_difference(v, w), "only 1 column")
})


test_that("weighted_mean_deviation_from_target is correct", {

  v <- matrix(c(1, 2, 3), ncol = 1)
  w <- c(1, 2, 1)

  expect_equal(
    weighted_mean_deviation_from_target(v, w, disp = 2),
    0
  )
})


# Pairwise measures -------------------------------------------------------

test_that("weighted_mean_of_pairwise_matrix calculates correctly", {

  sm <- matrix(
    c(0, 0.2, 0.4,
      0.2, 0, 0.6,
      0.4, 0.6, 0),
    nrow = 3,
    byrow = TRUE
  )

  w <- c(1, 1, 1)

  expect_equal(
    weighted_mean_of_pairwise_matrix(sm, w),
    0.4
  )

  # handles unselected individuals
  expect_equal(
    weighted_mean_of_pairwise_matrix(sm, c(1, 1, 0)),
    0.2
  )

})


test_that("weighted_mean_of_pairwise_matrix handles repeated selections", {

  sm <- matrix(
    c(0, 0.2,
      0.2, 0),
    nrow = 2,
    byrow = TRUE
  )

  # Two selections of individual 1 and one of individual 2
  expect_equal(
    weighted_mean_of_pairwise_matrix(sm, c(2, 1)),
    (2 * 0.2) / 3
  )
})

test_that("weighted_mean_of_pairwise_matrix returns NA with fewer than two selections", {

  sm <- matrix(
    c(0, 0.2,
      0.2, 0),
    nrow = 2
  )

  expect_true(
    is.na(weighted_mean_of_pairwise_matrix(sm, c(1, 0)))
  )
})

test_that("weighted_mean_of_pairwise_matrix validates dimensions", {

  sm <- matrix(1:9, nrow = 3)

  expect_error(
    weighted_mean_of_pairwise_matrix(sm, c(1, 1)),
    "Length of w"
  )

  expect_error(
    weighted_mean_of_pairwise_matrix(matrix(1:6, nrow = 2), c(1, 1)),
    "pairwise matrix"
  )
})


# Distribution measures ---------------------------------------------------

## Wasserstein ------------------------------------------------------------

test_that("wasserstein_measure is zero for identical distributions", {

  v <- matrix(c(1, 2, 3, 4), ncol = 1)
  w <- c(1, 1, 1, 1)

  expect_equal(
    wasserstein_measure(v, w),
    0
  )
})

test_that("wasserstein_measure is negative for different distributions", {

  v <- matrix(c(1, 2, 3, 4), ncol = 1)
  w <- c(0, 0, 1, 1)

  expect_lt(wasserstein_measure(v, w), 0)
})

test_that("wasserstein_measure rejects non-integer weights", {

  v <- matrix(c(1, 2, 3), ncol = 1)

  expect_error(
    wasserstein_measure(v, c(0.5, 1, 1)),
    "non-negative integer"
  )
})

# trait bin filling ------------------------------------------------------
test_that("trait_coverage returns one when all individuals are selected", {

  v <- matrix(1:10, ncol = 1)
  w <- rep(1, 10)

  expect_equal(
    trait_coverage(v, w, n_bins = 5),
    1
  )
})

test_that("trait_coverage decreases when fewer trait bins are represented", {

  v <- matrix(1:10, ncol = 1)

  full <- trait_coverage(v, rep(1, 10), n_bins = 5)

  subset <- trait_coverage(
    v,
    c(1, 1, 1, 1, 1, 0, 0, 0, 0, 0),
    n_bins = 5
  )

  expect_lt(subset, full)
})

test_that("trait_coverage is unaffected by repeated selections within an occupied bin", {

  v <- matrix(1:10, ncol = 1)

  expect_equal(
    trait_coverage(v, rep(1, 10), n_bins = 5),
    trait_coverage(v, c(5, 1, 1, 1, 1, 1, 1, 1, 1, 1), n_bins = 5)
  )
})

test_that("trait_coverage warns when n_bins exceeds available observations", {

  v <- matrix(1:5, ncol = 1)

  expect_warning(
    trait_coverage(v, rep(1, 5), n_bins = 10),
    "n_bins > sum"
  )
})

