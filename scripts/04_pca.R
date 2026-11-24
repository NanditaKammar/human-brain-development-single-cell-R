# 04_pca.R  - Module 4 (part 2): PCA on 2,000 HVGs and a first look at what the PCs track
# Exploratory. Authors' labels/pseudotime are NOT used here.

suppressPackageStartupMessages({
  library(SingleCellExperiment)
  library(scater)
  library(ggplot2)
})
set.seed(1)

sce <- readRDS("data/processed/sce_normalised.rds")
hvg <- readLines("data/metadata/hvg_2000.txt")
stopifnot(length(hvg) == 2000, all(hvg %in% rownames(sce)))

# ---- sanity checks carried over from normalisation ----
cat("Dimensions:", dim(sce), "\n")
print(summary(sizeFactors(sce)))
cat("Cor(size factor, total UMI):", cor(sizeFactors(sce), colSums(counts(sce))), "\n")
cat("Sex genes in HVGs:", sum(hvg %in% c("XIST","RPS4Y1","DDX3Y","UTY","KDM5D")), "\n")

# ---- PCA on the HVGs only ----
sce <- runPCA(sce, ncomponents = 50, subset_row = hvg, exprs_values = "logcounts")
pcs <- reducedDim(sce, "PCA")
pct <- attr(pcs, "percentVar")
cat("% variance, PC1-10:\n"); print(round(pct[1:10], 2))

scree <- data.frame(PC = 1:30, pct = pct[1:30])
p_scree <- ggplot(scree, aes(PC, pct)) + geom_point() + geom_line() +
  labs(x = "Principal component", y = "% variance explained (HVG matrix)",
       title = "PCA scree plot") + theme_bw()
ggsave("figures/pca_scree.png", p_scree, width = 6, height = 4, dpi = 300)

# ---- what do PCs 1-10 track? ----
cd <- as.data.frame(colData(sce))
week_num <- as.numeric(gsub("\\D", "", as.character(cd$week)))
specimen <- factor(cd$specimen)
r2 <- function(y, f) summary(lm(y ~ f))$r.squared

assoc <- data.frame(
  PC        = paste0("PC", 1:10),
  specimen  = sapply(1:10, function(i) r2(pcs[, i], specimen)),
  log_genes = sapply(1:10, function(i) r2(pcs[, i], log10(cd$n_genes))),
  log_umi   = sapply(1:10, function(i) r2(pcs[, i], log10(cd$n_umi))),
  week_rho  = sapply(1:10, function(i) cor(pcs[, i], week_num, method = "spearman"))
)
cat("\nAssociation of PCs with covariates (R-squared; week = Spearman rho):\n")
print(round(assoc[, -1], 2), row.names = FALSE)
write.csv(assoc, "results/pca_pc_associations.csv", row.names = FALSE)

# ---- PC1 vs PC2 plots ----
df <- data.frame(PC1 = pcs[, 1], PC2 = pcs[, 2], week = factor(week_num), specimen = specimen)
p_week <- ggplot(df, aes(PC1, PC2, colour = week)) + geom_point(size = 0.8, alpha = 0.7) +
  scale_colour_viridis_d() + theme_bw() + labs(title = "PCA by gestational week")
p_spec <- ggplot(df, aes(PC1, PC2, colour = specimen)) + geom_point(size = 0.8, alpha = 0.7) +
  theme_bw() + labs(title = "PCA by specimen")
ggsave("figures/pca_pc1_pc2_week.png", p_week, width = 6.5, height = 5, dpi = 300)
ggsave("figures/pca_pc1_pc2_specimen.png", p_spec, width = 7, height = 5, dpi = 300)

# ---- first look at H1 markers (descriptive, not a test) ----
markers <- c("SOX2","PAX6","HES1","VIM","MKI67","STMN2","NEUROD2","NEUROD6","SATB2","TBR1")
present <- intersect(markers, rownames(sce))
cat("\nMarkers missing from matrix:", setdiff(markers, rownames(sce)), "\n")
lc <- as.matrix(logcounts(sce)[present, , drop = FALSE])
mc <- cor(t(lc), pcs[, 1:5], method = "spearman")
cat("Spearman correlation of marker expression with PC1-5:\n"); print(round(mc, 2))

saveRDS(sce, "data/processed/sce_pca.rds")
writeLines(capture.output(sessionInfo()), "results/sessionInfo_04.txt")
