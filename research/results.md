# Mathematical results and their Lean proofs

The UROP report treats real values on a Cartesian square $A\times A$. The finite-ring paper treats the cost of restricting two sets of input residues. This index gives the mathematical statements, the written arguments and the Lean declarations that establish them.

| Read first | Written proof | Formal verification |
|---|---|---|
| Square-plus-linear construction | [UROP report, §3](./manuscripts/urop.tex#L367) | [`square_plus_linear_compression`](../lean/SplitRigidity/UROPTheorem.lean#L33), conditional on the external field tower |
| Split-quadratic inequality and all equality cases | [Finite-ring paper, §§2–4](./manuscripts/split-quadratic.tex#L150) | [`rigidity_image_bound`](../lean/SplitRigidity/RigidityLower.lean#L109) and [`rigidity_equality`](../lean/SplitRigidity/RigidityEquality.lean#L225), checked |
| Stability for two correlated laws | [Finite-ring paper, §5](./manuscripts/split-quadratic.tex#L268) | [`stability`](../lean/SplitRigidity/Stability.lean#L159), checked |
| Optimal coefficient with one uniform ideal input | [Finite-ring paper, §7](./manuscripts/split-quadratic.tex#L608) | [`theorem14`](../lean/SplitRigidity/Complete.lean#L8) and [`anchored_sharpness_realized`](../lean/SplitRigidity/Sharpness.lean#L239), checked |

[Finite-ring results](#finite-ring-results) · [Real constructions and obstructions](#urop-results) · [Finite-ring paper PDF](./manuscripts/split-quadratic.pdf) · [UROP report PDF](./manuscripts/urop.pdf) · [Literature and attribution](../docs/related-work.md)

All numbered results of the finite-ring paper have Lean proofs under the paper's hypotheses. For the UROP report, the entries below identify the imported theorems and the assumptions of each proved implication. The manuscripts credit Huang Yixuan and describe OpenAI Codex's role in proof reconstruction and formalization. [Manuscript credits](./manuscripts/split-quadratic.tex#L844) · [Report methodology](./manuscripts/urop.tex#L175)

<a id="finite-ring-results"></a>

## Finite-ring results

Each factor is $R_i=\mathcal O_i/(\pi_i^{k_i})$, a quotient of a discrete valuation ring of positive depth, with odd residue order $q_i\ge19$. On $R=\prod_{i=1}^r R_i$, $r\ge1$, the coordinate form is $F_i(x,y)=a_i x^2+b_i xy+c_i y^2$. The coefficients $a_i,c_i$ are units, $b_i$ is arbitrary, and $b_i^2-4a_i c_i$ reduces to a nonzero square. An **allowed ideal** has the form $I=\prod_i\pi_i^{s_i}R_i$ with $0\le2s_i\le k_i$. Write $\mu_I$ for its uniform probability law. [Definitions and hypotheses](./manuscripts/split-quadratic.tex#L84)

For nonnegative weights $\alpha,\beta$, the functional $\Phi$ is $|R|$ times the sum over outputs $t$ of the largest $\alpha(x)\beta(y)$ on the fiber $F(x,y)=t$. An empty fiber contributes zero. For probability laws put $E=\Phi-1$ and $`d=\min_I(\|\alpha-\mu_I\|_1+\|\beta-\mu_I\|_1)`$. The norm is total absolute distance, without a factor of one half. The two inputs enter as a product $\alpha(x)\beta(y)$, while the coordinates of each law may be arbitrarily dependent. [Functional and distance](./manuscripts/split-quadratic.tex#L91)

### Theorem 1 · Sharp image inequality and equality

For all nonnegative weights, $\Phi\ge(\sum\alpha)(\sum\beta)$. At positive masses, equality holds exactly when each weight is a positive constant on the same allowed ideal and vanishes elsewhere. A zero weight gives equality with every opposite weight. Thus $`|R|\,|F(B,C)|\ge|B||C|`$, with equality precisely for an empty input or $B=C=I$ allowed. The multiplier $|R|$ is optimal. On every residue block except $(0,0)$ a unit derivative allows every target lift. On the $(0,0)$ block both inputs are divisible by the uniformizer and the quadratic drops two digits. Equality at each step forces both laws to be uniform or to descend together. In a product the slice argument forces a common ideal across slices. The formal proof also obtains necessity for equality by applying Theorem 2 at zero deficit. [Statement](./manuscripts/split-quadratic.tex#L102) · [Local and product proof, §4](./manuscripts/split-quadratic.tex#L214) · [Direct inequality](../lean/SplitRigidity/RigidityLower.lean#L109) · [Optimal multiplier](../lean/SplitRigidity/RigidityEquality.lean#L192) · [Weighted equality](../lean/SplitRigidity/RigidityEquality.lean#L225) · [Set equality](../lean/SplitRigidity/RigidityEquality.lean#L239)

### Theorem 2 · Effective stability

For arbitrary probability laws, $d\le\min(4,C_{\mathbf q}E)$ with $C_{\mathbf q}=6^{r-1}\prod_i(16q_i^2)$. The coefficient is uniform over depths, valuation rings and admissible lifts for the given residue orders. At each fixed list of residue fields the order $E$ as $E\downarrow0$ is sharp. Each singular descent costs at most $8(e-e')$ when the deficit falls from $e$ to $e'$, and these differences telescope. A coupling aligns the choices of ideal on different slices of a product. The least coefficient for two arbitrary laws remains open, as does the existence of a coefficient independent of the number of factors at fixed residue order. [Statement](./manuscripts/split-quadratic.tex#L117) · [Proof from Propositions 9–11, §5](./manuscripts/split-quadratic.tex#L545) · [Stability and sharpness in Lean](../lean/SplitRigidity/Stability.lean#L159)

### Lemma 3 · Row and column degrees

Over the residue field of size $q$, take $T$ among the nonzero outputs, $m=|T|$ and $H=F^{-1}(T)$. The row and column degrees $d_x,e_y$ each have total signed deviation $-m$ from $m$ and sum of squared deviations at most $2m(q-m)$. For a labeled Ferrers graph $G$ (its row neighborhoods are nested), $|G\triangle H|$ is at least $m(q-m)-(\sum_x|d_x-m|+\sum_y|e_y-m|)/2$, which is at least $m(q-m)-\sqrt{2qm(q-m)}$. [Moment and strip proof, §2](./manuscripts/split-quadratic.tex#L150) · [Full chain in Lean](../lean/SplitRigidity/SeparateDegrees.lean#L11)

### Lemma 4 · Field expansion and the origin

Every nonempty proper Ferrers graph satisfies $q|F(G)|>|G|$. If its only zero-output cell is the origin and a nonzero output occurs, then $`q|F(G)\setminus\{0\}|-|G|\ge8q/19>\sqrt q`$. This extra margin pays for removing the origin in the residue estimate. [Field proof, §2](./manuscripts/split-quadratic.tex#L168) · [Strict expansion](../lean/SplitRigidity/FerrersExpansion.lean#L117) · [Origin gap](../lean/SplitRigidity/FerrersExpansion.lean#L200)

### Proposition 5 · Strengthened residue inequality

For field weights $A,B$, let $L_t$ be the maximum of $A_x B_y$ over the fiber with the origin removed. Then $S=\max(A_0B_0,qL_0)+q\sum_{t\ne0}L_t\ge(\sum A)(\sum B)$. At positive masses equality means either both weights are constant or both are concentrated at zero. For the ordinary field inequality, only the pair of positive constants gives positive-mass equality. [Weighted-level proof, §3](./manuscripts/split-quadratic.tex#L190) · [Both inequalities and equality cases](../lean/SplitRigidity/FieldWeights.lean#L131)

### Lemma 6 · Residue dichotomy

For residue probability laws let $P,p$ be the maximum and minimum of $A_xB_y$. If $S-1\le e\le1/(4q^2)$, then $P-p\le3e$ or both origin masses are at least $7/8$. This selects the terminal estimate or a descent. [Dichotomy proof, §5](./manuscripts/split-quadratic.tex#L268) · [Lean](../lean/SplitRigidity/ResidueDichotomy.lean#L105)

### Lemma 7 · Uniform terminal estimate

For laws on a positive-depth quotient with $e=E\le1/(4q^2)$, apply Lemma 6 to the two residue-class mass distributions. In the case $P-p\le3e$, the sum of the distances from the uniform law on the **entire quotient** is at most $16q^2e$. [Smooth-block proof, §5](./manuscripts/split-quadratic.tex#L320) · [Lean](../lean/SplitRigidity/UniformTerminal.lean#L166)

### Lemma 8 · Cost of a singular descent

Under the same small-deficit hypothesis, two origin masses at least $7/8$ force depth $k\ge2$. Taking normalized maxima on central lifts gives laws at depth $k-2$ with deficit $0\le e'\le e$. Redistributing each reduced mass uniformly across its $q$ central lifts costs at most $8(e-e')$ in the sum of the two distances. This lift preserves $\ell^1$ distance and sends the reduced ideal of exponent $j$ to the original ideal of exponent $j+1$. [Descent proof, §5](./manuscripts/split-quadratic.tex#L363) · [Depth-one exclusion](../lean/SplitRigidity/SingularBudget.lean) · [Descent](../lean/SplitRigidity/SingularDescent.lean#L87) · [Ideal lift](../lean/SplitRigidity/SingularIdeal.lean)

### Proposition 9 · A single factor at all depths

For two arbitrary laws in one factor, $d\le16q^2E$. Each descent spends a difference of consecutive deficits, so the costs telescope across depth. For $E>1/(4q^2)$ the elementary bound $d\le4$ suffices. [Depth induction, §5](./manuscripts/split-quadratic.tex#L419) · [Lean](../lean/SplitRigidity/LocalStability.lean#L156)

### Proposition 10 · Aligning correlated slices

Suppose every pair of laws on the complementary product $Z$ obeys $d_Z\le C_Z E_Z$. For a local factor $X$ with $C_X=16q^2$, every pair of laws on $X\times Z$ obeys $d\le(17C_X+8C_Z+4C_XC_Z)E$. A uniform-output coupling aligns the ideals chosen on different slices. No coordinate independence is required of either input. [Slice and alignment proof, §5](./manuscripts/split-quadratic.tex#L445) · [Alignment](../lean/SplitRigidity/Alignment.lean) · [Two-factor estimate](../lean/SplitRigidity/StabilityStep.lean#L12)

### Proposition 11 · Sharpness of the linear order

At depths one, for any fixed admissible fields and forms and every $0<h<1$, there are product inputs with $E=h(q_1-1)/2$ and $d=2h(1-1/q_1)=4E/q_1$. Thus even independent inputs rule out a bound of order $o(E)$ on these data. [Perturbation proof, §5](./manuscripts/split-quadratic.tex#L522) · [Exact family](../lean/SplitRigidity/PerturbationDVR.lean#L12) · [Small-deficit consequence](../lean/SplitRigidity/Stability.lean#L185)

### Corollary 12 · Product laws

If each of the two inputs is itself a product of coordinate laws, then $d\le\min(4,16(\max_i q_i^2)E)$. Here $1+E=\prod_i(1+E_i)$, and replacing one tensor factor at a time bounds the total distance by the sum of local distances. The constant is independent of the number of factors for bounded residue orders. [Factorization proof, §6](./manuscripts/split-quadratic.tex#L557) · [Product identities](../lean/SplitRigidity/Corollaries.lean) · [Corollary 12](../lean/SplitRigidity/LocalStability.lean#L163)

### Corollary 13 · Near-equality for sets

For nonempty $B,C$, let $\delta=|R||F(B,C)|/(|B||C|)-1$. There is a single allowed ideal $I$ for which the sum, over the two inputs $S=B,C$ counting each once, of $(|S\triangle I|+\big||S|-|I|\big|)/\max(|S|,|I|)$ is at most $\min(4,C_{\mathbf q}\delta)$. The numerator accounts for both disagreement and cardinality imbalance. [Uniform-law computation, §6](./manuscripts/split-quadratic.tex#L584) · [Lean](../lean/SplitRigidity/Stability.lean#L174)

### Theorem 14 · Optimal coefficient for one uniform ideal law

Fix an allowed $I$ and put $L=I^2=\prod_i\pi_i^{2s_i}R_i$, the product ideal in the ring. For any probability law $\alpha$ on the whole ring, in either input order, $`d(\alpha,\mu_I)=\|\alpha-\mu_I\|_1\le\min(2,2E)`$. Every $S\subseteq I$, including a correlated set, satisfies $|F(S,I)|/|L|\ge1-(1-|S|/|I|)^2$. A set-expansion estimate inside $I$ passes to correlated subsets of a product and then to weights by integration over level sets. Outside $I$, a coordinate of valuation $v_i<s_i$ forces output valuation $2v_i$. Distinct exterior shells have disjoint outputs. Removing the origin from one full-ring uniform input and renormalizing gives $d=2/N$ and $E=1/(N-1)$ for $N=|R|$. Thus two is optimal over depths even for fixed admissible residue order and fixed positive factor count. [Statement](./manuscripts/split-quadratic.tex#L611) · [Assembly and sharpness, §7.4](./manuscripts/split-quadratic.tex#L755) · [Theorem 14](../lean/SplitRigidity/Complete.lean#L8) · [Expanded statement in Lean](../lean/SplitRigidity/Target.lean#L40) · [Fixed-field sharpness](../lean/SplitRigidity/Sharpness.lean#L239)

### Proposition 15 · Exact coefficient for supported laws

Write $p(S)=|S|/|I|$ and $v(S)=|F(S,I)|/|L|$. For $C>0$, $`\|\alpha-\mu_I\|_1\le CE`$ for every law supported on $I$ if and only if $v(S)-p(S)\ge2p(S)(1-p(S))/C$ for every $S\subseteq I$. For fixed data the least such $C$ is the maximum of $2p(1-p)/(v-p)$ over nonempty proper $S$. Uniform laws on subsets give necessity. Integrating level sets gives sufficiency. [Coarea proof, §7.1](./manuscripts/split-quadratic.tex#L625) · [Equivalence and attained maximum](../lean/SplitRigidity/Proposition15.lean#L225)

### Lemma 16 · Neighborhood duality and products

For a relation from a finite probability space $(X,\mu)$ to $(T,\nu)$, forward expansion $\nu(N^+(S))\ge1-(1-\mu(S))^2$ is equivalent to $\mu(N^-(B))\ge\sqrt{\nu(B)}$ for all target sets $B$. The inverse inequality passes to finite coordinatewise products with product reference measures, for arbitrary subsets of the product. The two-factor proof takes a weighted Euclidean norm of slice bounds and uses its triangle inequality. [Proof, §7.2](./manuscripts/split-quadratic.tex#L650) · [Duality](../lean/SplitRigidity/Basic.lean#L84) · [Two factors](../lean/SplitRigidity/Product.lean) · [Finite products](../lean/SplitRigidity/FiniteProduct.lean#L51)

### Lemma 17 · Local coupling criterion

Suppose an edge-supported coupling has the specified marginals, its conditional-expectation operator has mean-zero $L^2$ norm at most $1/2$, and every target has inverse-neighborhood mass at least $1/3$. Then every target set of mass $b$ has inverse-neighborhood mass at least $\sqrt b$. Both the norm and the singleton coverage are hypotheses of this general lemma. [Proof, §7.2](./manuscripts/split-quadratic.tex#L676) · [Lean](../lean/SplitRigidity/LocalCriterion.lean#L202)

### Lemma 18 · Exact quadratic-channel norm

On $S=\mathcal O/(\pi^\ell)$ with $\ell\ge1$, for units $A,B$ let $Kh(x)$ be the average of $h(Awx+Bw^2)$ over unit $w$. With uniform measures, its centered $L^2$ norm is exactly $\sqrt{2q}/(q-1)$ at every covered depth. The field block attains the bound. The proof counts the Gram kernel and controls the successive lifts. [Spectral proof, §7.3](./manuscripts/split-quadratic.tex#L688) · [Real upper bound and attainment](../lean/SplitRigidity/Channel.lean#L172) · [Complex version](../lean/SplitRigidity/ComplexSpectrum.lean#L30)

### Lemma 19 · Rows reaching one target

At positive depth every target of the admissible quadratic is reached from at least a fraction $(q-3)/(2q)$ of all rows, with the second input free. Completing the square gives $Y^2-X^2$ after scaling, and solutions with nonzero $Y$ lift in every digit. For $q\ge19$ this supplies the singleton hypothesis of Lemma 17. [Counting and lifting proof, §7.3](./manuscripts/split-quadratic.tex#L746) · [Lean](../lean/SplitRigidity/RowDVR.lean#L64)

### Implication for real inputs and open questions

If every occupied residue class contains at least $L_X,L_Y$ inputs in the two positions, and each occupied output class contains at most $U$ candidate real values, the certified normalized image upper bound is $U\Lambda/(|R|L_XL_Y)$, where $\Lambda=|R||F(B,C)|/(|B||C|)$. At fixed population and capacity constants its least residue factor is one. The actual real image can be smaller than its cover. For two freely varying laws at common residue order $q$, the current bounds are $2\le K_r(q)\le6^{r-1}(16q^2)^r$. Uniform control in $r$ and the exact minimum residue factor for incompatible prescribed cardinalities remain open. [Counting certificate, §1](./manuscripts/split-quadratic.tex#L133) · [Related results, §8](./manuscripts/split-quadratic.tex#L812) · [Open questions, §9](./manuscripts/split-quadratic.tex#L824) · [Formal counting lemma](../lean/SplitRigidity/Counting.lean#L57)

<a id="urop-results"></a>

## Real constructions and obstructions

For one fixed polynomial $P$, the objective is to exhibit arbitrarily large finite $A\subset\mathbb R$ with $|P(A,A)|\le |A|^{2-\varepsilon}$ for a fixed $\varepsilon>0$. A bound must cover every ordered pair in $A^2$. The square-plus-linear theorem gives such sets. For the full-rank quadratic and the two cubics, the report also proves lower bounds on the images of specified constructions. [Real image problem](./manuscripts/urop.tex#L117) · [Power-saving objective](./manuscripts/urop.tex#L145) · [Report conclusion](./manuscripts/urop.tex#L738)

### Report Theorem 1 · Square of a linear form plus a linear term

For **every** fixed $a,b,c,e\in\mathbb Z$, put $P=(ax+by)^2+cx+ey$. There are $\varepsilon_P>0$ and unbounded real input sizes $n=|A|$ with $|P(A,A)|\le n^{2-\varepsilon_P}$. This includes zero coefficients and both special and nonspecial examples. For primes splitting throughout the selected tower, write $\rho=\prod_{p}(p+1)/(2p)$ and $C_P=2((|a|+|b|)^2+|c|+|e|)+1$. The proof fixes $\theta=C_PD\rho<1$, with $D$ the common root discriminant, and $X>\max(\prod p,\sqrt D)$ before letting the degree grow. It gives $\varepsilon_P=-\log\theta/\log(2X+1)$. At each degree the Chinese remainder theorem bounds the number of square-residue vectors, and packing bounds the number of outputs per vector. The radius of the box stays fixed while its input population grows with the degree. The Lean theorem constructs the common real set and bounds its full image conditional on the cited split-prime tower theorem. [Statement and real inputs, §3.1](./manuscripts/urop.tex#L367) · [Parameter choice, §3.2](./manuscripts/urop.tex#L406) · [Input and output counts, §§3.3–3.4](./manuscripts/urop.tex#L447) · [Exponent, §3.5](./manuscripts/urop.tex#L507) · [Lean theorem](../lean/SplitRigidity/UROPTheorem.lean#L33)

### Exceptional representations and rational rank-one quadratics

Over the reals, the square-plus-linear polynomial has an Elekes–Rónyai additive or multiplicative representation precisely when $ab(ae-bc)=0$. This algebraic characterization is unconditional in Lean. Every fixed rational quadratic whose homogeneous quadratic part has rank one also admits same-set compression. Clearing denominators and applying an invertible affine change to the output reduces that corollary to the integral square-plus-linear theorem, with the same external field input. [Classification and rational corollary, §3.6](./manuscripts/urop.tex#L528) · [Exceptional classification](../lean/SplitRigidity/UROPSpecial.lean#L87) · [Rational compression](../lean/SplitRigidity/UROPRankOne.lean#L69)

### Counting the complete image

If $r(t)$ counts ordered pairs in $A^2$ of output $t$, then $|P(A,A)|=\sum_{(a,b)\in A^2}1/r(P(a,b))$. Cauchy–Schwarz gives $|A|^4\le|P(A,A)|\sum_t r(t)^2$. For a growing sequence with $n=|A|\le e^{Bd}$ and $|P(A,A)|/n^2\le e^{-\gamma d}$, one obtains the exponent $2-\gamma/B$. With $o(d)$ logarithmic errors, every strict saving below $\gamma/B$ follows eventually. The linked Lean rate lemma proves the exact exponential version. [Counting and rate, §2.3](./manuscripts/urop.tex#L337) · [Energy, Appendix B.4](./manuscripts/urop.tex#L851) · [Fiber identities](../lean/SplitRigidity/Counting.lean#L11) · [Exact rate conversion](../lean/SplitRigidity/Transfer.lean#L14)

### Full-rank quadratics and the shift-transfer implication

A nondegenerate binary quadratic over an odd finite field represents every element. A nonzero rank-one quadratic represents $(q+1)/2$ values. In characteristic zero the quadratic norm and trace coordinates explain the unequal input shifts that arise on completing a full-rank form. For $P_0=Q+x$, specifically, $P_0(x,y)=Q(x+2/3,y-1/3)-1/3$. If growing real sets $C$ of size $N$ satisfy $|Q(C,C)|\le K N^{2-c}$ and $|C-C|\le D N^{1+\eta}$ for fixed $K,D>0$, $0<c\le1$ and $0\le\eta<c/2$, they give a same-set power saving for $P_0$ for every $0<\varepsilon<(c-2\eta)/(1-\eta)$. The transfer is proved. A growing family meeting both premises remains open. [Overlap argument, §4.1](./manuscripts/urop.tex#L579) · [Norm completion, Appendix C.1](./manuscripts/urop.tex#L865) · [Residue counts](../lean/SplitRigidity/UROPResidueForms.lean#L25) · [Norm and trace](../lean/SplitRigidity/UROPNormTrace.lean#L53) · [Transfer theorem](../lean/SplitRigidity/UROPTransferFamily.lean#L9)

### Population bounds in mixed-signature fields

Start with a totally real field $F$ of degree $d$ and root discriminant at most $D_0$. For the real root of $s^3+s+1=0$, take $L=F(s)$ and $E=L(\omega)$, where $\omega$ is a primitive cube root of unity. The signatures are $(d,d)$ and $(0,3d)$ and root discriminants are at most $`D_*=31^{1/3}D_0`$ and $`D_E=\sqrt3 D_*`$, respectively. The algebraic integers $C$ in the conjugate window of radius $`T\ge2\sqrt{D_*}`$ satisfy

```math
\left(\frac{\pi T^3}{2D_*^{3/2}}\right)^d\le |C|\le(2T+1)^{3d}.
```

In the order $\mathcal O_L[\omega]$ every norm-one unit returning a nonzero input pair has total absolute log size at most $dH$, $H=\tfrac12\log(48T^6)$. Put $B=2\sqrt{D_E}$, $J=64B^{12}(2B^2+1)^3$, and $K=27\cdot6\mathrm e J\log B$. At $T=\max(2\sqrt{D_*},e^{2K/3})$ the candidate inventory has size at least $w(dH)^d/(d!K^d)\ge w(H/K)^d\ge2^d$, with $w$ the torsion-kernel size. The concrete layer theorem and factorial count are formalized. The growing-tower version invokes the cited field-supply theorem. The orbit identity below counts actual returns. [Construction, §4.2](./manuscripts/urop.tex#L617) · [Constants and log lattice, Appendix C.2](./manuscripts/urop.tex#L877) · [Concrete fields and growing supply](../lean/SplitRigidity/UROPMixedTower.lean#L47) · [Exact torsion count](../lean/SplitRigidity/UROPMixedFieldPopulation.lean#L59)

### Counting actual unit returns

On nonzero $z=x-\omega y$ in the same order $\mathcal R=\mathcal O_L[\omega]$, the principal ideal $z\mathcal R$ together with the exact relative norm determines the orbit under norm-one order units. If $T(p)$ counts distinct returning targets for $`p\in C^2\setminus\{0\}`$, then $\sum_p 1/T(p)=o$, the number of occupied nonzero orbits. Hence $|Q(\iota C,\iota C)|\le1+o$ for a real embedding $\iota$. The signs give at least two returns per nonzero source. A fixed exponential saving in $o/(|C|^2-1)$ along this tower implies compression. Such an occupied-orbit bound remains open. [Orbit proof, §4.2](./manuscripts/urop.tex#L650) · [Return cutoff, Appendix C.2](./manuscripts/urop.tex#L889) · [Real image identity](../lean/SplitRigidity/UROPRealReturns.lean#L12) · [Two signs](../lean/SplitRigidity/UROPReturnConsequences.lean#L16) · [Conditional implication](../lean/SplitRigidity/UROPReturnConsequences.lean#L150)

### A quadratic-order lower bound for the cyclotomic family

For the report's fixed three-block cyclotomic construction at depth $r$, let $q=7^r$ and $n=|A_r|$. The core $B_r$ has $8q^2$ elements and $16q^2+1\le n\le24q^2-7$. For some fixed integer $M\ge1$ and all sufficiently large $r$, at least $32q^4$ ordered core sources have full fibers of size at most $M$, counting targets in all three blocks. Consequently $|Q(A_r,A_r)|\ge32q^4/M\ge n^2/(18M)$. The proof uses 49 branch labels, a rank certificate on 1,344 ordered label pairs, elimination on all target branches and a bound on exceptional parents. This rules out a fixed saving on this explicit family. [Family and full-fiber proof, Appendix C.3](./manuscripts/urop.tex#L947) · [Input counts](../lean/SplitRigidity/BalancedInputCounts.lean) · [Rank certificate](../lean/SplitRigidity/UROPBalancedRank.lean#L209) · [Assembled obstruction](../lean/SplitRigidity/BalancedObstruction.lean#L54)

### The local quartic image and the cost of packing an interval

For $P_4=(x+2y)^4+3x-y$, take the local ring with residue field $\mathbb F_7$ and $7\mathcal O=\mathfrak p^3$. In $\mathcal O/\mathfrak p^{3m}$, use the entire inverse image of a single residue $3$, $5$ or $6$ in both slots. There are four outputs at $m=1$ and $22\cdot7^{3m-4}$ at $m\ge2$. The output density divided by the square of the input density is $4/7$ and $22/49$, respectively. In the report's global real-window test the full-interval width satisfies $W\ge81X^4$. The resulting packing rate is negative for $m\ge2$. This disproves that sufficient interval estimate on the stated construction. The actual real quartic image remains unresolved. [Local theorem and rate, §4.3](./manuscripts/urop.tex#L661) · [Digit and packing proofs, Appendix C.4](./manuscripts/urop.tex#L1047) · [Exact local counts](../lean/SplitRigidity/UROPQuartic.lean#L303) · [Interval certificate](../lean/SplitRigidity/UROPQuartic.lean#L425)

### Transferring quadratic inputs to the minus cubic

Let $P_-=(x-y)^3-3(x+y)$. Take precisely the report's quadratic witness $A=Q_0^{-1}\iota B_F(Q_0/8)$, where $Q_0$ is the product of $t$ distinct completely split primes and $F$ is a totally real layer of degree $d$ and root discriminant bounded by $D$. Growth follows when $Q_0/8>\sqrt D$. If all selected primes are $5\bmod12$, $P_-$ is injective on $A^2$. If all are $1\bmod12$, put $\rho=\prod_{p\mid Q_0}(p+1)/(2p)$. Under the quadratic certificate $D\rho(164+64/Q_0)<1$, one has $\delta=\tfrac12\log Q_0-t\log4-\log(32\sqrt D)>0$ and $|P_-(A,A)|\ge |A|^2/(1+e^{-\delta d})$. The second case counts singular as well as nonsingular difference pairs. [Both regimes, §4.4](./manuscripts/urop.tex#L690) · [Energy and constants, Appendix C.5](./manuscripts/urop.tex#L1077) · [Injectivity](../lean/SplitRigidity/UROPCubicTransfer.lean#L169) · [Complementary primes](../lean/SplitRigidity/UROPCubicComplement.lean#L84)

### One rich fiber with almost all outputs distinct

For every integer $N\ge1$ there is a $2N$-element real set on which exactly $N$ ordered pairs take the value $-12$ under $P_-$. Every other ordered pair has its own value. The image has exactly $4N^2-N+1$ elements. Finite avoidance in the two polynomial vertex families enforces all the other inequalities. [Example, §4.4](./manuscripts/urop.tex#L705) · [Avoidance proof, Appendix C.5](./manuscripts/urop.tex#L1094) · [Real-set theorem](../lean/SplitRigidity/UROPRichCubic.lean#L220)

### A quadratic-order lower bound for fixed-prime digit sets

Fix a nonempty finite set of primes $S$ and $\alpha>0$. For every sufficiently large $S$-smooth $N$ and every $`D\subseteq\{0,\ldots,N-1\}`$ with $|D|\ge N^\alpha$, the real input $A=D/N$ satisfies $|P_+(A,A)|\ge\eta|A|^2$, where $P_+=(x-y)^3+x+y$. For $s=|S|$, $L=3^s(1+2\prod_{p\in S}p)$ and integer $T\ge1$ with $(1-1/(2s))^T<\alpha$, one may take $\eta=1/[2L(2s)^{2T}]$. Clearing the denominator gives $(u-v)^3+N^2(u+v)$. The proof uses a cube congruence to bound individual fibers and descends to a large digit class when too many differences are divisible by a fixed prime. Lean checks the resulting lower bound. [Statement, §4.4](./manuscripts/urop.tex#L707) · [Reconstructed proof, Appendix C.5](./manuscripts/urop.tex#L1096) · [Quantitative and eventual versions](../lean/SplitRigidity/DigitalCertificate.lean#L86)

### Adaptive radicals and the open signed-root estimate

Start at $`A_0=\{-1,1\}`$. For $M=\max_{a\in A}|a|$, choose the least one-step minimizer among the legal collision candidates and $M+1$, and take both signs of $\sqrt{(C+a)/(C-M)}$. This finite rule gives $n_k=|A_k|=2^{k+1}$. The first chosen $C=5/3$ gives $`A_1=\{-2,-1,1,2\}`$ with five outputs. The report records the next three parameters $5/2,4,3$ and image counts $17,68,269$ as finite computations. Lean additionally verifies the first choice and its actual image.

Write $s_k=|Q(A_k,A_k)|$. The open signed-root estimate requires at every sufficiently large actual level one legal $C$ and a common square class for all but at most $H\sqrt{n_k}$ indices. For the signed roots of that class the scaled quadratic image must have size at most $(15/4)s_k+Hn_k^{3/2}$, with fixed $H$. This gives $s_{k+1}\le(15/4)s_k+4Hn_k^{3/2}$ and a power saving for every $0<\varepsilon<\log_2(16/15)$. The Lean implication applies to real parameters and therefore covers the stated parameters in $\mathbb Q(A_k)$. For the four specified parameters, a separate exact calculation verifies the five finite image sizes by disjoint rational intervals and explicit identities for coincident outputs. For the later choices, the report cites the original computation of minimality. Verifying the uniform premise along the actual sequence remains open. [Finite calculation and reproduction](../examples/radical-fixed-table/README.md) · [Sequence and examples, §4.5](./manuscripts/urop.tex#L714) · [Selection and sufficient condition, Appendix C.6](./manuscripts/urop.tex#L1112) · [Selection theorem](../lean/SplitRigidity/RadicalSelection.lean#L95) · [First level](../lean/SplitRigidity/RadicalFirstLevel.lean#L55) · [Conditional saving](../lean/SplitRigidity/RadicalLevels.lean#L72)

### External theorem on planar unit distances

OpenAI, *Planar Point Sets with Many Unit Distances*, Theorem 1.1, gives a fixed $\delta>0$ and arbitrarily large $n$ for which an $n$-point planar set determines at least $n^{1+\delta}$ unordered unit-distance pairs. The report traces the supply of norm-one directions and their realization in a common translated window. The cited Proposition 3.8(P1–P4) supplies the totally real fields and completely split primes used in the square-plus-linear construction. The release formalizes the latter premise as a proposition and proves downstream deductions from it. The external unit-distance theorem and the field-supply theorem have no end-to-end Lean proofs here. [Unit-distance problem](./manuscripts/urop.tex#L83) · [External theorem](./manuscripts/urop.tex#L108) · [Construction, §2.1](./manuscripts/urop.tex#L226) · [Arithmetic, Appendix B.1–B.2](./manuscripts/urop.tex#L808) · [Formal field-supply premise](../lean/SplitRigidity/UROPTheorem.lean#L23)

### External theorem on simultaneous sum and product growth

Bloom, Sawin, Schildkraut and Zhelezov, *The sum-product conjecture is false for real numbers*, Theorem 1.1, construct arbitrarily large finite $A\subset\mathbb R$ with $\max(|A+A|,|AA|)\le|A|^{2-c}$ for a fixed $c>0$. The report explains how a bounded-root-discriminant tower, algebraic-integer windows and units control both images. The release formalizes supporting lattice-counting arguments. The simultaneous sum–product theorem remains an attributed external result. [Statement](./manuscripts/urop.tex#L132) · [Construction, §2.2](./manuscripts/urop.tex#L281) · [Lattice estimates, Appendix B.3](./manuscripts/urop.tex#L829) · [Formal lattice averaging](../lean/SplitRigidity/UROPLattice.lean#L13)

### Four open real same-set problems

For each of $(x-y)^3+x+y$, $(x+2y)^4+3x-y$, $x^2+xy+y^2$ and $(x-y)^3-3(x+y)$, the existence of a fixed positive saving on arbitrarily large real same-set inputs remains open. The separate full-rank benchmark $x^2+xy+y^2+x$ would follow from the proved shift-transfer implication if a growing family met its two input hypotheses. The cubic and cyclotomic image lower bounds concern specified families of real inputs. The split-quadratic inequality concerns congruence restrictions. [Report conclusion, §4.6](./manuscripts/urop.tex#L738) · [Return to real images, finite-ring paper §9](./manuscripts/split-quadratic.tex#L838)
