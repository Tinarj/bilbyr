# Stringy05 ---------------------------------------------------------------

#' Stringy05 Projection Pursuit Index
#'
#' Measures stringy structures in a two-dimensional projection using
#' the original 2005 version of the Stringy scagnostic introduced by
#' Wilkinson, Anand, and Grossman (2005) in Graph-Theoretic Scagnostics.
#'
#' This function uses the implementation of Stringy05 provided by
#' \code{sc_stringy05()} in the \pkg{cassowaryr} package and adapts
#' it for use as a projection pursuit index in guided tours.
#'
#' @details
#' The Stringy05 index is defined as the ratio of the weighted diameter
#' of the minimum spanning tree (MST) to the total length of its edges.
#'
#' The index ranges from 0 to 1, with higher values indicating
#' elongated, curve-like structures with little or no branching.
#' It can detect both linear and nonlinear patterns.
#'
#' When \code{rescale = TRUE}, a sample-size-dependent Gaussian noise
#' threshold is used to suppress scores associated with unstructured
#' Gaussian data.
#'
#' @param rescale Logical. Whether to rescale the index using
#'   the sample-size-dependent Gaussian noise baseline.
#'   Defaults to TRUE.
#'
#' @return A projection pursuit index function that accepts a
#'   two-dimensional projected data matrix and returns a numeric
#'   Stringy05 score.
#'
#' @references
#' Wilkinson, L., Anand, A., and Grossman, R. (2005).
#' Graph-Theoretic Scagnostics.
#' IEEE Symposium on Information Visualization, pp. 157--164.
#' \doi{10.1109/INFOVIS.2005.1532142}
#'
#' @seealso \code{\link[cassowaryr]{sc_stringy05}}
#'
#' @examples
#' # Generate a nonlinear structure
#' x <- runif(500, -1, 1)
#' mat <- cbind(x, x^2)
#'
#' # Calculate the rescaled Stringy05 index
#' index <- stringy05(rescale = TRUE)
#' index(mat)
#'
#' @export
stringy05 <- function(rescale = TRUE) {
  function(mat) {
    cassowaryr::sc_stringy05(
      mat[, 1],
      mat[, 2],
      rescale = rescale
    )
  }
}
