# 01b_inspect_raw_data.R
# Purpose: read the GSE104276 count matrix and check its structure.

library(scuttle)

gz <- "data/raw/GSE104276_all_pfc_2394_UMI_count_NOERCC.xls.gz"

# 1. Peek at the first two lines without loading everything
con <- gzfile(gz, "r")
first_lines <- readLines(con, n = 2)
close(con)
header_fields <- strsplit(first_lines[1], "\t")[[1]]
row_fields    <- strsplit(first_lines[2], "\t")[[1]]
cat("Fields in header line:", length(header_fields), "\n")
cat("Fields in first data row:", length(row_fields), "\n")
cat("First header entries:", head(header_fields, 3), "\n")
cat("First data row entries:", head(row_fields, 3), "\n")

# The header should hold cell names only, one field fewer than a data row
# (which starts with the gene name).
stopifnot(length(header_fields) == length(row_fields) - 1)

# 2. Decompress to a temporary file, then read as a sparse matrix
tmp <- tempfile(fileext = ".txt")
system2("gunzip", args = c("-c", shQuote(gz)), stdout = tmp)
counts <- readSparseCounts(tmp, skip.row = 1, col.names = FALSE)
colnames(counts) <- header_fields
unlink(tmp)

# 3. Basic checks
cat("\nDimensions (genes x cells):", dim(counts), "\n")
cat("Class:", class(counts), "\n")
cat("Fraction of zero entries:",
    round(1 - Matrix::nnzero(counts) / prod(dim(counts)), 3), "\n")
cat("All values whole numbers:", all(counts@x == round(counts@x)), "\n")
cat("Duplicate gene names:", anyDuplicated(rownames(counts)) > 0, "\n")
cat("Duplicate cell names:", anyDuplicated(colnames(counts)) > 0, "\n")
cat("First 5 genes:", head(rownames(counts), 5), "\n")
cat("First 5 cells:", head(colnames(counts), 5), "\n")
cat("Total counts per cell:\n")
print(summary(Matrix::colSums(counts)))

# 4. Cells with no counts at all
zero_cells <- colnames(counts)[Matrix::colSums(counts) == 0]
cat("\nCells with zero total counts:", length(zero_cells), "\n")
print(zero_cells)

# 5. What do the cell names encode? (e.g. GW08_PFC1_sc1)
cell_ids <- colnames(counts)
cat("\nCells per gestational-week label:\n")
print(table(sub("_.*", "", cell_ids)))
cat("\nCells per sample label:\n")
print(table(sub("_sc[0-9]+$", "", cell_ids)))

# 6. Save the parsed matrix so later scripts need not re-read the text file
dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
saveRDS(counts, "data/processed/counts_raw_sparse.rds")

