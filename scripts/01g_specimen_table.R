# 01g_specimen_table.R
# Purpose: build one row per specimen (week, sex, cell count) and test the
# GEO sex labels against sex-linked gene expression in the matrix.

counts <- readRDS("data/processed/counts_raw_sparse.rds")
meta   <- read.csv("data/metadata/cell_metadata_from_names.csv", stringsAsFactors = FALSE)
geo    <- read.csv("data/metadata/geo_sample_metadata.csv",
                   check.names = FALSE, stringsAsFactors = FALSE)

# 1. One sex per specimen, from GEO
geo$specimen <- sub("^(GW[0-9]+_PFC[0-9]+).*", "\\1", geo$title)
spec_sex <- unique(geo[, c("specimen", "gender:ch1")])
names(spec_sex)[2] <- "sex"
stopifnot(!anyDuplicated(spec_sex$specimen))          # exactly one sex each
cat("GEO samples:", nrow(geo), " Specimens in GEO:", nrow(spec_sex), "\n")
cat("Specimens in matrix but not GEO:", setdiff(meta$specimen, spec_sex$specimen), "\n")
cat("Specimens in GEO but not matrix:", setdiff(spec_sex$specimen, meta$specimen), "\n")

# 2. Cells per specimen
cells <- aggregate(cell ~ week + specimen, data = meta, FUN = length)
names(cells)[3] <- "n_cells"
spec <- merge(cells, spec_sex, by = "specimen")

# 3. Sex-gene detection per specimen (cells with at least 1 UMI)
sex_genes <- c("XIST", "RPS4Y1", "DDX3Y", "UTY", "KDM5D")
present   <- intersect(sex_genes, rownames(counts))
cat("Sex genes found:", present, "\n")
cat("Not found:", setdiff(sex_genes, present), "\n")
stopifnot("XIST" %in% present, length(present) >= 2)

use <- Matrix::colSums(counts) > 0                    # drop the 2 empty cells
sx  <- counts[present, use, drop = FALSE]
mm  <- meta[match(colnames(sx), meta$cell), ]
y_genes <- setdiff(present, "XIST")

det <- data.frame(
  specimen = mm$specimen,
  xist  = as.numeric(sx["XIST", ] > 0),
  y_any = as.numeric(Matrix::colSums(sx[y_genes, , drop = FALSE] > 0) > 0)
)
res <- aggregate(cbind(xist, y_any) ~ specimen, data = det, FUN = mean)

spec <- merge(spec, res, by = "specimen")
spec$xist  <- round(spec$xist, 3)
spec$y_any <- round(spec$y_any, 3)

# 4. Apply the pre-specified rule
spec$consistent <- ifelse(spec$sex == "female", spec$xist > spec$y_any,
                          spec$y_any > spec$xist)
spec <- spec[order(spec$week, spec$specimen), ]
print(spec, row.names = FALSE)
cat("\nSpecimens passing the sex check:", sum(spec$consistent), "of", nrow(spec), "\n")

write.csv(spec, "data/metadata/specimen_table.csv", row.names = FALSE)