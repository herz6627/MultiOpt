#' Determine annealing temperature
#'
#'
#' @param s Integer. Current time step.
#' @param max_steps Numeric scalar. Maximum allowed time steps.
#' @param max_t Numeric scalar. Maximum allowed temperature.
#' @param min_t Numeric scalar. Minimum allowed temperature. Only relevant when nda = TRUE.
#' @param nda Logical. If TRUE, indicates to hold temp at minimum temperature to allow exploration of Pareto front.
#'
#' @returns A numeric scalar of current annealing temperature.
#' @export
temp_scheduler <- function(s, max_steps, max_t, min_t = 0, nda = FALSE) {


  if(length(s) != 1 || !is.numeric(s) || is.na(s) || s < 0) {
    stop("`s` must be a non-negative numeric scalar.")
  }

  if(length(max_steps) != 1 || !is.numeric(max_steps) ||
      is.na(max_steps) || max_steps <= 0) {
    stop("`max_steps` must be a positive numeric scalar.")
  }

  if(length(max_t) != 1 || !is.numeric(max_t) ||
      is.na(max_t) || max_t < 0) {
    stop("`max_t` must be a non-negative numeric scalar.")
  }

  if(length(min_t) != 1 || !is.numeric(min_t) ||
      is.na(min_t) || min_t < 0 || min_t > max_t) {
    stop("`min_t` must be a non-negative numeric scalar no greater than `max_t`.")
  }

  if (s > max_steps) {
    stop("`s` must not exceed `max_steps`.")
  }


  proportion_ahead = 1 - s/max_steps

  t <- proportion_ahead * max_t

  # adjust temp if we are exploring nd solutions
  if (nda) {

    if (t < min_t) {

      t <- min_t

    }
  }

  return(t)
}
