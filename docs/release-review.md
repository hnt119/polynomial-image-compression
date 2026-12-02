# Research edition of 2 December 2026

- The UROP report makes explicit how the square-plus-linear result follows from Pohoata's argument. It includes the full-fiber proof for the balanced cyclotomic family, the torsion multiplicity in the relative-unit count, and a reconstruction of the fixed-prime digit obstruction. The real construction in Lean uses the cited split-prime tower as its external hypothesis.
- The split-quadratic paper proves the sharp image inequality, classifies all equality cases, gives depth-uniform effective stability for two arbitrary probability laws, and proves the optimal coefficient two over depths for one prescribed uniform ideal input.
- The theorem index connects both manuscripts to the supporting arithmetic and Lean declarations. The finite check for the four recorded radical parameters certifies their image sizes, including all coincidences. The later parameters' optimality remains a separate assertion.

[Manuscripts and proofs](../research/results.md) · [Prior implications and questions of attribution](related-work.md) · [Finite radical calculation](../examples/radical-fixed-table/README.md) · [November academic edition](../research/reports/2026-11-05-ma2288/MA2288-Polynomial-Image-Compression.pdf)

## Proof provenance

Public commit `40d8fb0dbe4b` records the accepted proof project under the public repository’s history. The reviewed commit `0b654668ebe2` and the tagged edition carry the same Lean sources, dependency pins and verification scripts. From a full checkout, run `git rev-parse 40d8fb0dbe4b:lean research-2026-12-02:lean`. Both tree IDs should read `3cf2c9054b0fdf4dc618ecd4c4abc6171ed38560`. [Public proof commit](https://github.com/hnt119/polynomial-image-compression/commit/40d8fb0dbe4bd7fab691ed8049827680148f5a92) · [Local verification record](../research/verification/2026-12-02.json)

The reproduction guide describes the clean build, transitive axiom audit and per-module kernel replay. Both manuscripts disclose AI assistance with proof reconstruction, formalization and editing. [Reproduction guide](reproduce-lean.md)
