# 01_data_acquisition.R
# Purpose: download the expression matrix and sample sheet for GSE104276
# (Zhong et al. 2018, Nature 555:524-528) and record their provenance.

raw_dir <- "data/raw"
dir.create(raw_dir, showWarnings = FALSE, recursive = TRUE)
options(timeout = 600)   # allow up to 10 minutes per download (default is 60 s)

base <- "https://www.ncbi.nlm.nih.gov/geo/download/?acc=GSE104276&format=file&file="

downloads <- c(
  "GSE104276_all_pfc_2394_UMI_count_NOERCC.xls.gz" =
    paste0(base, "GSE104276%5Fall%5Fpfc%5F2394%5FUMI%5Fcount%5FNOERCC%2Exls%2Egz"),
  "GSE104276_readme_sample_barcode.xlsx" =
    paste0(base, "GSE104276%5Freadme%5Fsample%5Fbarcode%2Exlsx")
)

for (fname in names(downloads)) {
  dest <- file.path(raw_dir, fname)
  if (!file.exists(dest)) {
    download.file(downloads[[fname]], dest, mode = "wb")
  }
}

# Record what we downloaded, so the data are traceable
paths <- file.path(raw_dir, names(downloads))
prov <- data.frame(
  file       = names(downloads),
  url        = unname(downloads),
  bytes      = file.size(paths),
  md5        = unname(tools::md5sum(paths)),
  downloaded = as.character(Sys.Date())
)
write.csv(prov, "data/metadata/download_provenance.csv", row.names = FALSE)
print(prov[, c("file", "bytes", "downloaded")])