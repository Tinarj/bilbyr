#' Plot pairwise scagnostic scores using an UpSet plot
#'
#' Displays the highest-scoring variable pairs, with variables
#' ordered by relative merit and retained pairs highlighted.
#'
#' @param result An object returned by scag_preprocess().
#' @param top_n Number of highest-scoring pairs to display.
#'
#' @return A combined ggplot.
#'
#' @examples
#' X <- gen_hidden_stringy(n = 500, p = 10, pattern = "cubic",
#'                        theta = pi/36, seed = 918)
#' result <- scag_preprocess(X, rescale = TRUE)
#' plot_scag_upset(result, top_n = 10)
#'
#' @export
plot_scag_upset <- function(result, top_n = 15) {

  pairs <- result$pair_scores |>
    dplyr::slice_head(n = top_n) |>
    dplyr::mutate(
      pair_id = dplyr::row_number(),
      selected = var1 %in% result$selected_vars &
        var2 %in% result$selected_vars
    )

  variables <- result$variable_scores$variable
  variables <- variables[variables %in% c(pairs$var1, pairs$var2)]

  colours <- c("TRUE" = "#168F88", "FALSE" = "#94A3B8")

  x_scale <- ggplot2::scale_x_continuous(
    limits = c(0.5, nrow(pairs) + 0.5), expand = c(0, 0)
  )

  base_theme <- ggplot2::theme_minimal() +
    ggplot2::theme(
      axis.text.x = ggplot2::element_blank(),
      axis.ticks = ggplot2::element_blank(),
      panel.grid = ggplot2::element_blank()
    )

  # Pairwise scores
  p_scores <- ggplot2::ggplot(
    pairs, ggplot2::aes(pair_id, value, fill = selected)
  ) +
    ggplot2::geom_col(width = 0.65) +
    ggplot2::geom_text(
      ggplot2::aes(label = sprintf("%.2f", value)),
      vjust = -0.5, size = 3
    ) +
    ggplot2::scale_fill_manual(values = colours, guide = "none") +
    ggplot2::scale_y_continuous(
      expand = ggplot2::expansion(mult = c(0, 0.15))
    ) +
    x_scale + base_theme +
    ggplot2::labs(x = NULL, y = result$index)

  p_pairs <- ggplot2::ggplot(
    pairs, ggplot2::aes(x = pair_id, colour = selected)
  ) +
    ggplot2::geom_segment(
      ggplot2::aes(xend = pair_id, y = var1, yend = var2),
      linewidth = 1
    ) +
    ggplot2::geom_point(ggplot2::aes(y = var1), size = 3.5) +
    ggplot2::geom_point(ggplot2::aes(y = var2), size = 3.5) +
    ggplot2::scale_y_discrete(limits = rev(variables)) +
    ggplot2::scale_colour_manual(
      values = colours,
      labels = c("TRUE" = "Selected pair", "FALSE" = "Other pair"),
      name = NULL
    ) +
    x_scale + base_theme +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme(legend.position = "bottom")

  patchwork::wrap_plots(
    p_scores, p_pairs, ncol = 1, heights = c(1, 1.5)
  ) +
    patchwork::plot_annotation(
      title = "Pairwise scagnostic scores",
      subtitle = paste("Top", nrow(pairs), "pairs")
    )
}
