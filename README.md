# Polynomial-image compression

**Huang Yixuan** · Department of Mathematics, National University of Singapore

MA2288 undergraduate research supervised by **Prof. Tran Chieu Minh**

A set $A$ of $n$ real numbers gives $n^2$ ordered pairs. For a fixed polynomial $P$, can one choose arbitrarily large $A$ for which those pairs give at most $n^{2-\varepsilon}$ distinct values, with the same $\varepsilon>0$ throughout? The UROP report gives such a construction for a family of quadratics. The second paper determines exactly when restricting congruence classes breaks even for split binary quadratics, and how closely a nearly optimal restriction resembles an optimal one. [Mathematical results, proofs and Lean declarations](research/results.md)

## A real construction for square-plus-linear polynomials

For every fixed $a,b,c,e\in\mathbb Z$, let $P(x,y)=(ax+by)^2+cx+ey$. There are $\varepsilon_P>0$ and finite $A_j\subset\mathbb R$, with $|A_j|\to\infty$, such that

$$
|P(A_j,A_j)|\le |A_j|^{2-\varepsilon_P}.
$$

The example $(x+2y)^2+3x-y$ lies outside the additive and multiplicative exceptions of Elekes–Rónyai. In this family the exact condition for that is $ab(ae-bc)\ne0$. A common dilation of both inputs and an affine change of output extend the compression theorem to every fixed rational quadratic with rank-one homogeneous part. [Theorem and proof](research/proofs/c0-v5/theorem-and-proof.tex) · [Rational normalization](research/EVIDENCE_INDEX.md#rational-corollary)

Take algebraic integers whose real conjugates all lie in a fixed interval. Embed them in $\mathbb R$ and divide by the product of the chosen split primes. After clearing this denominator, every output is a square modulo each prime. Counting both the available inputs and the possible outputs in each square residue class gives a power saving as the field degree grows. Pohoata's proof for $(x-y)^2+x+y$ gives the general coefficient statement by changing the bound on conjugate sizes. Liu gives a related construction for $(x-y)^2+Mx$. Lean checks the deduction from the split-prime tower supplied by the cited Proposition 3.8. [Pohoata, §§3–4](https://arxiv.org/html/2606.13619v2#S3) · [Liu, §5](https://arxiv.org/html/2606.16738v1#S5) · [External tower theorem](https://cdn.openai.com/pdf/74c24085-19b0-4534-9c90-465b8e29ad73/unit-distance-proof.pdf#page=12) · [Counting argument](docs/release/2026-11-05/shared-quadratic.md)

**UROP report** · [PDF](research/manuscripts/urop.pdf) · [LaTeX](research/manuscripts/urop.tex) · [Lean theorem and its external hypothesis](lean/SplitRigidity/UROPTheorem.lean#L23)

## A sharp image inequality and its equality cases

How much can a restriction on residues save when one pays for restricting **both** inputs? For $Q=x^2+xy+y^2$ modulo $19^2$, taking both inputs divisible by $19$ gives just one output. The output density is $1/361$, exactly the product of the two input densities $1/19$.

In general let $R=\prod_{i=1}^r R_i$, where $r\ge1$ and each $R_i=\mathcal O_i/(\pi_i^{k_i})$ is a quotient of a discrete valuation ring of depth $k_i\ge1$. Its residue field has odd order $q_i\ge19$. In each coordinate take $F_i(x,y)=a_ix^2+b_ixy+c_iy^2$ with $a_i,c_i$ units, $b_i$ arbitrary and discriminant reducing to a nonzero square. Let $F$ act coordinatewise. For all nonempty $B,C\subseteq R$,

```math
\frac{|R|\,|F(B,C)|}{|B|\,|C|}\ge1.
```

Equality holds precisely when $B=C=I$ for an ideal $I=\prod_i\pi_i^{s_i}R_i$ with $0\le 2s_i\le k_i$. In one factor, the proof first shows strict expansion of sets with nested row neighborhoods over the residue field. Above any residue pair different from $(0,0)$ at least one derivative is a unit, so outputs lift through every digit. Above the origin homogeneity removes two digits. Repeated concentration there accounts for the powers $\pi_i^{s_i}$ in the common ideal. At fixed input-population and output-capacity bounds, the theorem limits the residue factor in the real counting argument. The real power-saving question for $Q$ remains open. [Written proof, §4](research/manuscripts/split-quadratic.tex#L214) · [Lean inequality](lean/SplitRigidity/RigidityLower.lean#L109) · [Lean equality classification](lean/SplitRigidity/RigidityEquality.lean#L225)

## Effective stability, including correlated inputs

In a product ring, slices of $B$ and $C$ can have different sizes, and their images can overlap. The weighted inequality therefore takes the largest product of input weights on each output fiber. For probability laws $\alpha,\beta$ define

$$
E=|R|\sum_{t\in R}\max_{F(x,y)=t}\alpha(x)\beta(y)-1,
$$

with an empty maximum equal to zero. Each law may have arbitrary dependence among its coordinates. The deficit $E$ is nonnegative and vanishes precisely when both laws are uniform on one allowed ideal. There is a single allowed ideal $I$ whose uniform law $\mu_I$ satisfies

```math
\|\alpha-\mu_I\|_1+\|\beta-\mu_I\|_1
\le \min\!\left\{4,\;6^{r-1}\left(\prod_i16q_i^2\right)E\right\}.
```

The $\ell^1$ norm sums absolute differences. Each descent from deficit $e$ to $e'$ costs at most $8(e-e')$. The sum telescopes, giving a constant independent of depth. The product argument aligns the ideals found on different slices. When both laws factor over the coordinates, $16\max_i q_i^2$ suffices in place of the displayed coefficient. For arbitrary laws at fixed residue order, a bound independent of the number of factors remains open. [Stability proof, §5](research/manuscripts/split-quadratic.tex#L545) · [Lean theorem](lean/SplitRigidity/Stability.lean#L159)

**One uniform ideal input.** If either law is uniform on a prescribed allowed ideal $I$, the other law $\alpha$ satisfies

```math
\|\alpha-\mu_I\|_1\le \min\{2,2E\}.
```

This includes mass outside $I$. Inside $I$, a neighborhood bound passes to arbitrary subsets of a product. Outside $I$, the valuations of the outputs separate the contributions. With one input uniform on $R$ and the other uniform off the origin, the distance-to-deficit ratio is $2(1-1/|R|)$. Thus two is the least coefficient valid uniformly over depths, even at each fixed admissible residue order and fixed positive number of factors. [Proof, §7](research/manuscripts/split-quadratic.tex#L608) · [Lean theorem](lean/SplitRigidity/Complete.lean#L8) · [Lean sharpness family](lean/SplitRigidity/Sharpness.lean#L239)

**Split-quadratic paper** · [PDF](research/manuscripts/split-quadratic.pdf) · [LaTeX](research/manuscripts/split-quadratic.tex) · [Theorems and supporting lemmas](research/results.md#finite-ring-results)

## Obstructions and open real problems

For each polynomial below, a fixed power saving on arbitrarily large real same-set inputs is open. The report gives specific limits on possible constructions.

| Polynomial | Result for the construction examined |
|---|---|
| $(x-y)^3+x+y$ | For digit sets of positive-power size with denominators supported on a fixed finite set of primes, the image has quadratic order. [Details](research/tracks/01-cubic-digital/STATUS.md) |
| $(x+2y)^4+3x-y$ | Restricting residues saves locally. At the deeper tested quotients, packing the full real output interval costs more than this saves. [Details](research/tracks/02-quartic-hybrid/STATUS.md) |
| $x^2+xy+y^2$ | An explicit cyclotomic family has quadratic-order image. For another family, the number of unit symmetries is known while the number of actual returns remains open. [Details](research/tracks/03-eisenstein-cartesianization/STATUS.md) |
| $(x-y)^3-3(x+y)$ | On certain inputs that work for the rank-one quadratic, this cubic is injective or has nearly quadratic image, according to the split primes used. [Details](research/tracks/04-cubic-slices/STATUS.md) |

[Statements, proofs and external hypotheses](research/results.md#urop-results) · [Precise open questions](research/OPEN_LEMMAS.md#restart)

## Verification, references and earlier editions

The split-quadratic paper's numbered results have complete Lean 4 proofs. The real construction has a Lean proof conditional on the external field tower. With the pinned toolchain installed, run the following from a full Git checkout to build, audit transitive axioms and replay the project modules with the Lean kernel. [Reproduction guide](docs/reproduce-lean.md) · [Verification evidence and changelog](docs/release-review.md)

```sh
bash lean/scripts/reproduce.sh HEAD
```

The manuscripts describe OpenAI Codex assistance with proof reconstruction, formalization and editing. The literature note explains the prior implications and the open question about earlier finite-ring results. [Literature and attribution](docs/related-work.md) · [How to cite](CITATION.cff)

- [November academic report](research/reports/2026-11-05-ma2288/MA2288-Polynomial-Image-Compression.pdf) · [Permanent PDF download](https://github.com/hnt119/polynomial-image-compression/releases/download/ma2288-report-2026-11-05/MA2288-Polynomial-Image-Compression.pdf) · [One-page summary](research/reports/2026-11-05-evidence-export/summary.pdf) · [Nine-page progress report](research/reports/2026-11-05-evidence-export/report.pdf) · [Three-page quadratic brief](research/exports/2026-11-05-evidence/professor_brief.pdf)
- [Evidence index](research/EVIDENCE_INDEX.md) · [Citation inventory](docs/release/2026-11-07/report-citations.md) · [Project map](research/CURRENT_PROJECT_MAP.md) · [Source gaps](research/MIGRATION_CONFLICTS.md) · [Earlier publication links](docs/WEBSITE_HANDOFF.md)
- [Computational experiments](experiments/) · [Historical checks and document builds](docs/reproducibility.md) · [Publication policy](docs/publishing.md) · [License notice](LICENSE-NOTICE.md)
