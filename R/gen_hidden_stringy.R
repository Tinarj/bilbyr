#' Generate High-Dimensional Data with Hidden Stringy Structure
#'
#' Generates nonlinear patterns hidden by mixing signal and Gaussian
#' nuisance variables through orthogonal rotations.
#' Additional irrelevant variables are generated from a standard
#' Gaussian distribution.
#'
#' @param n Number of observations (default 500).
#' @param p Number of variables (default 10).
#' @param pattern One of "cubic", "quartic", "sine", or "two_moons".
#' @param theta Rotation angle in radians (default pi / 4).
#' @param seed Random seed (default 918).
#'
#' @return A tibble with n rows and p variables.
#'
#' @examples
#' dat <- gen_hidden_stringy()
#' dat <- gen_hidden_stringy(pattern = "sine", theta = pi / 6)
#'
#' @export
gen_hidden_stringy <- function(
    n = 500,
    p = 10,
    pattern = "cubic",
    theta = pi / 4,
    seed = 918
) {

  pattern <- match.arg(
    pattern,
    c("cubic", "quartic", "sine", "two_moons")
  )

  set.seed(seed)

  # Generate structure
  if (pattern == "two_moons") {

    group <- sample(rep(1:2, length.out = n))
    angle <- runif(n, 0, pi)

    s1 <- ifelse(
      group == 1,
      cos(angle),
      1 - cos(angle)
    )

    s2 <- ifelse(
      group == 1,
      sin(angle),
      0.5 - sin(angle)
    )

  } else {

    t <- runif(n, min = -1, max = 1)

    s1 <- t

    if (pattern == "cubic") {
      s2 <- poly(t, degree = 3)[, 3]
    } else if (pattern == "quartic") {
      s2 <- poly(t, degree = 4)[, 4]
    } else if (pattern == "sine") {
      s2 <- sin(pi * t)
    }
  }

  # Standardise structure variables
  s1 <- as.numeric(scale(s1))
  s2 <- as.numeric(scale(s2))

  # Independent nuisance variables
  n1 <- rnorm(n, mean = 0, sd = 1)
  n2 <- rnorm(n, mean = 0, sd = 1)

  # Mix structure and nuisance variables
  x1 <-  cos(theta) * s1 + sin(theta) * n1
  x3 <- -sin(theta) * s1 + cos(theta) * n1

  x2 <-  cos(theta) * s2 + sin(theta) * n2
  x4 <- -sin(theta) * s2 + cos(theta) * n2

  hidden_stringy <- tibble::tibble(
    x1 = x1,
    x2 = x2,
    x3 = x3,
    x4 = x4
  )

  # Add irrelevant Gaussian noise variables
  if (p > 4) {

    extra_noise <- matrix(
      rnorm(n * (p - 4), sd = 1),
      nrow = n,
      ncol = p - 4
    )

    colnames(extra_noise) <- paste0("x", 5:p)

    hidden_stringy <- dplyr::bind_cols(
      hidden_stringy,
      tibble::as_tibble(extra_noise)
    )
  }

  return(hidden_stringy)
}
