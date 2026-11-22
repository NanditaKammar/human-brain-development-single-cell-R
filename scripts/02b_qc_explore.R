# 02b_qc_explore.R
# Purpose: look at the lower tails of the QC metrics to inform thresholds.
# Nothing is removed here.

library(ggplot2)

qc <- read.csv("data/metadata/qc_metrics.csv", stringsAsFactors = FALSE)
qc$specimen <- factor(qc$specimen,
                      levels = unique(qc$specimen[order(qc$week, qc$specimen)]))

q <- c(0, .01, .05, .25, .5, .75, .95, 1)
cat("Genes detected, all cells:\n");  print(quantile(qc$n_genes, q))
cat("\nTotal UMIs, all cells:\n");    print(quantile(qc$n_umi, q))

cat("\nBy specimen:\n")
by_spec <- do.call(rbind, lapply(split(qc, qc$specimen), function(d) data.frame(
  specimen  = as.character(d$specimen[1]), n = nrow(d),
  med_genes = median(d$n_genes), p05_genes = unname(quantile(d$n_genes, .05)),
  min_genes = min(d$n_genes),
  med_umi   = median(d$n_umi),   p05_umi   = unname(quantile(d$n_umi, .05)),
  min_umi   = min(d$n_umi))))
print(by_spec, row.names = FALSE)

cat("\nCells below candidate gene-count floors:\n")
for (f in c(200, 500, 1000, 1500)) {
  cat("  <", f, ":", sum(qc$n_genes < f),
      " (outside authors' set:", sum(qc$n_genes < f & !qc$in_authors_set), ")\n")
}

p4 <- ggplot(qc[qc$n_umi > 0, ], aes(n_umi, n_genes, colour = in_authors_set)) +
  geom_point(size = 0.6, alpha = 0.6) + scale_x_log10() + theme_bw() +
  labs(x = "Total UMI counts (log10)", y = "Genes detected",
       colour = "In authors' set", title = "Genes detected vs total UMIs")
ggsave("figures/qc_umi_vs_genes.png", p4, width = 7, height = 5, dpi = 150)
print(p4)