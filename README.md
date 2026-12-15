# Decoding human brain development with single-cell transcriptomics (R)

An independent, reproducible re-analysis of single-cell RNA-seq from the developing human prefrontal cortex, asking how progenitor and neuronal populations change across gestation.

**Status:** exploratory and in progress. The pipeline runs from raw download to clustering; cell-type annotation, differential expression and trajectory analysis are next. Nothing here has been experimentally validated.

## Data

| | |
|---|---|
| Source | Zhong et al. 2018, *Nature* 555:524–528 ([PMID 29539641](https://pubmed.ncbi.nlm.nih.gov/29539641/)) |
| Accession | GEO [GSE104276](https://www.ncbi.nlm.nih.gov/geo/query/acc.cgi?acc=GSE104276) |
| Tissue | Human fetal prefrontal cortex, gestational weeks 8–26 |
| Matrix | 24,153 genes × 2,394 cells (`GSE104276_all_pfc_2394_UMI_count_NOERCC.xls.gz`) |
| Specimens | 12 (GW08, GW09, GW10 ×3, GW12, GW13, GW16, GW19, GW23 ×2, GW26) |

Download size and MD5 checksum are recorded in `data/metadata/download_provenance.csv`.

The authors' sample sheet matches all 2,309 of its cells to the matrix, with week and specimen labels agreeing for every one; 85 matrix cells are not in the sheet. The authors' labels and pseudotime are used only as a benchmark, never as an input.

## Pipeline

All scripts are in `scripts/` and run in order.

| Step | What it does |
|---|---|
| `01` (a–g) | Download with provenance, metadata from cell names, sample-sheet matching, GEO metadata (39 samples), specimen table, sex-marker check of specimen identity (12 of 12 consistent) |
| `02` QC | Pre-specified floor of 1,000 detected genes: 50 cells removed, 2,344 kept (at most 4.9% lost per specimen). The matrix has no mitochondrial genes, so there is no mitochondrial filter |
| `03` Normalisation | scran pooled size factors, log-normalisation, top 2,000 variable genes (the five sex genes excluded) |
| `04` PCA | 50 PCs on the variable genes, with checks of what each PC tracks |
| `05` Clustering | 20 PCs, shared-nearest-neighbour graph, Louvain (k = 15), five sensitivity variants, UMAP and per-cluster diagnostics |

## Results so far

![UMAP of fetal prefrontal cortex cells coloured by gestational week](figures/umap_gestational_week.png)

*UMAP of 2,344 cells (GSE104276, gestational weeks 8–26) after QC, normalisation and PCA. Colour shows gestational week. Week and specimen are confounded in this dataset, and UMAP distances are for display only. Exploratory, computational analysis; no experimental validation.*

### Findings so far (exploratory)

- **10 clusters** of 60–411 cells that track gestational age: clusters 2 and 4 are early, 1 and 5 mid, and 3 and 6–10 late.
- **Marker profiles (descriptive, not yet annotated):** cluster 4 looks progenitor-like and cycling (MKI67), cluster 10 progenitor-like and non-cycling, and clusters 2, 5, 6 and 9 neuronal.
- **Robustness:** 4 of 5 parameter variants reproduce the main clustering (adjusted Rand index 0.75–0.92). Dropping PC1 lowers agreement to 0.57, so part of the structure depends on a gene-detection (depth) component.
- **Depth:** PC1 (6.3% of variance) mostly tracks genes detected per cell (R² 0.68); PC2 and PC3 carry the progenitor-versus-neuron contrast and track gestational week. Specimen explains 14–31% of each of the first 10 PCs.
- **Specimen effects:** cluster 1 is largely restricted to one specimen (GW16_PFC1), and two specimens from the same week (GW23) differ, so specimen and age are partly confounded.

## Hypotheses

Written before testing, in `report/hypotheses.md`:

- **H1, H2:** relationships between marker expression and developmental trajectory (H2 with a donor-confounding caveat).
- **H3:** robustness, meaning ARI ≥ 0.7 across variants and at least half of the top 100 trajectory genes replicating in an independent dataset. The clustering results above address only the first part.
- **H4 (exploratory):** developmental timing of SFARI autism-risk genes.

None has been formally tested yet.

## Known limitations

- **Library protocol unverified.** The file name says UMI counts, but median total counts per cell (160,861) are far above typical droplet data and the paper cites Smart-seq2. This affects normalisation choices and is being checked against the paper's Methods.
- **Haemoglobin genes** (HBA1, HBA2, HBB) are detected in every cluster and are not yet handled.
- **No doublet detection yet.**
- **Small sample:** seven of the nine weeks have a single specimen, so age and donor effects cannot be fully separated.

## Next steps

Cell-type annotation; differential expression with a donor-aware design; Slingshot and tradeSeq trajectories; GO enrichment; doublet handling; replication in an independent dataset (candidates: Polioudakis 2019, Nowakowski 2017, Braun 2023); SFARI gene-timing analysis.

## Reproducibility

- Package versions are locked with `renv` (`renv::restore()` to reproduce the environment).
- Raw data and processed objects are not stored in the repo; `scripts/01_data_acquisition.R` downloads the data.
- Analysis decisions are recorded in a dated `report/decisions_log.md`, where possible before they are applied.
- Session info is saved for every step.

## Author

Nandita Kammar. Independent project.