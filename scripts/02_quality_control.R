# 02_quality_control.R
# Purpose: compute per-cell QC metrics and plot them. No cells are removed here.

library(Matrix)
library(ggplot2)
library(readxl)

counts <- readRDS("data/processed/counts_raw_sparse.rds")
meta   <- read.csv("data/metadata/cell_metadata_from_names.csv", stringsAsFactors = FALSE)

# Integrity checks (halt the script if any fails)
stopifnot(
  identical(meta$cell, colnames(counts)),
  all(counts@x == round(counts@x)),
  !anyDuplicated(rownames(counts)),
  !anyDuplicated(colnames(counts))
)

# Authors' sheet: used only as a flag and a cross-check, never to filter
si <- as.data.frame(suppressMessages(read_excel(
  "data/raw/GSE104276_readme_sample_barcode.xlsx", sheet = "SampleInfo")))
names(si)[1] <- "cell"
meta$in_authors_set <- meta$cell %in% si$cell

# Mitochondrial genes. Change mito_pattern if Step 1 showed a different naming.
mito_pattern <- "^MT-"
mito     <- grep(mito_pattern, rownames(counts), value = TRUE)
has_mito <- length(mito) > 0
cat("Mitochondrial genes found:", length(mito), "\n")
print(mito)
if (!has_mito) cat("None found: pct_mito will be NA and its plot skipped.\n")

# Per-cell metrics
qc <- data.frame(
  cell    = colnames(counts),
  n_umi   = colSums(counts),
  n_genes = colSums(counts > 0),
  stringsAsFactors = FALSE
)
qc$mito_umi <- if (has_mito) colSums(counts[mito, , drop = FALSE]) else NA_real_
qc$pct_mito <- ifelse(qc$n_umi == 0, NA, 100 * qc$mito_umi / qc$n_umi)
qc <- cbind(qc, meta[, c("week", "specimen", "in_authors_set")])
qc$specimen <- factor(qc$specimen,
                      levels = unique(qc$specimen[order(qc$week, qc$specimen)]))
qc <- merge(qc, si[, c("cell", "Gene_num", "MappingRate")],
            by = "cell", all.x = TRUE)

metrics <- c("n_umi", "n_genes", if (has_mito) "pct_mito")
med <- function(v) median(v, na.rm = TRUE)

cat("\nOverall summary:\n")
print(summary(qc[metrics]))

cat("\nMedians by specimen:\n")
print(aggregate(qc[metrics], by = list(week = qc$week, specimen = qc$specimen),
                FUN = med), row.names = FALSE)

cat("\nMedians: in vs not in the authors' set:\n")
print(aggregate(qc[metrics], by = list(in_authors_set = qc$in_authors_set), FUN = med))

# Cross-check against the authors' own columns (authors' set only)
cat("\nCorrelation, our genes detected vs authors' Gene_num:",
    round(cor(qc$n_genes, qc$Gene_num, use = "complete.obs"), 3), "\n")
cat("Authors' MappingRate summary:\n")
print(summary(qc$MappingRate))

# Plots: one violin per specimen
violin <- function(y, ylab, log = FALSE) {
  p <- ggplot(qc, aes(x = specimen, y = .data[[y]])) +
    geom_violin(scale = "width", fill = "grey85") +
    geom_jitter(width = 0.15, size = 0.2, alpha = 0.3) +
    labs(x = "Specimen (gestational week_PFC)", y = ylab,
         title = paste(ylab, "by specimen")) +
    theme_bw() +
    theme(axis.text.x = element_text(angle = 60, hjust = 1))
  if (log) p <- p + scale_y_log10()
  p
}
p1 <- violin("n_umi",   "Total UMI counts per cell", log = TRUE)
p2 <- violin("n_genes", "Genes detected per cell")
dir.create("figures", showWarnings = FALSE)
ggsave("figures/qc_n_umi.png",   p1, width = 9, height = 4.5, dpi = 150)
ggsave("figures/qc_n_genes.png", p2, width = 9, height = 4.5, dpi = 150)
print(p1); print(p2)
if (has_mito) {
  p3 <- violin("pct_mito", "Mitochondrial UMIs (%)")
  ggsave("figures/qc_pct_mito.png", p3, width = 9, height = 4.5, dpi = 150)
  print(p3)
}

write.csv(qc, "data/metadata/qc_metrics.csv", row.names = FALSE)