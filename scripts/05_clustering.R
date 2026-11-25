# 05_clustering.R - Module 5 (part 1): clustering, sensitivity, UMAP, diagnostics
# Exploratory. Parameters as pre-specified in decisions_log (2026-11-24, Module 5).
# Authors' labels are NOT used. Marker-based annotation is the next step.

suppressPackageStartupMessages({
  library(SingleCellExperiment); library(scater); library(bluster); library(ggplot2)
})

sce <- readRDS("data/processed/sce_pca.rds")
pcs <- reducedDim(sce, "PCA")

cluster_pcs <- function(pc_idx, k) {
  set.seed(1)
  as.integer(clusterRows(pcs[, pc_idx], NNGraphParam(k = k, cluster.fun = "louvain")))
}

# ---- main clustering: 20 PCs, k = 15 ----
main <- cluster_pcs(1:20, 15)
sce$cluster <- factor(main)
cat("Main clustering: number of clusters =", nlevels(sce$cluster), "\n")
print(table(sce$cluster))
cat("Clusters under 20 cells:", sum(table(sce$cluster) < 20), "\n")

# ---- sensitivity: agreement with main (adjusted Rand index) ----
configs <- list(
  k10    = list(pcs = 1:20, k = 10),
  k20    = list(pcs = 1:20, k = 20),
  pcs10  = list(pcs = 1:10, k = 15),
  pcs30  = list(pcs = 1:30, k = 15),
  pcs2_20 = list(pcs = 2:20, k = 15)
)
sens <- do.call(rbind, lapply(names(configs), function(n) {
  cl <- cluster_pcs(configs[[n]]$pcs, configs[[n]]$k)
  data.frame(setting = n, n_clusters = length(unique(cl)),
             ARI_vs_main = round(pairwiseRand(main, cl, mode = "index", adjusted = TRUE), 3))
}))
cat("\nSensitivity (ARI vs main; H3 threshold 0.7):\n"); print(sens, row.names = FALSE)
write.csv(sens, "results/clustering_sensitivity.csv", row.names = FALSE)

# ---- UMAP (display only) ----
set.seed(1)
sce <- runUMAP(sce, dimred = "PCA", n_dimred = 20, name = "UMAP")
um <- reducedDim(sce, "UMAP")
week_num <- as.numeric(gsub("\\D", "", as.character(sce$week)))
df <- data.frame(UMAP1 = um[, 1], UMAP2 = um[, 2], cluster = sce$cluster,
                 week = factor(week_num), specimen = factor(sce$specimen),
                 log_genes = log10(sce$n_genes))
mk <- function(col, title, extra = NULL) {
  ggplot(df, aes(UMAP1, UMAP2, colour = .data[[col]])) + geom_point(size = 0.7, alpha = 0.7) +
    theme_bw() + labs(title = title) + extra
}
ggsave("figures/umap_cluster.png",  mk("cluster", "UMAP by cluster"), width = 6.5, height = 5, dpi = 300)
ggsave("figures/umap_week.png",     mk("week", "UMAP by gestational week", scale_colour_viridis_d()), width = 6.5, height = 5, dpi = 300)
ggsave("figures/umap_specimen.png", mk("specimen", "UMAP by specimen"), width = 7, height = 5, dpi = 300)
ggsave("figures/umap_log_genes.png", mk("log_genes", "UMAP by log10 genes detected", scale_colour_viridis_c()), width = 6.5, height = 5, dpi = 300)

# ---- per-cluster diagnostics ----
cd <- as.data.frame(colData(sce))
cd$week_num <- week_num
diag <- do.call(rbind, lapply(levels(sce$cluster), function(cl) {
  d <- cd[cd$cluster == cl, ]
  tb <- sort(table(d$specimen), decreasing = TRUE)
  data.frame(cluster = cl, n_cells = nrow(d), median_n_genes = median(d$n_genes),
             median_week = median(d$week_num), top_specimen = names(tb)[1],
             top_specimen_pct = round(100 * tb[[1]] / nrow(d), 1))
}))
cat("\nPer-cluster diagnostics:\n"); print(diag, row.names = FALSE)
write.csv(diag, "results/cluster_diagnostics.csv", row.names = FALSE)

# ---- blood genes and H1 markers by cluster (descriptive) ----
show_means <- function(genes, label) {
  g <- intersect(genes, rownames(sce))
  m <- as.matrix(logcounts(sce)[g, , drop = FALSE])
  res <- sapply(levels(sce$cluster), function(cl) rowMeans(m[, sce$cluster == cl, drop = FALSE]))
  cat("\n", label, " (mean logcounts by cluster):\n", sep = ""); print(round(res, 2))
}
show_means(c("HBA1", "HBA2", "HBB"), "Blood genes")
show_means(c("SOX2","PAX6","HES1","VIM","MKI67","STMN2","NEUROD2","NEUROD6","SATB2","TBR1"), "H1 markers")

saveRDS(sce, "data/processed/sce_clustered.rds")
writeLines(capture.output(sessionInfo()), "results/sessionInfo_05.txt")