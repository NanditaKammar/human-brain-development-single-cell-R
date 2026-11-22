# 02c_qc_flags.R
# Purpose: apply the pre-specified genes-detected floor as a FLAG (nothing is
# deleted) and report its effect overall and per specimen.

qc <- read.csv("data/metadata/qc_metrics.csv", stringsAsFactors = FALSE)
floor_main <- 1000                       # pre-specified in decisions_log.md
floors     <- c(500, 1000, 1500)         # sensitivity values (reported only)

qc$pass_qc <- qc$n_genes >= floor_main
cat("Cells passing the floor of", floor_main, "genes:", sum(qc$pass_qc),
    "of", nrow(qc), "\n")
cat("Removed:", sum(!qc$pass_qc), "(", round(100 * mean(!qc$pass_qc), 1), "%)\n")

cat("\nAgreement with the authors' set (cross-check only):\n")
print(table(passes_our_floor = qc$pass_qc, in_authors_set = qc$in_authors_set))

cat("\nPer specimen:\n")
by <- do.call(rbind, lapply(split(qc, qc$specimen), function(d) data.frame(
  specimen = d$specimen[1], week = d$week[1], total = nrow(d),
  kept = sum(d$pass_qc), removed = sum(!d$pass_qc),
  pct_removed = round(100 * mean(!d$pass_qc), 1))))
print(by[order(by$week, by$specimen), ], row.names = FALSE)

cat("\nCells removed at the sensitivity floors:\n")
for (f in floors) cat("  floor", f, ":", sum(qc$n_genes < f), "removed\n")

odd <- qc[!qc$in_authors_set & qc$pass_qc, ]
cat("\nCells outside the authors' set that still pass our floor:", nrow(odd), "\n")
print(summary(odd[, c("n_umi", "n_genes")]))
cat("For comparison, cells in the authors' set:\n")
print(summary(qc[qc$in_authors_set, c("n_umi", "n_genes")]))

write.csv(qc[, c("cell", "specimen", "week", "n_umi", "n_genes",
                 "in_authors_set", "pass_qc")],
          "data/metadata/qc_flags.csv", row.names = FALSE)