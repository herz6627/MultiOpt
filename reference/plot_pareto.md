# Visualize pairwise Pareto trade-offs

Generates a grid of pairwise scatterplots showing trade-offs among
traits in a Pareto archive. Optionally overlays results from
multi-objective and single-objective optimization runs for comparison.

## Usage

``` r
plot_pareto(
  archive_list,
  multi_list = NULL,
  single_list = NULL,
  measure_type = NULL
)
```

## Arguments

- archive_list:

  A list containing Pareto archive output, expected to include an
  element `archive_summary` with trait values. Either \$archive from
  `multiopt_sa` or `rand_multiopt` or output from `explore_pareto`

- multi_list:

  Optional list containing multi-objective optimization results from
  `rand_multiopt` or `multiopt_sa`. Must include either
  `measure_summaries` or `final_selection$measure_summary`.

- single_list:

  Optional list of single-objective optimization results from
  `singleopt_context`.

- measure_type:

  Optional list of direction of optimization. List elements should have
  the same names as traits in archive_list and values should be
  `"minimize"`, `"maximize"`, or `"diversify"`. Arrows run along the
  corresponding axis for a trait.

## Value

A patchwork object consisting of multiple ggplot2 pairwise scatterplots
with shared legends.

## Details

Required packages: ggplot2, dplyr, patchwork.

Note that simulated annealing as used here is trying to maximize values.
Therefore, raw output from MultiOpt SA simulations will be maximizing.
If you back transform trait values to their original scale then you will
be possibly maximizing, minimizing, or diversifying.

## Examples

``` r

# simulate data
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

# scale data
trait_list_scaled <- scale_traits(trait_list)

sa_args = list(
trait_list = trait_list_scaled,
measure_list = measure_list,
measure_args_list = args_list,
n_t = 10, # select 10 individuals
weights_max = 1, # individuals can only be selected once
nda = TRUE
)

# \donttest{
test = rand_multiopt(n_runs = 3, multiopt_args = sa_args)
#> Starting simulation at 2026-12-11 14:37:31.330307 
#> Work completed in 0.13 minutes

# plot the pareto front
plot_pareto(archive_list = test$archive)


# You can also add multi- and single- objective outputs

# single objective simulation
single_out <-
 singleopt_context(
   trait_list = trait_list_scaled,
   measure_list = measure_list,
   measure_args_list = args_list,
   n_t = 10,
   n_runs = 3,
   verbose = FALSE
 )

 plot_pareto(archive_list = test$archive,
  multi_list = test,
  single_list = single_out
 )


# and you can additionally add some arrows which helps viewers remember what
# direction we are trying to optimize.

 plot_pareto(archive_list = test$archive,
  multi_list = test,
  single_list = single_out,
  measure_type = list(x = "maximize", y = "maximize")
 )

# }

```
