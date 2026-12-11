# Multiple runs of simulated annealing

This is a wrapper function around
[`multiopt_sa()`](https://herz6627.github.io/MultiOpt/reference/multiopt_sa.md)
for multiple replicates of the simulated annealing process. Results are
summarized and condensed. Process can be run in parallel using the
`future` package.

## Usage

``` r
rand_multiopt(n_runs = 20, parallel = F, multiopt_args, verbose = T)
```

## Arguments

- n_runs:

  Integer. How many randomizations to run.

- parallel:

  Logical; whether to run in parallel. If TRUE, user will need to set up
  the session using
  [`future::plan()`](https://future.futureverse.org/reference/plan.html)

- multiopt_args:

  List of arguments to supply to `multiopt_sa`

- verbose:

  Whether status updates should be printed to the console.

## Value

a list containing:

- measure_summaries:

  Table containing the final objective values.

- individs_selected:

  Matrix of weights for each individual (columns) for each randomization
  (row).

- archive:

  If `nda = TRUE`, a list containing archived non-dominated solutions
  (`archive_summary`) and associated weights (`archive_weights`);
  otherwise `NULL`. Archive is the combined archives over all
  randomizations.

## Examples

``` r

library(future)

future::plan(multisession, workers = 4) # multisession indicates this is run on this computer


set.seed(12345)
n = 100
x = rnorm(n = n, mean = 120, sd = 2)
y = x * 3 + rnorm(n = n, mean = 0, sd = 20)
dat = data.frame(x = x, y = y)

trait_list = list(
x = as.matrix(dat$x),
y = as.matrix(dat$y)
)

measure_list = list(
 x = weighted_mean_of_vector,
 y = weighted_mean_of_vector
)

args_list = list(
 x = NULL,
 y = list(direction = -1)
)

trait_list_scaled <- scale_traits(trait_list)

sa_args = list(
trait_list = trait_list_scaled,
measure_list = measure_list,
measure_args_list = args_list,
n_t = 10,
weights_max = 1,
max_steps = 500, # should add more when doing a full run
nda = TRUE,
nd_samples = 500
)

# \donttest{
test = rand_multiopt(n_runs = 3, multiopt_args = sa_args, parallel = TRUE)
#> Starting simulation at 2026-12-11 14:37:47.937438 
#> Work completed in 0.01 minutes
str(test)
#> List of 3
#>  $ measure_summaries: num [1:3, 1:2] 0.745 0.735 0.704 -0.306 -0.222 ...
#>   ..- attr(*, "dimnames")=List of 2
#>   .. ..$ : NULL
#>   .. ..$ : chr [1:2] "x" "y"
#>  $ individs_selected: num [1:3, 1:100] 0 0 0 0 0 0 0 0 0 1 ...
#>  $ archive          :List of 2
#>   ..$ archive_summary: num [1:12, 1:2] 0.8 0.799 0.796 0.735 0.71 ...
#>   .. ..- attr(*, "dimnames")=List of 2
#>   .. .. ..$ : NULL
#>   .. .. ..$ : chr [1:2] "x" "y"
#>   ..$ archive_weights: num [1:12, 1:100] 0 0 0 0 0 0 0 0 0 0 ...
# }

future::plan(sequential) # close extra sessions
```
