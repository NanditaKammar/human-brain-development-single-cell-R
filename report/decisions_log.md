# Decisions log

Each entry: date, decision, reason.

## 2026-11-10 (project setup)
- Primary dataset: Zhong et al. 2018 (GEO GSE104276). Reason: open access, widest stage range (GW8-26), small enough to inspect fully.
- Project theme: robustness-first reanalysis of progenitor-to-neuron differentiation. Reason: tests which results survive changes in method, time labels and dataset.
- Planned replication dataset: to be chosen after checking data access. Not yet verified.
- Planned extension (exploratory): timing of autism-associated genes along the trajectory, with an interactive 3D protein explorer. Starting with SFARI high-confidence genes; version and download date to be recorded.
- Project is independent; no institutional affiliation stated in the repository.


## 2026-11-21
- Matrix confirmed as 24,153 genes x 2,394 cells (57,822,282 entries; matches file name and a secondary report).
- Cell names encode week and specimen label: 12 specimen labels across 9 weeks (GW10 has 3, GW23 has 2, others 1). To be confirmed against GEO metadata and the sample sheet.
- Donor and age are nearly confounded (7 of 9 weeks have one specimen). H2 correlation will be reported at specimen level and treated with caution.
- Two largest specimens (GW16, GW26) supply 64.2% of cells.
- Addition to H3, made before any expression analysis: leave-one-specimen-out robustness analysis.
- Two cells have zero total counts and will be removed at QC.

## 2026-11-21 (sample sheet)
- Authors' sheet GSE104276_readme_sample_barcode.xlsx has SampleInfo (2,309 cells) and Monocle pseudotime for 1,540 cells (PFC_NPCneuglia_monocle_ident).
- Authors' cell types, subcluster labels and Monocle pseudotime are used ONLY as an external benchmark, never as input to clustering, annotation or trajectory inference. Reason: avoids circularity.
- Addition to H2 and H3 (before any expression analysis): compare our Slingshot pseudotime and clusters against the authors' Monocle pseudotime and labels.
- CellNameBarcodeID sheet has inconsistent sample names (e.g. GW23_PFC1_1 repeated); not used for mapping. Matching is by exact cell name with mismatches reported.
- Primer sheet suggests barcoded, UMI-tagged, 3'-end capture. Platform description to be verified in the Methods before reporting.

## 2026-11-21 (matching results)
- SampleInfo (2,309 cells) matches the matrix by exact cell name: all found; week and PFC label agree for 2,309/2,309.
- 85 matrix cells have no SampleInfo row, including both zero-count cells: GW26 48, GW16 13, GW23 16, GW10 5, GW12 3; none from GW08, GW09, GW13, GW19. Likely authors' QC removals (unverified).
- Decision (before expression analysis): our QC thresholds will be set from QC metric distributions and biological rationale, NOT from the authors' exclusions. The authors' set is kept as a flag column (in_authors_set); we will report how many of the 85 our own QC removes.
- Authors' classes (benchmark only): Stem cells 290, Neurons 1,057, GABAergic 701, OPC 117, Astrocytes 76, Microglia 68.
- 257 of 290 'Stem cells' come from GW09, GW10 and GW16; the other six weeks supply 33. 576 of 701 GABAergic neurons are from GW23/GW26.
- Addition to H2 (before expression analysis): report the pseudotime-week correlation overall AND within the excitatory-neuron class, because cell-type composition differs by week.
- Benchmark comparisons use only cells in the authors' progenitor/excitatory-neuron sheets. Authors' labels never enter our clustering, annotation or trajectory inference.
- Minor inconsistency in authors' sheets: Monocle sheet has 1,057 neurons / 290 NPCs; subcluster sheets have 1,055 / 288.

