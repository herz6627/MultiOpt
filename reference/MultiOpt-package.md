# MultiOpt: Multi-objective Optimization for Conservation

The package uses simulated annealing to identify selections that balance
competing objectives, allowing users to evaluate trade-offs among
genetic, phenotypic, ecological, and other measures of diversity.

## Details

### Multi-objective optimization

MultiOpt implements a simulated annealing framework for optimizing
selections across multiple objectives simultaneously. Unlike
single-objective approaches, multi-objective optimization allows users
to examine trade-offs among competing conservation goals without
requiring objectives to be combined into a single composite score.

Users can define custom objective functions, specify whether objectives
should be maximized or minimized, and adjust the relative importance and
constraints associated with individual objectives.

### Pareto optimization

The package identifies Pareto-optimal solutions, representing selections
for which no objective can be improved without compromising at least one
other objective. These solutions provide a framework for evaluating
trade-offs and identifying selections that balance competing
conservation priorities.

### Applications

MultiOpt was developed with ex situ conservation collections in mind,
including collections maintained by botanical gardens and zoological
institutions. However, its flexible objective functions allow
application to a broader range of conservation planning, restoration,
and resource allocation problems.

### Main functions

The package includes functions for:

- Running multi-objective simulated annealing optimization using
  [`multiopt_sa()`](https://herz6627.github.io/MultiOpt/reference/multiopt_sa.md).

- Evaluating optimization results and exploring Pareto-optimal
  solutions.

- Visualizing optimization results using
  [`plot_chain()`](https://herz6627.github.io/MultiOpt/reference/plot_chain.md),
  [`plot_pareto()`](https://herz6627.github.io/MultiOpt/reference/plot_pareto.md),
  and
  [`plot_selection()`](https://herz6627.github.io/MultiOpt/reference/plot_selection.md).

This R package is very similar to and utilizes the core functionality of
the R package OptGenMix (jasongbragg/OptGenMix). MultiOpt expands
OptGenMix to allow for more than two traits to be considered at once,
which can be helpful when considering multiple forms of variation for
your ex situ collection. Some of the publications OptGenMix has been
used in include:

*Bragg, Jason G., et al. "Optimizing the genetic composition of a
translocation population: Incorporating constraints and conflicting
objectives." Molecular Ecology Resources 20.1 (2020): 54-65.*

*Dimon, Richard J., et al. "Integrating Genomic and Climate Data to
Design Representative Seed Production Areas: A Pragmatic Workflow for
Climate‐Adjusted Provenancing." Ecology and Evolution 16.1 (2026):
e72658.*

*Bragg, Jason G., et al. "Conserving the genetic diversity of condemned
populations: Optimizing collections and translocation." Evolutionary
Applications 14.5 (2021): 1225-1238.*

## See also

[`multiopt_sa()`](https://herz6627.github.io/MultiOpt/reference/multiopt_sa.md),
[`plot_chain()`](https://herz6627.github.io/MultiOpt/reference/plot_chain.md),
[`plot_pareto()`](https://herz6627.github.io/MultiOpt/reference/plot_pareto.md),
[`plot_selection()`](https://herz6627.github.io/MultiOpt/reference/plot_selection.md)

## Author

**Maintainer**: Sarah Herzog <sherzog@mobot.org>
