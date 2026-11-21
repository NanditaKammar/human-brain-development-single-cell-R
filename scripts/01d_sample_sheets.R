# 01d_sample_sheet.R
# Purpose: see what the authors' sample sheet contains. No assumptions yet.

library(readxl)

xlsx <- "data/raw/GSE104276_readme_sample_barcode.xlsx"
sheets <- excel_sheets(xlsx)
cat("Sheets:", sheets, "\n")

for (s in sheets) {
  d <- read_excel(xlsx, sheet = s)
  cat("\n== Sheet:", s, "==\n")
  cat("Rows:", nrow(d), " Columns:", ncol(d), "\n")
  cat("Column names:", names(d), "\n")
  print(head(as.data.frame(d), 5))
}