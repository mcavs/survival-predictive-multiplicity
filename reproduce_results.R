# Reproducible Results Script for:
# "Predictive Multiplicity in Survival Models: A Method for Quantifying Model Uncertainty in Predictive Maintenance Applications"

suppressPackageStartupMessages({
  library(ggplot2)
  library(dplyr)
  library(tidyr)
  library(grid)
})

source("R/pms_on_crank.R")

datasets <- c("FD001", "FD002", "FD003", "FD004", "scania", "bearing")
labels   <- c("FD001", "FD002", "FD003", "FD004", "SCANIA", "NASA")

# 1. Reproduce Table 3: Rashomon Set Size and C-index Range
cat("=== Table 3: Rashomon Set Size and C-index Range ===\n")
eps_vals <- c(0.01, 0.05, 0.10)
for (idx in seq_along(datasets)) {
  d <- datasets[idx]
  perf <- readRDS(sprintf("results/perf_%s_rfsrc.rds", d))
  best_c <- max(perf$cindex, na.rm = TRUE)
  for (eps in eps_vals) {
    rash_ids <- which(perf$cindex > (best_c - eps))
    c_range <- range(perf$cindex[rash_ids], na.rm = TRUE)
    cat(sprintf("%-7s | eps=%.2f | |H|= %5d | C-index=[%.2f, %.2f]\n",
                labels[idx], eps, length(rash_ids), c_range[1], c_range[2]))
  }
}

# 2. Reproduce Table 4: Multiplicity Metrics (A, D, O)
cat("\n=== Table 4: Predictive Multiplicity Metrics ===\n")
delta_vals <- c(0.01, 0.05, 0.10)
for (idx in seq_along(datasets)) {
  d <- datasets[idx]
  perf <- readRDS(sprintf("results/perf_%s_rfsrc.rds", d))
  crank <- readRDS(sprintf("results/crank_%s_rfsrc.rds", d))
  for (eps in eps_vals) {
    for (del in delta_vals) {
      res <- calculate_pms_on_crank(crank, perf, eps, del)
      cat(sprintf("%-7s | eps=%.2f | delta=%.2f | A=%.3f | D=%.3f | O=%.3f\n",
                  labels[idx], eps, del, res$ambiguity, res$discrepancy, res$obscurity))
    }
  }
}

# 3. Reproduce Figure 1: 3x6 Multiplicity Heatmap
rash_par_values <- seq(0.01, 0.50, length.out = 21)
thres_values    <- seq(0.00, 0.50, length.out = 21)

all_rows <- list()
for (idx in seq_along(datasets)) {
  d <- datasets[idx]
  lbl <- labels[idx]
  perf <- readRDS(sprintf("results/perf_%s_rfsrc.rds", d))
  crank <- readRDS(sprintf("results/crank_%s_rfsrc.rds", d))
  for (rp in rash_par_values) {
    for (th in thres_values) {
      res <- calculate_pms_on_crank(crank, perf, rp, th)
      all_rows[[length(all_rows) + 1]] <- data.frame(
        data = lbl,
        rash_par = rp,
        thres = th,
        ambiguity = res$ambiguity,
        discrepancy = res$discrepancy,
        obscurity = res$obscurity
      )
    }
  }
}

df_long <- bind_rows(all_rows) |>
  pivot_longer(cols = c("ambiguity", "discrepancy", "obscurity"),
               names_to = "metric", values_to = "pm_values")

df_long$data <- factor(df_long$data, levels = labels)
df_long$metric <- factor(df_long$metric, levels = c("ambiguity", "discrepancy", "obscurity"))

p <- ggplot(df_long, aes(x = rash_par, y = thres, fill = pm_values)) +
  geom_tile() +
  facet_grid(metric ~ data) +
  scale_fill_distiller(palette = "YlGnBu", direction = 1, limits = c(0, 1),
                       breaks = c(0, 0.2, 0.4, 0.6, 0.8, 1.0)) +
  guides(fill = guide_colorbar(barwidth = unit(18, "cm"), barheight = unit(0.6, "cm"))) +
  labs(x = expression(epsilon), y = expression(delta)) +
  theme_bw(base_size = 20) +
  theme(
    strip.text = element_text(face = "plain"),
    strip.background = element_rect(fill = "grey95", color = "grey70"),
    axis.text = element_text(face = "plain"),
    axis.title = element_text(face = "plain"),
    legend.position = "bottom",
    legend.title = element_blank(),
    legend.text = element_text(face = "plain"),
    panel.grid = element_blank()
  ) +
  scale_x_continuous(breaks = c(0.1, 0.3, 0.5)) +
  scale_y_continuous(breaks = c(0, 0.25, 0.5))

ggsave("figures/heatmap.png", plot = p, width = 14, height = 7.5, dpi = 300, bg = "white")
cat("\nSaved figures/heatmap.png successfully!\n")
