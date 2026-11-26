library(tidyverse)

set.seed(946)

n <- 500

simple_stringy <- tibble(
  x1 = runif(n, min = -1, max = 1),
  x2 = sin(pi * x1) + rnorm(n, 0, 0.01),
  x3 = rnorm(n),
  x4 = rnorm(n)
)

# Save dataset
usethis::use_data(
  simple_stringy,
  overwrite = TRUE
)
