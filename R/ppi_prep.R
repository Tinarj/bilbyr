#' Preprocess high-dimensional data using scagnostics
#'
#' Calculates pairwise scagnostic scores and ranks variables based
#' on their total contribution to these scores. Variables are selected
#' using the largest gap between consecutive relative merits.
#'
#' Constructs an initial orthonormal projection basis for each
#' retained pair. Each basis has p rows and two columns, where
#' p is the number of numeric variables in the original dataset.
#' These bases can be used to initialise projection pursuit
#' searches from interesting pairwise projections.
#'
#' @param data A data frame or numeric matrix.
#' @param scag Scagnostic to calculate, e.g. "stringy05".
#' @param rescale Logical. Apply rescaling if supported. Defaults to FALSE.
#' @param ... Additional arguments passed to the scagnostic function.
#'
#' @return An object of class \code{bilby_preprocess} containing:
#'   \describe{
#'     \item{pair_scores}{Pairwise scagnostic scores and ranks.}
#'     \item{variable_scores}{Variable weights, relative merits,
#'       ranks, gaps and selection status.}
#'     \item{selected_vars}{Variables retained above the largest merit gap.}
#'     \item{top_pairs}{Pairs formed from selected variables.}
#'      \item{initial_bases}{A list of orthonormal p by 2 projection
#'       matrices, one for each retained variable pair, ordered
#'       by decreasing scagnostic score.}
#'     \item{index}{The scagnostic used.}
#'   }
#'
#' @examples
#' result <- scag_preprocess(
#'   simple_stringy,
#'   scag = "stringy05",
#'   rescale = TRUE
#' )
#'
#' result$selected_vars
#' result$initial_bases
#'
#' @export
scag_preprocess <- function(
    data,
    scag = "stringy05",
    rescale = FALSE,
    ...
) {

  data <- data |>
    tibble::as_tibble() |>
    dplyr::select(dplyr::where(is.numeric))

  p <- ncol(data)

  # Select scagnostic
  scag_fun <- getExportedValue(
    "cassowaryr", paste0("sc_", scag)
  )

  args <- list(...)

  if (rescale) {
    args$rescale <- TRUE
  }

  # Calculate and rank pairwise scagnostic scores
  pairs <- utils::combn(names(data), 2)

  pair_scores <- tibble::tibble(
    var1 = pairs[1, ],
    var2 = pairs[2, ]
  ) |>
    dplyr::mutate(
      value = purrr::map2_dbl(var1, var2, \(a, b) {
        as.numeric(do.call(
          scag_fun,
          c(list(x = data[[a]], y = data[[b]]), args)
        ))
      })
    ) |>
    dplyr::arrange(dplyr::desc(value)) |>
    dplyr::mutate(
      rank = dplyr::min_rank(dplyr::desc(value))
    )

  # Calculate variable weights and relative merits
  variable_scores <- dplyr::bind_rows(
    pair_scores |>
      dplyr::transmute(variable = var1, weight = value),
    pair_scores |>
      dplyr::transmute(variable = var2, weight = value)
  ) |>
    dplyr::group_by(variable) |>
    dplyr::summarise(
      weight = sum(weight),
      .groups = "drop"
    ) |>
    dplyr::mutate(
      relative_merit = if (sum(weight) > 0) {
        weight / sum(weight)
      } else {
        0
      }
    ) |>
    dplyr::arrange(dplyr::desc(relative_merit)) |>
    dplyr::mutate(
      rank = dplyr::min_rank(dplyr::desc(relative_merit))
    )
  merits <- variable_scores$relative_merit
  gaps <- -diff(merits)


  cutoff_position <- if (max(gaps) > 0) {
    which.max(gaps)
  } else {
    p
  }

  cutoff <- merits[cutoff_position]

  # Select variables
  variable_scores <- variable_scores |>
    dplyr::mutate(selected = relative_merit >= cutoff)

  selected_vars <- variable_scores |>
    dplyr::filter(selected) |>
    dplyr::pull(variable)

  # Retain pairs among selected variables
  top_pairs <- pair_scores |>
    dplyr::filter(
      var1 %in% selected_vars,
      var2 %in% selected_vars
    )

  # Construct initial basis for each retained pair
  initial_bases <- purrr::map2(
    top_pairs$var1,
    top_pairs$var2,
    \(a, b) {

      basis <- matrix(
        0,
        nrow = ncol(data),
        ncol = 2,
        dimnames = list(
          names(data),
          c("axis1", "axis2")
        )
      )

      basis[a, 1] <- 1
      basis[b, 2] <- 1

      basis
    }
  )

  names(initial_bases) <- paste(
    top_pairs$var1,
    top_pairs$var2,
    sep = "-"
  )

  structure(
    list(
      pair_scores = pair_scores,
      variable_scores = variable_scores,
      selected_vars = selected_vars,
      top_pairs = top_pairs,
      initial_bases = initial_bases,
      index = scag
    ),
    class = "bilby_preprocess"
  )
}
