#' Interactive scree plot of pairwise scagnostic scores
#'
#' Displays ranked pairwise scagnostic scores, highlighting pairs
#' formed from selected variables.
#'
#' @param x An object returned by scag_preprocess().
#'
#' @return An interactive plotly scree plot.
#'
#' @examples
#' X <- gen_hidden_stringy(n = 500, p = 10, pattern = "cubic",
#'                        theta = pi/36, seed = 918)
#' result <- scag_preprocess(X, rescale = TRUE)
#' plot_scag_scree(result)
#'
#' @export
plot_scag_scree <- function(x) {

  plot_data <- x$pair_scores |>
    dplyr::mutate(
      position = dplyr::row_number(),
      selected = ifelse(
        var1 %in% x$selected_vars & var2 %in% x$selected_vars,
        "Selected", "Not selected"
      ),
      hover = paste0(
        "Pair: ", var1, " - ", var2,
        "<br>Rank: ", rank,
        "<br>", x$index, ": ", round(value, 4),
        "<br>Status: ", selected
      )
    )

  plotly::plot_ly(
    data = plot_data,
    x = ~position,
    y = ~value,
    type = "scatter",
    mode = "lines",
    line = list(color = "#64748B"),
    hoverinfo = "skip",
    showlegend = FALSE
  ) |>
    plotly::add_markers(
      color = ~selected,
      colors = c(
        "Selected" = "#168F88",
        "Not selected" = "#94A3B8"
      ),
      marker = list(size = 7),
      text = ~hover,
      hoverinfo = "text",
      showlegend = TRUE
    ) |>
    plotly::layout(
      title = "Pairwise scagnostic scree plot",
      xaxis = list(title = "Ranked pair position"),
      yaxis = list(title = x$index)
    )
}
