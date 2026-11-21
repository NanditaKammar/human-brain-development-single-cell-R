# 01c_cell_metadata.R
# Purpose: derive week and specimen labels from cell names and summarise them.

stopifnot(file.exists("data/processed/counts_raw_sparse.rds"))
counts <- readRDS("data/processed/counts_raw_sparse.rds")

cell_ids <- colnames(counts)
stopifnot(all(grepl("^GW[0-9]+_PFC[0-9]+", cell_ids)))   # every name follows the pattern

meta <- data.frame(
  cell       = cell_ids,
  week       = as.integer(sub("^GW([0-9]+)_.*", "\\1", cell_ids)),
  specimen   = sub("^(GW[0-9]+_PFC[0-9]+).*", "\\1", cell_ids),
  zero_counts = Matrix::colSums(counts) == 0,
  stringsAsFactors = FALSE
)

specimens <- aggregate(cell ~ week + specimen, data = meta, FUN = length)
names(specimens)[3] <- "n_cells"
print(specimens)

cat("\nNumber of specimen labels:", nrow(specimens), "\n")
cat("Specimens per week:\n")
print(table(specimens$week))
cat("Share of cells from the two largest specimens:",
    round(sum(sort(specimens$n_cells, decreasing = TRUE)[1:2]) / nrow(meta), 3), "\n")

write.csv(meta, "data/metadata/cell_metadata_from_names.csv", row.names = FALSE)