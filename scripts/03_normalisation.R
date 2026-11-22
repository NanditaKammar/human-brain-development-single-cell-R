# 03_normalisation.R
# Purpose: normalise counts for the cells passing QC and pick highly variable genes.

library(Matrix)
library(SingleCellExperiment)
library(scuttle)
library(scran)
library(ggplot2)

counts <- readRDS("data/processed/counts_raw_sparse.rds")
flags  <- read.csv("data/metadata/qc_flags.csv", stringsAsFactors = FALSE)

# qc_flags.csv is NOT in matrix order, so match by cell name
flags <- flags[match(colnames(counts), flags$cell), ]
stopifnot(!anyNA(flags$cell), identical(flags$cell, colnames(counts)))

keep <- flags$pass_qc
sce <- SingleCellExperiment(
  assays  = list(counts = counts[, keep]),
  colData = DataFrame(flags[keep, c("specimen", "week", "n_umi", "n_genes",
                                    "in_authors_set")],
                      row.names = flags$cell[keep])
)
cat("Cells kept:", ncol(sce), " Genes:", nrow(sce), "\n")
cat("Genes with no counts in any kept cell:",
    sum(Matrix::rowSums(counts(sce)) == 0), "\n")

# 1. Normalisation
set.seed(1)
clusters <- quickCluster(sce)
cat("Rough clusters used for pooling:", length(unique(clusters)), "\n")
sce <- computeSumFactors(sce, clusters = clusters)
cat("\nPooled size factors:\n"); print(summary(sizeFactors(sce)))
cat("Correlation with library-size factors:",
    round(cor(sizeFactors(sce), librarySizeFactors(sce)), 3), "\n")
stopifnot(all(sizeFactors(sce) > 0))
sce <- logNormCounts(sce)

# 2. Highly variable genes (sex genes excluded, as logged)
sex_genes <- c("XIST", "RPS4Y1", "DDX3Y", "UTY", "KDM5D")
dec <- modelGeneVar(sce)
hvg <- getTopHVGs(dec[!rownames(dec) %in% sex_genes, ], n = 2000)
cat("\nHVGs selected:", length(hvg), "\n")
cat("Sex genes among them:", sum(hvg %in% sex_genes), "\n")

# 3. Report (not select on) the H1 marker genes
markers <- c("SOX2", "PAX6", "HES1", "VIM", "MKI67",
             "STMN2", "NEUROD2", "NEUROD6", "SATB2", "TBR1")
cat("H1 markers present in matrix:", intersect(markers, rownames(sce)), "\n")
cat("H1 markers missing:", setdiff(markers, rownames(sce)), "\n")
cat("H1 markers in the HVG set:", intersect(markers, hvg), "\n")

# 4. Mean-variance plot
df <- data.frame(mean = dec$mean, variance = dec$total, hvg = rownames(dec) %in% hvg)
p <- ggplot(df, aes(mean, variance, colour = hvg)) +
  geom_point(size = 0.5, alpha = 0.5) + theme_bw() +
  labs(x = "Mean log-normalised expression", y = "Variance",
       colour = "Selected HVG", title = "Gene mean vs variance")
ggsave("figures/hvg_mean_variance.png", p, width = 7, height = 5, dpi = 150)
print(p)

# 5. Save
dir.create("data/processed", showWarnings = FALSE)
saveRDS(sce, "data/processed/sce_normalised.rds")
writeLines(hvg, "data/metadata/hvg_2000.txt")
writeLines(capture.output(sessionInfo()), "results/sessionInfo_03.txt")
