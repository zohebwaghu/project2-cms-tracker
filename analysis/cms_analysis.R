# cms_analysis.R
# CMS Public Data: Quantitative analysis of healthcare affordability trends
# Author: Zoheb Waghu | Jan 2024 – May 2024

library(data.table)
library(dplyr)
library(ggplot2)
library(tidyr)
library(stringr)
library(lubridate)
library(broom)

# ---------------------------------------------------------------------------
# Configuration
# ---------------------------------------------------------------------------

DATA_DIR    <- file.path("..", "data", "raw")
OUT_DIR     <- file.path("..", "data", "processed")
FIGURES_DIR <- file.path("..", "figures")
dir.create(OUT_DIR, showWarnings = FALSE, recursive = TRUE)
dir.create(FIGURES_DIR, showWarnings = FALSE, recursive = TRUE)

# Chunk size for large file reads (rows)
CHUNK_SIZE <- 1e6

# ---------------------------------------------------------------------------
# 1. Load Medicare Part D data in chunks
# ---------------------------------------------------------------------------

load_partd_chunked <- function(filepath, chunk_size = CHUNK_SIZE) {
  message("Reading: ", filepath)
  dt <- fread(filepath, nrows = chunk_size, na.strings = c("", "NA", "*"))

  # Standardize column names to snake_case
  setnames(dt, tolower(gsub("\\s+|/", "_", names(dt))))
  dt
}

# ---------------------------------------------------------------------------
# 2. Drug spending per beneficiary by state
# ---------------------------------------------------------------------------

compute_spending_per_beneficiary <- function(dt) {
  dt |>
    filter(!is.na(tot_drug_cst), !is.na(bene_cnt), bene_cnt > 10) |>
    group_by(nppes_provider_state, brnd_name) |>
    summarise(
      total_cost        = sum(tot_drug_cst, na.rm = TRUE),
      total_benes       = sum(bene_cnt,     na.rm = TRUE),
      cost_per_bene     = total_cost / total_benes,
      .groups = "drop"
    ) |>
    arrange(desc(cost_per_bene))
}

# ---------------------------------------------------------------------------
# 3. Brand vs. generic substitution rates
# ---------------------------------------------------------------------------

compute_substitution_rate <- function(dt) {
  dt |>
    filter(!is.na(gnrc_name), !is.na(brnd_name)) |>
    mutate(is_generic = str_detect(tolower(brnd_name), tolower(gnrc_name))) |>
    group_by(nppes_provider_state) |>
    summarise(
      total_claims   = sum(tot_clms,           na.rm = TRUE),
      generic_claims = sum(tot_clms * is_generic, na.rm = TRUE),
      generic_rate   = generic_claims / total_claims,
      .groups = "drop"
    )
}

# ---------------------------------------------------------------------------
# 4. Gini coefficient for drug spending inequality
# ---------------------------------------------------------------------------

gini <- function(x) {
  x <- sort(x[!is.na(x) & x >= 0])
  n <- length(x)
  if (n == 0) return(NA_real_)
  2 * sum(seq_len(n) * x) / (n * sum(x)) - (n + 1) / n
}

# ---------------------------------------------------------------------------
# 5. Time-series decomposition of spending trend
# ---------------------------------------------------------------------------

decompose_spending_trend <- function(dt_yearly) {
  ts_data <- ts(dt_yearly$cost_per_bene, start = min(dt_yearly$year), frequency = 1)
  decomposed <- decompose(ts_data, type = "additive")
  list(trend = decomposed$trend, seasonal = decomposed$seasonal)
}

# ---------------------------------------------------------------------------
# 6. Visualization helpers
# ---------------------------------------------------------------------------

plot_state_spending <- function(df_state) {
  top20 <- df_state |> group_by(nppes_provider_state) |>
    summarise(avg_cpp = mean(cost_per_bene), .groups = "drop") |>
    slice_max(avg_cpp, n = 20)

  p <- ggplot(top20, aes(x = reorder(nppes_provider_state, avg_cpp), y = avg_cpp)) +
    geom_col(fill = "#2166ac") +
    coord_flip() +
    scale_y_continuous(labels = scales::dollar_format()) +
    labs(
      title    = "Average Medicare Part D Cost Per Beneficiary by State (Top 20)",
      subtitle = "Source: CMS Medicare Part D Prescriber Public Use File",
      x        = NULL,
      y        = "Avg. Annual Cost per Beneficiary"
    ) +
    theme_minimal(base_size = 12)

  ggsave(file.path(FIGURES_DIR, "state_spending.png"), p, width = 10, height = 6, dpi = 150)
  message("Saved state_spending.png")
}

plot_generic_rates <- function(df_sub) {
  p <- ggplot(df_sub, aes(x = reorder(nppes_provider_state, generic_rate), y = generic_rate)) +
    geom_col(fill = "#4dac26") +
    coord_flip() +
    scale_y_continuous(labels = scales::percent_format()) +
    labs(
      title = "Generic Substitution Rate by State",
      x     = NULL,
      y     = "Generic Claim Rate"
    ) +
    theme_minimal(base_size = 12)

  ggsave(file.path(FIGURES_DIR, "generic_rates.png"), p, width = 10, height = 6, dpi = 150)
  message("Saved generic_rates.png")
}

# ---------------------------------------------------------------------------
# Main
# ---------------------------------------------------------------------------

main <- function() {
  # Replace with actual CMS Part D file path
  partd_file <- file.path(DATA_DIR, "Medicare_Part_D_Prescribers_by_Provider_and_Drug.csv")

  if (!file.exists(partd_file)) {
    message(
      "Data file not found: ", partd_file,
      "\nDownload from: https://data.cms.gov/provider-summary-by-type-of-service/medicare-part-d-prescribers"
    )
    return(invisible(NULL))
  }

  dt <- load_partd_chunked(partd_file)

  df_spending <- compute_spending_per_beneficiary(dt)
  fwrite(df_spending, file.path(OUT_DIR, "spending_per_bene_by_state.csv"))

  df_sub <- compute_substitution_rate(dt)
  fwrite(df_sub, file.path(OUT_DIR, "generic_substitution_rates.csv"))

  spending_gini <- gini(df_spending$total_cost)
  message("Drug Spending Gini Coefficient: ", round(spending_gini, 4))

  plot_state_spending(df_spending)
  plot_generic_rates(df_sub)
}

main()
