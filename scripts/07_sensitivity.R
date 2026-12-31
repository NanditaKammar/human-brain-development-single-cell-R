# 07_sensitivity.R - Module 5c: S2 (HVG number) and S3 (leave-one-specimen-out)
# Plan logged 2026-12-31 before running. S1 (QC floor) follows in 07b.
# Also runs a CONTROL (S0: all cells, 2,000 HVGs) - an addition to the logged plan,
# to check this function reproduces the main clustering. Result is logged either way.

suppressPackageStartupMessages({
  library(SingleCellExperiment); library(scran); library(scater); library(bluster)
})
sce <- readRDS("data/processed/sce_checks.rds")
sex_genes <- c("XIST","RPS4Y1","DDX3Y","UTY","KDM5D")
main <- sce$cluster
base <- SingleCellExperiment(list(counts = counts(sce)),
                             colData = DataFrame(specimen = sce$specimen))

run_pipeline <- function(x, n_hvg = 2000, npc = 20, k = 15) {
  set.seed(1)
  x <- suppressWarnings(computeSumFactors(x, clusters = quickCluster(x)))
  x <- suppressWarnings(logNormCounts(x))
  dec <- suppressWarnings(modelGeneVar(x))
  hv  <- suppressWarnings(getTopHVGs(dec[!rownames(dec) %in% sex_genes, ], n = n_hvg))
  set.seed(1)
  x <- runPCA(x, ncomponents = 50, subset_row = hv)
  set.seed(1)
  as.integer(clusterRows(reducedDim(x, "PCA")[, 1:npc],
                         NNGraphParam(k = k, cluster.fun = "louvain")))
}

compare_runs <- function(new, idx, label, n_cells) {
  main_sub <- droplevels(main[idx])
  tab <- table(main_sub, new)
  rs <- rowSums(tab); cs <- colSums(tab)
  jac <- sapply(seq_len(nrow(tab)), function(i) max(tab[i, ] / (rs[i] + cs - tab[i, ])))
  full <- setNames(rep(NA_real_, nlevels(main)), levels(main))
  full[rownames(tab)] <- jac
  ari <- pairwiseRand(as.integer(main_sub), new, mode = "index", adjusted = TRUE)
  data.frame(run = label, n_cells = n_cells, n_clusters = length(unique(new)),
             ari_vs_main = round(ari, 3),
             clusters_reproduced = sum(full >= 0.5, na.rm = TRUE),
             clusters_present = sum(!is.na(full)),
             t(round(setNames(full, paste0("jac_c", names(full))), 2)),
             row.names = NULL)
}

all_idx <- rep(TRUE, ncol(base))
out <- list()

cat("S0 control: all cells, 2000 HVGs\n")
out[[1]] <- compare_runs(run_pipeline(base, 2000), all_idx, "S0_control_2000hvg", ncol(base))

for (n in c(1000, 3000)) {
  cat("S2: HVGs =", n, "\n")
  out[[length(out) + 1]] <- compare_runs(run_pipeline(base, n), all_idx,
                                         paste0("S2_hvg", n), ncol(base))
}

for (s in sort(unique(as.character(sce$specimen)))) {
  cat("S3: leaving out", s, "\n")
  idx <- as.character(sce$specimen) != s
  out[[length(out) + 1]] <- compare_runs(run_pipeline(base[, idx], 2000), idx,
                                         paste0("S3_drop_", s), sum(idx))
}

res <- do.call(rbind, out)
write.csv(res, "results/sensitivity_runs.csv", row.names = FALSE)
print(res[, 1:6], row.names = FALSE)
cat("\nBest Jaccard per main cluster (NA = cluster absent from that run):\n")
print(res[, c("run", grep("^jac_c", names(res), value = TRUE))], row.names = FALSE)
writeLines(capture.output(sessionInfo()), "results/sessionInfo_07.txt")