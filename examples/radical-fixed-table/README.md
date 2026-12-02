# Exact image sizes on the prescribed radical chain

Take $Q(x,y)=x^2+xy+y^2$, $`A_0=\{-1,1\}`$ and, in order, $C=5/3,5/2,4,3$. With $M=\max_{a\in A}|a|$, each step forms $`\{\pm\sqrt{(C+a)/(C-M)}:a\in A\}`$. The [checker](check.py) gives all five image sizes in the table of UROP §4.5. The [output](table.json) records the separation margins and every group of coincident labels. This certificate concerns these fixed choices. Determining whether any of them minimizes the next image is a separate assertion.

| Level | Input size | Signed labels | Distinct values | Nonsingleton groups |
|---:|---:|---:|---:|---|
| 0 | 2 | 2 | 2 | none |
| 1 | 4 | 6 | 5 | one pair |
| 2 | 8 | 20 | 17 | three pairs |
| 3 | 16 | 72 | 68 | four pairs |
| 4 | 32 | 272 | 269 | one group of four |

## Lower bound by disjoint rational intervals

Write $X_0<\cdots<X_{m-1}$ for the positive magnitudes at a level. Symmetry in the variables and invariance under simultaneous sign change imply that the complete image consists of the $m(m+1)$ labels $X_i^2+X_j^2+eX_iX_j$, $i\le j$ and $e=\pm1$. Each label occurs on an actual ordered pair. The five levels require 372 label evaluations in total. The checker constructs the magnitudes recursively in parent order and verifies strict positivity, positive normalization denominator and strict separation of consecutive magnitudes.

All interval endpoints are integers divided by $D=2^{64}$. Multiplication rounds the minimum of the four endpoint products down and the maximum up. The reciprocal of $[a/D,b/D]$ for $a>0$ uses integer endpoints $\lfloor D^2/b\rfloor,\lceil D^2/a\rceil$. Square root uses $\lfloor\sqrt{Da}\rfloor,\lceil\sqrt{Db}\rceil$ by integer square root and a square test. Induction on the expressions proves containment, including for the input $5/3$. For each level the checker sorts all output intervals and merges overlapping closed intervals. Distinct resulting components contain distinct real outputs. At level four the smallest gap between components exceeds $847043525978034/D$. Different labels in the same component require a separate equality proof.

## Upper bound by exact identities

At level zero the labels are 1 and 3. At level one the magnitudes are $1,2$, and $Q(1,1)=Q(1,-2)=3$.

At level two the magnitudes are $1,\sqrt3,\sqrt7,3$. Three disjoint identifications follow by expansion:

- $Q(1,1)=Q(\sqrt3,-\sqrt3)=3$.
- $Q(\sqrt3,\sqrt3)=Q(3,-3)=9$.
- $Q(\sqrt7,-\sqrt7)=Q(1,-3)=7$.

At level three put $u=\sqrt{4-\sqrt3}$, $v=\sqrt{4+\sqrt3}$, $r=\sqrt{4-\sqrt7}$ and $s=\sqrt{4+\sqrt7}$. The positive magnitudes, in increasing order, are $1,r,u,\sqrt3,\sqrt5,v,s,\sqrt7$. The four disjoint identifications are

- $Q(1,1)=Q(\sqrt3,-\sqrt3)=3$.
- $Q(u,-u)=Q(1,-\sqrt3)=4-\sqrt3$.
- $Q(v,-v)=Q(1,\sqrt3)=4+\sqrt3$.
- $Q(\sqrt5,-\sqrt5)=Q(r,-s)=5$, since $r^2+s^2=8$ and $rs=\sqrt{16-7}=3$.

At level four let $a,b$ be parents and $e=\pm1$. Multiplying the signed label by the positive common denominator $3-\sqrt7$ gives

```math
V(a,b,e)=6+a+b+e\sqrt{(3+a)(3+b)}.
```

Four distinct labels have $V=4$:

```math
V(-\sqrt5,-1,+1)=V(-\sqrt5,\sqrt5,-1)
=V(-1,\sqrt5,-1)=V(1,1,-1)=4.
```

Indeed $\sqrt{6-2\sqrt5}=\sqrt5-1$, $\sqrt{9-5}=2$ and $\sqrt{6+2\sqrt5}=\sqrt5+1$, by squaring positive quantities. The fourth identity gives $8-4=4$. The common normalized output is $4/(3-\sqrt7)=6+2\sqrt7$. These four labels reduce the upper bound by three.

At every level the checker compares these identified label groups with the full list of nonsingleton interval components. The upper bound from the identities equals the separated-component lower bound. The exact repetitions also appear in the project sources *TFQ Direct Construction and Adaptive Radical Report* §B.2 and *ARDC Exact Continuation and Fiber Transfer Report*, “All nontrivial components at $C_3=3$.” The separation calculation here uses only the four prescribed rational parameters.

## Reproduce

Run from this directory with standard Python 3.10 or later. The recorded computation used Python 3.12.7 and exited zero.

```sh
python3 -B check.py | cmp - table.json
```

The SHA-256 of the checker is `a42b2d2fd6b240a997a86dcbb65b84a03f9700287963df8d8887ffc01f0092da`. The SHA-256 of the recorded output is `1d9aa07bf676df3bede35287f2442d2c05eb7f54d26c10bd02b5a533cd676c5c`.
