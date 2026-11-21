# 01e_match_sample_sheet.R
# Purpose: match the authors' SampleInfo sheet to the count-matrix cells and
# check that the two sources agree. Exact name matching only; nothing is "fixed".

library(readxl)

xlsx <- "data/raw/GSE104276_readme_sample_barcode.xlsx"
meta_names <- read.csv("data/metadata/cell_metadata_from_names.csv",
                       stringsAsFactors = FALSE)

si <- as.data.frame(suppressMessages(read_excel(xlsx, sheet = "SampleInfo")))
names(si)[1] <- "cell"
names(si)[names(si) == "week"] <- "week_sheet"
cat("SampleInfo rows:", nrow(si), "\n")
cat("Duplicate cell names in SampleInfo:", anyDuplicated(si$cell) > 0, "\n")

# 1. Overlap between the matrix and SampleInfo (exact names)
only_matrix <- setdiff(meta_names$cell, si$cell)
only_sheet  <- setdiff(si$cell, meta_names$cell)
cat("\nMatrix cells:", nrow(meta_names), "\n")
cat("In both:", length(intersect(meta_names$cell, si$cell)), "\n")
cat("Only in matrix (no SampleInfo row):", length(only_matrix), "\n")
cat("Only in SampleInfo (not in matrix):", length(only_sheet), "\n")
cat("Examples only in matrix:", head(only_matrix, 5), "\n")
cat("Examples only in SampleInfo:", head(only_sheet, 5), "\n")

# 2. Do week and specimen agree between the names and the sheet?
m <- merge(meta_names, si, by = "cell")
cat("\nWeek agrees:",
    sum(m$week == as.integer(sub("GW", "", m$week_sheet)), na.rm = TRUE),
    "of", nrow(m), "\n")
m$pfc_from_name <- sub("^GW[0-9]+_(PFC[0-9]+).*", "\\1", m$cell)
cat("PFC label agrees:", sum(m$pfc_from_name == m$pfc, na.rm = TRUE),
    "of", nrow(m), "\n")

# 3. Which matrix cells lack a SampleInfo row, and are they the zero-count cells?
meta_names$in_sampleinfo <- meta_names$cell %in% si$cell
cat("\nMatrix cells without a SampleInfo row, by specimen:\n")
print(table(meta_names$specimen[!meta_names$in_sampleinfo]))
cat("Zero-count cells lacking a SampleInfo row:",
    sum(meta_names$zero_counts & !meta_names$in_sampleinfo),
    "of", sum(meta_names$zero_counts), "\n")

# 4. The authors' coarse cell types
cat("\nAuthors' cell_types:\n")
print(table(si$cell_types, useNA = "ifany"))
cat("\nCell types by week:\n")
print(table(si$cell_types, si$week_sheet))

# 5. The authors' Monocle pseudotime sheet (benchmark only)
pt <- as.data.frame(suppressMessages(
  read_excel(xlsx, sheet = "PFC_NPCneuglia_monocle_ident")))
names(pt)[1] <- "cell"
cat("\nPseudotime sheet rows:", nrow(pt),
    " found in matrix:", sum(pt$cell %in% meta_names$cell), "\n")
print(table(pt$cell_type, useNA = "ifany"))
print(summary(pt$Pseudotime))