## 2026-11-22 (GEO metadata)
- GEO series matrix downloaded directly (GEOquery's own download failed); parsed from disk. 39 GEO samples, 12 distinct specimen labels, each with one listed sex. Provenance recorded.
- GEO stage text is incomplete ('week gestation') for 5 samples, GSM2970391-395 (GW23_PFC2_1 to _5). Decision: week is taken from the sample title and the authors' sheet (GW23); no cell week is changed.
- Identifier convention: specimen = week + PFC number (e.g. GW10_PFC2). Treated as one individual per specimen label; this is an inference, to be tested by the sex-marker check below.
- Pre-specified check (before looking at results): for each specimen, if listed sex is female, the fraction of cells detecting XIST must exceed the fraction detecting any Y-linked gene (RPS4Y1, DDX3Y, UTY, KDM5D); if male, the reverse. Any specimen failing this is flagged as a possible cell-to-specimen mapping problem.

## 2026-11-22 (sex-marker check result)
- Pre-specified sex check: 12 of 12 specimens consistent. Female specimens show Y-gene detection <= 0.4%; male specimens show XIST <= 1.4% (larger specimens). Supports specimen-level mapping.
- Limits: cannot separate same-sex specimens (e.g. GW10_PFC2 vs PFC3) or test sub-sample suffixes. GW13_PFC1 (24 cells) passes only weakly (XIST 0.375 vs Y 0.125).
- XIST was detected in only ~68-80% of cells in the larger female specimens: an example of dropout (zeros are ambiguous).
- Planned decision for normalisation (made before analysis): exclude XIST and Y-linked genes from the highly-variable-gene set so clusters are not driven by sex, which is confounded with specimen. They remain in the matrix.

## 2026-11-22 (QC)
- Mitochondrial genome genes are ABSENT from the matrix: no MT-* genes; none of the standard names (MT-ND1, MT-CO1, MT-ATP6, MT-CYB, MT-RNR1/2, or older styles) found. The MT* genes present (MTRNR2L*, MTRF1, MTRR, MTTP, MTSS1, MTUS1, MTX1-3, etc.) are nuclear. Cause unknown (likely filtered upstream; unverified).
- Consequence: no mitochondrial-percentage filter is possible. Limitation to report. QC will use genes detected (and total UMIs), not stacked, because the two track each other closely.
- QC plots show a continuous relationship between total UMIs and genes detected with no natural gap. Threshold will be a documented judgement call. Droplet-style cutoffs (e.g. 200 genes) are not appropriate for these deeply sequenced cells (up to ~1e6 UMIs per cell).
- Authors' excluded cells (the 85) sit mostly at low depth on the UMI-vs-genes scatter (visual impression; to be quantified).

## 2026-11-22 (QC threshold decision, made before applying)
- Cells below genes-detected floors (all 2,394 cells): <200: 16; <500: 30; <1000: 50; <1500: 102; <2000: 215. Of these, outside the authors' set: 16, 30, 50, 54, 60.
- Decision: primary floor = 1,000 genes detected (removes 50 cells, 2.1%, including the 2 empty cells). No stacked UMI floor (UMIs and genes detected are tightly linked). No per-specimen thresholds. No upper cutoff; doublets to be handled separately later.
- Reasons: the log-log scatter shows low-depth cells trailing off from the main cloud. 1,000 removes that tail. The 52 cells at 1,000-1,500 genes form a continuous cloud with no natural break, so a higher floor (1,500: 102 cells; 2,000: 215 cells) has no justification.
- Transparency: this floor was chosen after seeing that all 50 cells below 1,000 genes are absent from the authors' set. That agreement is corroboration, not independent evidence. The authors' set also omits 35 cells with >= 1,000 genes (4 at 1,000-1,500; 6 at 1,500-2,000; 25 at >= 2,000) for reasons we cannot see; we do not replicate those exclusions.
- Sensitivity (H3, robustness): key results will be repeated with floors of 500 and 1,500 genes.
- Flag, not delete: QC status is stored as pass_qc in data/metadata/qc_flags.csv; the raw matrix is untouched.
- To check after applying: cells kept per specimen; whether any specimen loses a disproportionate share.

## 2026-11-22 (QC result)
- Floor of 1,000 genes applied as a flag (pass_qc) in data/metadata/qc_flags.csv; the raw matrix is untouched.
- The 35 cells outside the authors' set that pass our floor look ordinary: median 4,562 genes / 164,118 UMIs (authors' set: 4,028 / 160,681); max 8,771 genes and 512,119 UMIs (authors' set max: 12,458 / 2,188,554). No doublet-like extremes from counts. Reason for their exclusion unknown; we keep them.
- The authors' set has a minimum of 1,011 genes detected, so their lower filter appears to be about 1,000 genes (inference). Our floor therefore largely reproduces it; the independence caveat recorded in the threshold entry stands, and the 500/1,500 sensitivity analysis carries the real weight.
- Doublets: to be decided after reading the paper's Methods on how cells were captured and barcoded.

## 2026-11-22 (specimen QC)
- Floor of 1,000 genes keeps 2,344 of 2,394 cells. Every specimen keeps >= 23 cells; no specimen loses more than 4.9% (GW23_PFC1: 7 of 143; GW26_PFC1: 27 of 747; GW16_PFC1: 9 of 789). GW08 and GW13 lose none. No specimen-specific concern.
- Authors' Gene_num: minimum 1,009 (85 NA = cells outside their set); correlation with our n_genes 0.895; medians differ (2,560 vs 4,028 in their set), so it is a different measure. Consistent with a ~1,000-gene filter on their side; not an exact replication.
- Housekeeping: qc_metrics.csv and qc_flags.csv are sorted alphabetically by cell name, NOT in matrix order (merge() sorts). Always match to the matrix by cell name.

## 2026-11-22 (Module 4 decisions, before running)
- Normalisation: scran pooled size factors (quickCluster + computeSumFactors), then log-normalisation (logNormCounts). Reason: ~700-fold depth range and large cell-type differences; pooling limits composition bias. Library-size factors computed as a check (report correlation).
- HVGs: top 2,000 by modelGeneVar, NO blocking by specimen (specimen ~ age; blocking would remove real signal). Specimen effects checked afterwards on PCA.
- XIST, RPS4Y1, DDX3Y, UTY, KDM5D excluded from HVG selection (as logged 2026-11-22).
- H1 marker genes are reported but never used to select HVGs.
- Sensitivity for H3 (later): HVG numbers of 1,000 and 3,000.

## 2026-11-22 (Module 4 run)
- 03_normalisation.R ran: pooled size factors, 2,000 HVGs with sex genes excluded. Output: data/processed/sce_normalised.rds (git-ignored), data/metadata/hvg_2000.txt, figures/hvg_mean_variance.png.
- scran/scuttle print deprecation warnings (functions moved to the scrapper package). Results unaffected; versions pinned by renv and recorded in results/sessionInfo_03.txt.
- HBA2 (haemoglobin) appears among the top HVGs: possible blood-cell contamination or erythroid cells; to be checked at clustering.

## 2026-11-24 (PCA result)

- Run: 04_pca.R, PCA on 2,000 HVGs (scater::runPCA, 50 PCs), 2,344 cells. Size factors 0.011-13.8 (median 0.71), correlation with total UMI 0.98.
- Scree: PC1 6.3%, PC2 3.0%, PC3 2.0%, PC4 1.2%, PC5 0.85%. Elbow at about PC4-5, flat tail after about PC10.
- PC1: R2 0.68 with log n_genes, 0.45 with log n_umi, 0.30 with specimen, week rho -0.48. Mostly a detection axis.
- PC2: specimen R2 0.31, week rho -0.47. PC3: specimen R2 0.26, week rho 0.40. PC2 and PC3 carry the progenitor versus neuronal marker contrast (descriptive correlations, not a test of H1).
- Median n_genes per specimen ranges from 2,741 (GW23_PFC1) to 5,158 (GW10_PFC3) with no monotonic trend with week; same-week specimens differ (GW10 3,945-5,158; GW23 2,741 vs 3,733). Depth behaves partly as a specimen-level technical factor, not an age effect. The PC1-week correlation is not explained by median depth alone; cell-type mix may contribute (to check at clustering).
- Correction: an earlier chat statement that depth is confounded with week is not supported by the per-specimen medians.
- Leading PCs track week and specimen, which cannot be separated in this dataset.
- Decision (20 PCs and sensitivity at 10 and 30 stated in project chat on 2026-11-22 before the run; recorded here after): use 20 PCs. Do not regress out n_genes or drop PC1, because n_genes also varies by cell type and the choice would be post hoc. Sensitivity run with PCs 2-20. At clustering, check specimen composition and median n_genes per cluster. Plan a leave-one-specimen-out run, noting GW10_PFC3 and GW23_PFC1.
- Status: exploratory, computational only, no experimental validation. 
- Specimen alone explains about 10% of variance in log10 n_genes (R2 0.0995), so depth varies mostly within specimens (cell-level), not between them.

## 2026-11-24 (PCA result)

- Run: 04_pca.R, PCA on 2,000 HVGs (scater::runPCA, 50 PCs), 2,344 cells. Size factors 0.011-13.8 (median 0.71), correlation with total UMI 0.98.
- Scree: PC1 6.3%, PC2 3.0%, PC3 2.0%, PC4 1.2%, PC5 0.85%. Elbow at about PC4-5, flat tail after about PC10.
- PC1: R2 0.68 with log n_genes, 0.45 with log n_umi, 0.30 with specimen, week rho -0.48. Mostly a detection axis.
- PC2: specimen R2 0.31, week rho -0.47. PC3: specimen R2 0.26, week rho 0.40. PC2 and PC3 carry the progenitor versus neuronal marker contrast (descriptive correlations, not a test of H1).
- Median n_genes per specimen ranges from 2,741 (GW23_PFC1) to 5,158 (GW10_PFC3) with no monotonic trend with week; same-week specimens differ (GW10 3,945-5,158; GW23 2,741 vs 3,733). Depth behaves partly as a specimen-level technical factor, not an age effect. The PC1-week correlation is not explained by median depth alone; cell-type mix may contribute (to check at clustering).
- Correction: an earlier chat statement that depth is confounded with week is not supported by the per-specimen medians.
- Leading PCs track week and specimen, which cannot be separated in this dataset.
- Decision (20 PCs and sensitivity at 10 and 30 stated in project chat on 2026-11-22 before the run; recorded here after): use 20 PCs. Do not regress out n_genes or drop PC1, because n_genes also varies by cell type and the choice would be post hoc. Sensitivity run with PCs 2-20. At clustering, check specimen composition and median n_genes per cluster. Plan a leave-one-specimen-out run, noting GW10_PFC3 and GW23_PFC1.
- Status: exploratory, computational only, no experimental validation. 

## 2026-12-29 (Module 5b decisions, before running)

- Checks A-D were proposed in project chat on 2026-11-25 AFTER seeing the clustering diagnostics (data-informed, not blind); adopted here before they are run.
- A: within GW16_PFC1 only, compare cluster 1 with the other GW16_PFC1 cells (findMarkers, Wilcoxon, up in cluster 1); report median n_genes and whether the top 50 genes are mainly haemoglobin, ribosomal or other technical genes. This is the only cluster comparison run before annotation.
- B: recompute HVGs excluding the five sex genes AND haemoglobin genes (HBA1, HBA2, HBB, HBD, HBE1, HBG1, HBG2, HBM, HBQ1, HBZ where present); PCA on those HVGs; same clustering settings (20 PCs, k = 15, Louvain); report ARI versus the main clustering. Main analysis unchanged unless this changes conclusions materially; any change is logged first.
- C: a cluster is labelled specimen-restricted if more than 90% of its cells come from one specimen AND no specimen from the adjacent weeks has 2% or more of its cells in that cluster. The rule applies to all clusters. Flagged clusters stay in sensitivity analyses and are flagged as excluded from the primary trajectory analysis.
- D: annotation marker sets fixed before looking at any cluster-specific markers: radial glia (SOX2, PAX6, HES1, VIM, HOPX, PTPRZ1, FABP7); cycling (MKI67, TOP2A); intermediate progenitors (EOMES, NEUROG2, PPP1R17); excitatory neurons (NEUROD2, NEUROD6, STMN2, SLC17A7, SATB2, TBR1, BCL11B); inhibitory (GAD1, GAD2, DLX1, DLX2, DLX5); astrocytes (AQP4, GFAP, S100B); oligodendrocyte lineage (OLIG1, OLIG2, PDGFRA, SOX10); microglia (AIF1, C1QA, TYROBP, CX3CR1); endothelial/pericyte (CLDN5, PECAM1, PDGFRB); blood (HBA1, HBA2, HBB). Descriptive mean expression and dot plot by cluster; labels assigned by hand afterwards and logged.
- Status: exploratory, computational only, no experimental validation. 

## 2026-12-29 (Module 5b results and provisional labels)

- B: ARI between the main clustering and the haemoglobin-excluded clustering = 0.892. Haemoglobin genes do not drive the clustering.
- A: within GW16_PFC1, median genes detected: cluster 1 = 6783, other cells = 4108. Top 25 genes higher in cluster 1 are neuronal/synaptic (SCN2A, GRIN1, GRIK2, DLG2, ANK2, CAMKV, ARPP21, CRYM); none are haemoglobin, ribosomal or mitochondrial. Maximum AUC about 0.78. This cannot separate a real neuron-like population from better capture or higher detection.
- C: only cluster 1 is flagged specimen-restricted (96.7% GW16_PFC1; adjacent-week specimens have at most 0.8% of their cells in it). Cluster 5 (88.4% GW16_PFC1; adjacent specimens 33%) is not flagged; the rule was not changed after seeing the result. Cluster 1 is excluded from the primary trajectory analysis and kept in sensitivity analyses.
- D (descriptive mean logcounts): cluster 3 AIF1 8.5, C1QA 7.2, TYROBP 7.6 (all other clusters 1.7 or lower); cluster 7 DLX2 5.0, GAD1 4.5; cluster 4 MKI67 3.6, TOP2A 5.4; cluster 10 S100B 5.5, GFAP 2.2. HBA2 is 3.0-7.9 in every cluster (highest in 8 and 9), consistent with ambient haemoglobin signal across the dataset. Oligodendrocyte-lineage and endothelial markers are near zero everywhere.
- Correction: an earlier descriptive summary said cluster 3 was low on all markers. The earlier marker list had no microglia genes. Cluster 3 is microglia-like.
- Provisional labels (marker-based, read from the dot plot and means, unvalidated; to be benchmarked against the authors' labels only afterwards): 1 = neuron-like, specimen-restricted, unresolved; 2 = early excitatory-neuron-like; 3 = microglia-like; 4 = cycling progenitor-like; 5 = mixed neuronal and radial-glia signal (possible transition state or doublets, low confidence); 6 and 9 = excitatory-neuron-like; 7 = inhibitory-lineage-like; 8 = neuron-like with haemoglobin signal and low gene detection, low confidence; 10 = non-cycling radial-glia/astroglia-like.
- Status: exploratory, computational only, no experimental validation. Protocol and donor identity still unverified. 

## 2026-12-31 (Protocol evidence)

- The Human Cell Atlas project page for this dataset lists library construction method: Smart-seq2. It lists no sequencing platform. This is a secondary source; the paper's Methods were not readable (paywalled), so the protocol is probable but NOT verified against the paper.
- Consistent with this: median total counts per cell about 160,000 (too high for droplet UMI data), and the paper's reference list cites Smart-seq2 and Census.
- Consequence if confirmed: wells hold one cell each, so droplet-style doublets are not the main concern (double capture still possible); the matrix named UMI_count is likely Census-style count estimates, not true UMIs. The report must not describe the data as UMI or droplet-based.
- Status: exploratory, computational only, no experimental validation. 

## 2026-12-31 (Count type check)

- Checked the first 200 cells: every non-zero value in the count matrix is a whole number (min 1, median 13, mean 43.5, max 22,507).
- This weakens the earlier guess that the matrix holds Census-style estimated counts. Whole numbers are consistent with read counts, UMI-like counts or rounded estimates; the type is undetermined. The report will say 'counts of undetermined type' until the Methods are verified.
- No change to the pipeline: scran size factors and logNormCounts accept integer counts.
- Status: exploratory, computational only, no experimental validation. 

## 2026-12-31 (Module 5c sensitivity plan, before running)

- S1 QC floor: repeat the pipeline with minimum genes detected = 500 and 1,500 instead of 1,000.
- S2 variable genes: repeat with the top 1,000 and top 3,000 instead of 2,000 (same exclusions: sex genes).
- S3 leave-one-specimen-out: drop each of the 12 specimens in turn, recompute HVGs, PCA and clustering on the remaining cells (20 PCs, k = 15, Louvain). GW10_PFC3 and GW23_PFC1 are examined with particular care because they differ most in depth and composition.
- Metrics for every run: number of clusters; ARI against the main clustering on the cells both runs share; and for each main cluster, the best Jaccard overlap with any cluster in the new run. A main cluster counts as reproduced in a run if that best Jaccard is 0.5 or higher (threshold fixed now).
- Thresholds: H3 uses ARI of 0.7 or higher. All runs are reported, including those that fail. The main analysis is not changed unless a change is logged first.
- These runs test stability of the clustering to analysis choices. They do not validate the clusters biologically.
- Status: exploratory, computational only, no experimental validation. 

## 2026-12-31 (Module 5c sensitivity results)

- Control S0 (all cells, 2,000 HVGs) reproduces the main clustering exactly (ARI 1.000; every cluster Jaccard 1.00), so the sensitivity function is a faithful copy of the pipeline. S0 was added to the logged plan as a control.
- ARI against the main clustering across the 14 sensitivity runs: min 0.683 (S3_drop_GW26_PFC1), median 0.811, max 0.933. 13 of 14 runs meet the pre-set 0.7 threshold; below it: S3_drop_GW26_PFC1.
- Number of clusters per run: 7 to 10.
- Main clusters with best Jaccard below 0.5 (not reproduced), by run: cluster 1: drop_GW16_PFC1; cluster 2: none; cluster 3: hvg1000, drop_GW09_PFC1, drop_GW12_PFC1, drop_GW26_PFC1; cluster 4: none; cluster 5: drop_GW16_PFC1; cluster 6: none; cluster 7: none; cluster 8: hvg3000, drop_GW09_PFC1, drop_GW23_PFC2, drop_GW26_PFC1; cluster 9: drop_GW26_PFC1; cluster 10: drop_GW12_PFC1, drop_GW23_PFC1, drop_GW26_PFC1.
- Reading: clusters 2, 4, 6 and 7 reproduce in every run. Clusters 1 and 5 fail only when GW16_PFC1 is dropped (expected: they are mostly that specimen). Cluster 9 fails only without GW26_PFC1. Cluster 10 is moderately sensitive (three failures). Cluster 3 (60 cells, microglia-like markers) and cluster 8 (haemoglobin signal) are fragile as partitions; small-cluster Jaccard is also sensitive to a few cells moving.
- This supports the clustering component of H3 (ARI of 0.7 or higher in 13 of 14 runs). The second H3 component (50% of top-100 trajectory genes replicating) is untested: no trajectory and no replication dataset yet. S1 (QC floor) is still to run.
- These runs test stability to analysis choices only. They do not validate the clusters biologically.
- Status: exploratory, computational only, no experimental validation. 
