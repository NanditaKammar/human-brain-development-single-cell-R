# 01f_geo_metadata.R
# Purpose: read the GEO sample-level metadata for GSE104276 and save it.
# GEOquery's own download fails here, so we fetch the series-matrix file
# directly and let GEOquery parse it from disk.

library(GEOquery)
options(timeout = 600)

sm_url  <- "https://ftp.ncbi.nlm.nih.gov/geo/series/GSE104nnn/GSE104276/matrix/GSE104276_series_matrix.txt.gz"
sm_file <- "data/raw/GSE104276_series_matrix.txt.gz"

if (!file.exists(sm_file)) download.file(sm_url, sm_file, mode = "wb")
cat("Series matrix size (bytes):", file.size(sm_file), "\n")

# Record provenance for this file too
fn <- basename(sm_file)
prov <- read.csv("data/metadata/download_provenance.csv", stringsAsFactors = FALSE)
if (!fn %in% prov$file) {
  prov <- rbind(prov, data.frame(
    file = fn, url = sm_url, bytes = file.size(sm_file),
    md5 = unname(tools::md5sum(sm_file)),
    downloaded = as.character(Sys.Date())))
  write.csv(prov, "data/metadata/download_provenance.csv", row.names = FALSE)
}

# Parse from disk (no network needed)
gse <- getGEO(filename = sm_file, GSEMatrix = TRUE, getGPL = FALSE)
pd  <- as.data.frame(pData(phenoData(gse)))
cat("Samples:", nrow(pd), "\n")

ch1 <- grep(":ch1$", names(pd), value = TRUE)
cat("\nCharacteristic columns found:\n")
print(ch1)

cat("\nDistinct combinations of those columns:\n")
print(unique(pd[, ch1, drop = FALSE]), row.names = FALSE)

keep <- c("geo_accession", "title", ch1)
write.csv(pd[, keep], "data/metadata/geo_sample_metadata.csv", row.names = FALSE)
cat("\nFirst rows of the saved table:\n")
print(head(pd[, keep], 8), row.names = FALSE)