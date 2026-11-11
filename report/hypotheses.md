# Pre-specified hypotheses

Written before analysing the data. Date: 2026-11-11

## H1 (primary): progressive differentiation
- Statement: Along the inferred path from radial glia to intermediate progenitor to excitatory neuron, cells should gradually lose proliferative and stem-like expression and gain neuronal expression.
- Supported if: progenitor genes (e.g. SOX2, PAX6, MKI67) fall along the path while neuronal genes (e.g. STMN2, NEUROD2) rise, and the order of those changes is the same each time the analysis is run.
- Contradicted if: progenitor and neuronal genes are intermingled along the path with no clear hand-over, or the ordering changes substantially under different analysis settings.

## H2: pseudotime vs real time
- Statement: Pseudotime should track gestational week, but only roughly, because cells from different weeks will overlap and some will sit out of order.
- Supported if: the correlation with gestational week is clearly positive but imperfect, with overlap between neighbouring weeks.
- Contradicted if: there is no correlation, which suggests pseudotime reflects something else such as cell cycle or batch, or the correlation is near perfect, which suggests the sampling weeks are driving the ordering.

## H3: robustness and replication
- Statement: The main clusters, the trajectory and the genes associated with it should hold up when analysis choices change, and should reappear in an independent dataset.
- Supported if: the key results survive changes in the number of highly variable genes, the number of principal components, clustering resolution and subsampling, and a substantial share of trajectory genes follow the same pattern in the second dataset.
- Contradicted if: small parameter changes flip the conclusions, or little replicates. That would be a real finding about fragility, not a failed analysis.

## H4 (exploratory): autism-gene timing
- Statement: High-confidence autism-associated genes should not be spread evenly along differentiation. They should concentrate at particular stages.
- Supported if: their expression peaks cluster at specific points on the trajectory more than those of expression-matched random gene sets do.
- Contradicted if: their timing cannot be told apart from matched random gene sets.

***Caution: this is exploratory. Timing shows association, not cause, and no mechanism should be claimed.
