#' Plot a scagnostic-based variable network
#'
#' Displays pairwise scagnostic scores as edge widths and relative
#' merits as node sizes, highlighting selected variables and pairs.
#'
#' @param result An object returned by scag_preprocess().
#' @param top_n Number of highest-scoring pairs to display.
#' @param show_labels Logical. Display pairwise scores.
#'
#' @return A ggraph plot.
#'
#' @examples
#' X <- gen_hidden_stringy(
#'   n = 500, p = 10, pattern = "cubic",
#'   theta = pi / 36, seed = 918
#' )
#' result <- scag_preprocess(X, rescale = TRUE)
#' plot_scag_network(result, top_n = 10)
#'
#' @export
plot_scag_network <- function(result, top_n = 15, show_labels = TRUE) {

  edges <- result$pair_scores |>
    dplyr::filter(value > 0) |>
    dplyr::slice_head(n = top_n) |>
    dplyr::mutate(
      selected_pair = var1 %in% result$selected_vars &
        var2 %in% result$selected_vars,
      label = if (show_labels) sprintf("%.2f", value) else ""
    )

  nodes <- result$variable_scores |>
    dplyr::filter(variable %in% c(edges$var1, edges$var2))

  graph <- igraph::graph_from_data_frame(
    edges, directed = FALSE, vertices = nodes
  )

  colours <- c("TRUE" = "#168F88", "FALSE" = "#94A3B8")

  ggraph::ggraph(graph, layout = "fr") +
    ggraph::geom_edge_link(
      ggplot2::aes(width = value, colour = selected_pair, label = label),
      alpha = 0.75,
      label_size = 3.5,
      label_colour = "grey25",
      angle_calc = "along",
      label_dodge = grid::unit(2.5, "mm")
    ) +
    ggraph::geom_node_point(
      ggplot2::aes(size = relative_merit, fill = selected),
      shape = 21, colour = "white", stroke = 1.2
    ) +
    ggraph::geom_node_text(
      ggplot2::aes(label = name),
      colour = "white", fontface = "bold", size = 4
    ) +
    ggraph::scale_edge_width(
      range = c(0.4, 4), name = "Scagnostic score"
    ) +
    ggraph::scale_edge_colour_manual(
      values = colours, guide = "none"
    ) +
    ggplot2::scale_size_continuous(
      range = c(7, 20), guide = "none"
    ) +
    ggplot2::scale_fill_manual(
      values = colours,
      name = "Variable",
      labels = c("TRUE" = "Selected", "FALSE" = "Excluded")
    ) +
    ggplot2::labs(
      title = "Scagnostic variable network",
      subtitle = paste("Top", nrow(edges), result$index, "pairs")
    ) +
    ggplot2::coord_equal(clip = "off") +
    ggraph::theme_graph() +
    ggplot2::guides(
      edge_width = ggplot2::guide_legend(order = 1, nrow = 1),
      fill = ggplot2::guide_legend(
        order = 2, nrow = 1,
        override.aes = list(size = 5, shape = 21)
      )
    ) +
    ggplot2::theme(
      legend.position = "bottom",
      legend.box = "vertical",
      legend.title = ggplot2::element_text(size = 9),
      legend.text = ggplot2::element_text(size = 8),
      legend.key.size = grid::unit(0.4, "cm"),
      legend.spacing.y = grid::unit(0, "cm"),
      legend.box.spacing = grid::unit(0.1, "cm"),
      plot.margin = ggplot2::margin(5, 5, 5, 5)
    )
}
