# Helper data -------------------------------------------------------------

make_sa_inputs <- function() {

  set.seed(123)

  trait_list <- list(
    trait1 = matrix(c(1, 2, 3, 4, 5), ncol = 1),
    trait2 = matrix(c(5, 4, 3, 2, 1), ncol = 1)
  )

  measure_list <- list(
    trait1 = function(v, w) sum(v * w) / sum(w),
    trait2 = function(v, w) sum(v * w) / sum(w)
  )

  measure_args_list <- list(
    trait1 = NULL,
    trait2 = NULL
  )

  list(
    trait_list = trait_list,
    measure_list = measure_list,
    measure_args_list = measure_args_list
  )
}

make_plot_data <- function() {

  trait_list <- list(
    height = data.frame(height = c(1, 2, 3, 4, 5)),
    width = data.frame(width = c(5, 4, 3, 2, 1)),
    flowering = data.frame(flowering = c(2, 3, 1, 5, 4))
  )

  # Rows = replicates; columns = individuals
  selected <- matrix(
    c(
      1, 1, 0, 0, 1,
      1, 0, 1, 0, 1,
      0, 1, 1, 1, 0,
      1, 1, 0, 1, 0
    ),
    nrow = 4,
    byrow = TRUE
  )

  list(
    trait_list = trait_list,
    selected = selected
  )
}


make_pareto_data <- function() {

  archive_list <- list(
    archive_summary = data.frame(
      height = c(1, 2, 3, 4, 5),
      width = c(5, 4, 3, 2, 1),
      flowering = c(2, 3, 1, 5, 4)
    )
  )

  multi_list <- list(
    measure_summaries = data.frame(
      height = c(2, 3, 4),
      width = c(4, 3, 2),
      flowering = c(3, 2, 4)
    )
  )

  single_list <- list(
    measure_summaries = list(
      height = data.frame(
        height = c(3, 4),
        width = c(2, 3),
        flowering = c(4, 5)
      ),
      width = data.frame(
        height = c(1, 2),
        width = c(4, 5),
        flowering = c(2, 3)
      )
    )
  )

  list(
    archive_list = archive_list,
    multi_list = multi_list,
    single_list = single_list
  )
}


make_rand_inputs <- function(nda = FALSE) {

  x <- make_sa_inputs()

  multiopt_args <- list(
    trait_list = x$trait_list,
    measure_list = x$measure_list,
    measure_args_list = x$measure_args_list,
    n_t = 2,
    weights_max = 1,
    max_steps = 5,
    nda = nda,
    nd_samples = 100,
    verbose = FALSE
  )

  multiopt_args
}

make_multiopt_output <- function() {

  list(
    final_selection = list(
      measure_summary = data.frame(
        height = 0.5,
        width = 0.25
      )
    ),

    chain = list(
      values = matrix(
        c(
          0, 0.25,
          0.5, 0.75,
          1, 0.5
        ),
        nrow = 3,
        byrow = TRUE,
        dimnames = list(
          NULL,
          c("height", "width")
        )
      )
    ),

    archive = list(
      archive_summary = data.frame(
        height = c(0, 0.5, 1),
        width = c(1, 0.5, 0)
      ),
      weights = matrix(1, nrow = 3, ncol = 2)
    ),

    other_output = "unchanged"
  )
}

make_unscale_traits <- function() { # match output from MultiOpt

  list(
    height = matrix(c(10, 20, 30, 40, 50), ncol = 1),
    width = matrix(c(100, 200, 300, 400, 500), ncol = 1)
  )
}

make_rand_multiopt_output <- function() {

  list(
    measure_summaries = data.frame(
      height = c(0, 0.5, 1),
      width = c(1, 0.5, 0)
    ),

    archive = list(
      archive_summary = data.frame(
        height = c(0, 0.5, 1),
        width = c(1, 0.5, 0)
      ),
      weights = matrix(1, nrow = 3, ncol = 2)
    ),

    other_output = "unchanged"
  )
}

make_singleopt_output <- function() {

  list(
    measure_summaries = list(

      height = data.frame(
        height = c(0.5, 1),
        width = c(0.25, 0.5)
      ),

      width = data.frame(
        height = c(0, 0.5),
        width = c(0.5, 1)
      )
    ),

    other_output = "unchanged"
  )
}
