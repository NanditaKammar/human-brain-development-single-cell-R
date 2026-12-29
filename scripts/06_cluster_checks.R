# 06_cluster_checks.R - Module 5 (part 2): checks A-D, as logged 2026-12-29
# Exploratory. No cluster-vs-cluster marker tests are run here except check A.

suppressPackageStartupMessages({
  library(SingleCellExperiment); library(scater); library(scran)
  library(bluster); library(ggplot2)
})
sce <- readRDS("data/processed/sce_clustered.rds")
hb_genes  <- intersect(c("HBA1","HBA2","HBB","HBD","HBE1","HBG1","HBG2","HBM","HBQ1","HBZ"), rownames(sce))
sex_genes <- c("XIST","RPS4Y1","DDX3Y","UTY","KDM5D")

# ---- A. cluster 1 versus the rest, within GW16_PFC1 only ----
sub <- sce[, sce$specimen == "GW16_PFC1"]
sub$is_c1 <- factor(ifelse(sub$cluster == "1", "c1", "rest"), levels = c("c1", "rest"))
cat("GW16_PFC1 cells: cluster 1 =", sum(sub$is_c1 == "c1"), "; rest =", sum(sub$is_c1 == "rest"), "\n")
cat("Median n_genes: cluster 1 =", median(sub$n_genes[sub$is_c1 == "c1"]),
    "; rest =", median(sub$n_genes[sub$is_c1 == "rest"]), "\n")
mk  <- findMarkers(sub, groups = sub$is_c1, test.type = "wilcox", direction = "up")
top <- as.data.frame(mk[["c1"]])
cat("\nTop 25 genes higher in cluster 1 (within GW16_PFC1):\n")
print(round(top[1:25, c("p.value", "FDR", "summary.AUC")], 4))
g50 <- rownames(top)[1:50]
cat("\nOf the top 50: haemoglobin =", sum(g50 %in% hb_genes),
    "; ribosomal =", sum(grepl("^RP[SL][0-9]", g50)),
    "; MT- =", sum(grepl("^MT-", g50)), "\n")
write.csv(top[1:100, ], "results/cluster1_within_GW16_top100.csv")

# ---- B. haemoglobin-excluded HVGs and reclustering ----
dec      <- modelGeneVar(sce)
hvg_main <- readLines("data/metadata/hvg_2000.txt")
hvg_nohb <- getTopHVGs(dec[!rownames(dec) %in% c(sex_genes, hb_genes), ], n = 2000)
cat("\nHaemoglobin genes in the original HVGs:", intersect(hb_genes, hvg_main), "\n")
cat("HVG overlap (original vs haemoglobin-excluded):", length(intersect(hvg_main, hvg_nohb)), "of 2000\n")
set.seed(1)
sce <- runPCA(sce, ncomponents = 50, subset_row = hvg_nohb, name = "PCA_nohb")
set.seed(1)
cl_nohb <- as.integer(clusterRows(reducedDim(sce, "PCA_nohb")[, 1:20],
                                  NNGraphParam(k = 15, cluster.fun = "louvain")))
ari <- pairwiseRand(as.integer(sce$cluster), cl_nohb, mode = "index", adjusted = TRUE)
cat("Haemoglobin-excluded clustering: clusters =", length(unique(cl_nohb)),
    "; ARI vs main =", round(ari, 3), "\n")
print(table(main = sce$cluster, nohb = cl_nohb))
sce$cluster_nohb <- factor(cl_nohb)

# ---- C. specimen-restricted rule ----
wk_num    <- as.numeric(gsub("\\D", "", as.character(sce$week)))
spec_week <- tapply(wk_num, sce$specimen, function(x) x[1])
spec_week <- setNames(as.vector(spec_week), names(spec_week))
weeks     <- sort(unique(spec_week))
tab       <- table(sce$specimen, sce$cluster)
row_prop  <- prop.table(tab, 1)
flags <- do.call(rbind, lapply(colnames(tab), function(cl) {
  top_sp  <- names(which.max(tab[, cl]))
  top_pct <- 100 * max(tab[, cl]) / sum(tab[, cl])
  i       <- match(spec_week[[top_sp]], weeks)
  adj_w   <- weeks[c(i - 1, i + 1)]
  adj_w   <- adj_w[!is.na(adj_w)]
  adj_sp  <- names(spec_week)[spec_week %in% adj_w]
  adj_max <- if (length(adj_sp)) max(row_prop[adj_sp, cl]) else NA
  data.frame(cluster = cl, n_cells = sum(tab[, cl]), top_specimen = top_sp,
             top_pct = round(top_pct, 1), adjacent_max_row_prop = round(adj_max, 3),
             specimen_restricted = !is.na(adj_max) && top_pct > 90 && adj_max < 0.02)
}))
cat("\nSpecimen-restricted rule:\n"); print(flags, row.names = FALSE)
write.csv(flags, "results/cluster_flags.csv", row.names = FALSE)
sce$specimen_restricted <- sce$cluster %in% flags$cluster[flags$specimen_restricted]

# ---- D. annotation marker sets (descriptive) ----
marker_sets <- list(
  radial_glia = c("SOX2","PAX6","HES1","VIM","HOPX","PTPRZ1","FABP7"),
  cycling = c("MKI67","TOP2A"),
  intermediate_progenitor = c("EOMES","NEUROG2","PPP1R17"),
  excitatory_neuron = c("NEUROD2","NEUROD6","STMN2","SLC17A7","SATB2","TBR1","BCL11B"),
  inhibitory = c("GAD1","GAD2","DLX1","DLX2","DLX5"),
  astrocyte = c("AQP4","GFAP","S100B"),
  oligodendrocyte_lineage = c("OLIG1","OLIG2","PDGFRA","SOX10"),
  microglia = c("AIF1","C1QA","TYROBP","CX3CR1"),
  endothelial_pericyte = c("CLDN5","PECAM1","PDGFRB"),
  blood = c("HBA1","HBA2","HBB")
)
feat <- unique(unlist(marker_sets))
cat("\nMarkers missing from the matrix:", setdiff(feat, rownames(sce)), "\n")
feat <- intersect(feat, rownames(sce))
m <- as.matrix(logcounts(sce)[feat, ])
mean_tab <- sapply(levels(sce$cluster), function(cl) rowMeans(m[, sce$cluster == cl, drop = FALSE]))
cat("\nMean logcounts by cluster:\n"); print(round(mean_tab, 1))
write.csv(round(mean_tab, 2), "results/marker_means_by_cluster.csv")
p <- plotDots(sce, features = feat, group = "cluster") +
  theme(axis.text.x = element_text(angle = 90, hjust = 1))
ggsave("figures/marker_dotplot.png", p, width = 7, height = 8, dpi = 300)

saveRDS(sce, "data/processed/sce_checks.rds")
writeLines(capture.output(sessionInfo()), "results/sessionInfo_06.txt")
