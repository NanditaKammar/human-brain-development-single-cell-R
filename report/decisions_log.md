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
