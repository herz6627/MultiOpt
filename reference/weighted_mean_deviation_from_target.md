# Compute Weighted Mean Deviation from a Target

Calculates a score reflecting how closely the weighted mean of a numeric
vector matches a specified target value. This can be used as an
optimization objective to select collections whose weighted mean
approaches a desired value. Higher scores indicate a closer match.

## Usage

``` r
weighted_mean_deviation_from_target(v, w, disp = 0.5, direction = 1)
```

## Arguments

- v:

  single-column matrix of numeric values. Will be coerced to a vector.

- w:

  Numeric vector of individual weights with same length as `v`.

- disp:

  The target value for the weighted mean. Defaults to 0.5.

- direction:

  Direction multiplier applied to the metric: -1 for minimization or 1
  for maximization.

## Value

A numeric score, with higher values indicating a closer match to the
target when `direction = 1`.

## Details

The function calculates the absolute deviation between the weighted mean
and the target, then negates it so that a perfect match scores zero and
increasingly poor matches have increasingly negative scores.

The weighted mean is:

\$\$ \bar{v}\_w = \frac{\sum\_{i=1}^{n} w_i v_i}{\sum\_{i=1}^{n} w_i}
\$\$

The optimization score is:

\$\$ S = -\left\|\bar{v}\_w - disp\right\| \$\$

where \\v_i\\ is the value of individual \\i\\, \\w_i\\ is its
corresponding weight, and \\disp\\ is the target weighted mean. The
score is maximized at zero when the weighted mean equals the target.
More negative scores indicate greater deviation from the target.

## Examples

``` r
v <- matrix(c(0, 0, 1, 1, 1, 0))
w <- rep(1, 6)

# Target a mean of 0.5 for binary data
weighted_mean_deviation_from_target(v, w, disp = 0.5)
#> [1] 0

# Target a mean of 10 for continuous data
v <- matrix(c(8, 10, 12))
weighted_mean_deviation_from_target(v, w = c(1, 2, 1), disp = 10)
#> [1] 0
```
