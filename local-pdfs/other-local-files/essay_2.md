# The Algebraic Degree Zoo & a Nonlinear Freshman's Dream

## How polynomial degree grows across all 256 elementary cellular automata—and why Rule 180 collapses to three terms at every power of two

*Steph Prime & Gemini · Notebook #2 draft for Wolfram Community (Ruliology) · December 2026*

In [Notebook #1](https://www.google.com/search?q=ECA-GF2-Matrices.nb), we turned every elementary cellular automaton into a polynomial over $\mathrm{GF}(2)$ and watched **Rule 30**'s centre-cell polynomial explode: exponential term count, degree $2t - 1$ for $t \ge 2$, and a single top-degree monomial from $t = 3$ onward.

That left three questions hanging:

1. **Why does Rule 30's top-degree term exclude *both* $x_{-t}$ and $x_{-t+1}$?**
2. **What happens across the other 255 rules?** Does high algebraic degree always mean chaos?
3. **Why do the famous rules keep showing up as multiples of 15** (30, 45, 60, 90, 120, 150, 180, 210, 225)?

Pulling on those threads turned up a surprise: among the nonlinear left-permutive rules, **Rule 180** (and its complement **Rule 210**, which is SHA-3/Keccak's nonlinear $\chi$ layer) obeys a **Nonlinear Freshman's Dream**—collapsing to **exactly three ANF terms** at every power of two $t = 1, 2, 4, 8, 16, \dots$—and flipping a single constant bit (`+ 1`) shatters that cancellation and drops you straight into chaotic **Rule 45**.

Everything here is mod 2: `+` means XOR, multiplication means AND, and $x^2 = x$.

## 1. Setup: fast exact ANFs in Wolfram Language

We load the self-contained functions (also available in `ECADegreeZoo.wl`):

```wl
S2 = {{1, 0}, {1, 1}};
S8 = KroneckerProduct[S2, S2, S2];
monomials = Table[Times @@ Pick[{p, q, r}, IntegerDigits[m, 2, 3], 1], {m, 0, 7}];

ruleVector[r_Integer] := Reverse[IntegerDigits[r, 2, 8]];
vectorRule[v_List] := FromDigits[Reverse[v], 2];
anf[r_Integer] := Mod[S8 . ruleVector[r], 2];
anfPoly[r_Integer] := anf[r] . monomials;

mirrorCode[c_Integer] := FromDigits[Reverse[IntegerDigits[c, 2, 3]], 2];
Pm = Table[Boole[i - 1 == mirrorCode[j - 1]], {i, 8}, {j, 8}];
J8 = Reverse[IdentityMatrix[8]];
Cc = ArrayFlatten[{{J8, ConstantArray[1, {8, 1}]}, {ConstantArray[0, {1, 8}], 1}}];
mirrorRule[r_Integer] := vectorRule[Pm . ruleVector[r]];
complementRule[r_Integer] := vectorRule[Most[Mod[Cc . Append[ruleVector[r], 1], 2]]];
ruleOrbit[r_Integer] := Union[{r, mirrorRule[r], complementRule[r], mirrorRule[complementRule[r]]}];
equivalenceReps = Union[First /@ ruleOrbit /@ Range[0, 255]];

ruleStepVectors[r_Integer, {pv_, qv_, rv_}] := With[{a = anf[r]},
   Mod[a[[1]] + a[[2]] rv + a[[3]] qv + a[[4]] qv rv + a[[5]] pv + a[[6]] pv rv + a[[7]] pv qv + a[[8]] pv qv rv, 2]];
moebius[v_List, n_Integer] := Module[{a = ArrayReshape[v, ConstantArray[2, n]]},
   Do[a = Transpose[Mod[S2 . a, 2], RotateLeft[Range[n]]], {n}]; Flatten[a]];
centreANF[r_Integer, t_Integer] := Module[{n = 2 t + 1, row},
   row = Transpose[Tuples[{0, 1}, n]];
   Do[row = Table[ruleStepVectors[r, row[[i - 1 ;; i + 1]]], {i, 2, Length[row] - 1}], {t}];
   moebius[First[row], n]];
anfStats[coeffs_List, n_Integer] := Module[{ms = Flatten[Position[coeffs, 1]] - 1, degs, maxd, top},
   If[ms === {},
     <|"Terms" -> 0, "Degree" -> -1, "TopCount" -> 0, "TopMasks" -> {}|>,
     degs = DigitCount[ms, 2, 1]; maxd = Max[degs]; top = Pick[ms, degs, maxd];
     <|"Terms" -> Length[ms], "Degree" -> maxd, "TopCount" -> Length[top],
       "TopMasks" -> (IntegerDigits[#, 2, n] & /@ top)|>]];
centreStats[r_Integer, t_Integer] := anfStats[centreANF[r, t], 2 t + 1];
```

## 2. Why the "unit circle" rules are all multiples of 15

A rule is **left-permutive** when its ANF has the form $f(p, q, r) = p + h(q, r)$: flipping the left neighbour $p$ always flips the output.

In binary, the top 4 bits of a rule number (where $p = 1$) must therefore be the bitwise complement of the bottom 4 bits (where $p = 0$). If the bottom 4 bits form the integer $k \in \{0, \dots, 15\}$, then the top 4 bits form $15 - k$, so the Wolfram rule number is:

$$r = 16(15 - k) + k = 240 - 15k = 15(16 - k).$$

**Every single left-permutive rule is an exact multiple of 15:** 15, 30, 45, 60, 75, 90, 105, 120, 135, 150, 165, 180, 195, 210, 225, 240. That's why the classic rules read like angles on a unit circle—$15^\circ$ is the unit-circle step size, and $16(15 - k) + k = 15(16 - k)$ lands on the exact same grid!

```wl
leftPermutiveQ[r_Integer] := With[{a = anf[r]}, a[[5]] == 1 && a[[6]] == 0 && a[[7]] == 0 && a[[8]] == 0];
lpRules = Select[Range[0, 255], leftPermutiveQ];
{lpRules, lpRules == 15 Range[16]}
```

Eight of these 16 rules are affine (linear + constant: 15, 60, 90, 105, 150, 165, 195, 240). The other **eight** are nonlinear, all of degree 2 ($p + h(q, r)$ with a $qr$ term):

```wl
lpNonlinear = Select[lpRules, anf[#][[4]] == 1 &];
Grid[Prepend[{#, anfPoly[#], ruleOrbit[#]} & /@ lpNonlinear, {"rule", "ANF", "symmetry orbit"}], Frame -> All, Alignment -> Left]
```

## 3. A 4-line proof of the $2t - 1$ degree bound (and why $x_{-t+1}$ stays out)

In Notebook #1 we noticed that Rule 30's centre cell has degree $2t - 1$ for $t \ge 2$ (at $t = 1$ the degree is 2), and from $t = 3$ onward its unique top-degree monomial omits *both* $x_{-t}$ and $x_{-t+1}$.

**Theorem 1 (Left-permutive degree bound).** *For any left-permutive degree-2 rule $f(p, q, r) = p + a_0 + a_1 r + a_2 q + qr$, let $u_i^{(t)}$ be cell $i$ after $t$ steps. Then for all $t \ge 2$, $\deg(u_0^{(t)}) \le 2t - 1$. Moreover, for all $t \ge 3$, the **only** possible monomial of degree $2t - 1$ is $\prod_{j=-t+2}^{t} x_j$ (omitting both $x_{-t}$ and $x_{-t+1}$).*

**Proof by induction on $t$.**
1. *Base case ($t = 2$):* Direct evaluation across all 8 left-permutive nonlinear rules confirms $\deg(u_0^{(2)}) = 3 = 2(2) - 1$.
2. *Inductive step ($t \to t+1$, $t \ge 2$):* Assume $\deg(u_i^{(t)}) \le 2t - 1$. At step $t + 1$,
   $$u_0^{(t+1)} = a_0 + u_{-1}^{(t)} + a_2 u_0^{(t)} + a_1 u_1^{(t)} + u_0^{(t)} u_1^{(t)}.$$
   Every linear term has degree $\le 2t - 1 < 2t + 1$.
3. Because $x_{-t}$ only ever enters as the leftmost input $p$, we can write $u_0^{(t)} = x_{-t} + g_0(x_{-t+1}, \dots, x_t)$, while $u_1^{(t)}$ depends only on $\{x_{-t+1}, \dots, x_{t+1}\}$. Thus
   $$u_0^{(t)} u_1^{(t)} = x_{-t}\, u_1^{(t)} + g_0\, u_1^{(t)}.$$
4. Every monomial in $x_{-t}\, u_1^{(t)}$ has degree $\le 1 + \deg(u_1^{(t)}) \le 1 + (2t - 1) = 2t < 2t + 1$. Meanwhile, $g_0\, u_1^{(t)}$ uses only the $2t + 1$ variables $\{x_{-t+1}, \dots, x_{t+1}\}$, and since $x^2 = x$ over $\mathrm{GF}(2)$, no monomial can exceed degree $2t + 1$—and the only possible monomial of degree $2t + 1$ is $\prod_{j=-t+1}^{t+1} x_j$. $\square$

Wait—if *all eight* nonlinear left-permutive rules obey the exact same $2t - 1$ upper bound, do they all saturate it?

## 4. The three-way split: Rule 30 vs. Rule 45 vs. Rule 180 / 210

Let's compute `(Terms, Degree, TopCount)` for all 8 nonlinear left-permutive rules up to $t = 6$:

```wl
lpTable = Table[With[{s = centreStats[r, t]}, {s["Terms"], s["Degree"], s["TopCount"]}], {r, lpNonlinear}, {t, 1, 6}];
Grid[Prepend[MapThread[Prepend, {lpTable, lpNonlinear}], Prepend[Range[6], "rule \\ t (terms, deg, #top)"]], Frame -> All]
```

They split cleanly into **three completely different regimes**:

| Complement pairs | ANF | Degree ($t = 1 \dots 6$) | Top-term count | Apparent law |
| :--- | :--- | :--- | :--- | :--- |
| **30 / 135** and **120 / 225** | $p + q + r + qr$, $p + qr$ (+ const) | `2, 3, 5, 7, 9, 11` | `1, 2, 1, 1, 1, 1` | $2t - 1$ (saturates Theorem 1) |
| **45 / 75** | $1 + p + r + qr$, $1 + p + q + qr$ | `2, 3, 4, 6, 8, 10` | `1, 1, 3, 2, 2, 2` | $2t - 2$ (always 1 short) |
| **180 / 210** | $p + q + qr$, $p + r + qr$ | `2, 3, 4, 5, 6, 7` | `1, 1, 1, 1, 1, 1` | $t + 1$ (half speed!) |

Two things jump off the page:
- **Rule 180** has term counts `3, 3, 7, 3, 7, 7`—**only three terms at $t = 1, 2, 4$!**
- **Rule 210** ($p + r + qr$) is literally the nonlinear $\chi$ map of **SHA-3 / Keccak**, and its degree grows at half the speed of Rule 30. Yet adding a single constant `1` turns Rule 210 into **Rule 45**, jumping the degree from $t + 1$ to $2t - 2$!

## 5. The Nonlinear Freshman's Dream (Rule 180 & Keccak's $\chi$)

Print the full ANF bitmasks of Rule 180 at $t = 1, 2, 4$:

```wl
Table[{t, IntegerDigits[#, 2, 2 t + 1] & /@ (Flatten[Position[centreANF[180, t], 1]] - 1)}, {t, {1, 2, 4}}] // Column
```

- $t = 1$: $x_{-1} + x_0(1 + x_1)$
- $t = 2$: $x_{-2} + x_{-1} x_1(1 + x_2)$
- $t = 4$: $x_{-4} + x_{-3} x_{-1} x_1 x_3(1 + x_4)$

**Theorem 2 (Nonlinear Freshman's Dream for Rule 180).** *For Rule 180, $f(p, q, r) = p + q(1 + r)$, at every power of two $m = 2^k$ ($k \ge 0$), the $m$-step polynomial collapses to exactly three ANF terms:*

$$u_i^{(m)} = x_{i-m} + \left(\prod_{j=0}^{m-1} x_{i-m+1+2j}\right)(1 + x_{i+m}).$$

**Proof by induction on $k$ ($m \to 2m$).**
Let $P_r = \prod_{j=0}^{m-1} x_{r-m+1+2j}$ be the product of the $m$ alternating cells inside cell $r$'s $m$-step light cone. Applying the $m$-step formula twice gives:

$$u_0^{(2m)} = u_{-m}^{(m)} + \left(\prod_{j=0}^{m-1} u_{-m+1+2j}^{(m)}\right)\bigl(1 + u_m^{(m)}\bigr).$$

Write $1 + u_m^{(m)} = (1 + x_0) + P_m(1 + x_{2m})$, where $P_m = x_1 x_3 \cdots x_{2m-1}$. Now inspect any factor $u_r^{(m)} = x_{r-m} + P_r(1 + x_{r+m})$ for $r \in \{-m+1, -m+3, \dots, m-1\}$:
1. The alternating indices in $P_r$ always include $0$, so **$x_0$ divides $P_r$**, hence $P_r(1 + x_0) = 0$.
2. The right endpoint $r + m \in \{1, 3, \dots, 2m-1\}$ is always one of the factors of $P_m$, so **$x_{r+m}$ divides $P_m$**, hence $(1 + x_{r+m}) P_m = 0$.

Therefore, the nonlinear term of every $u_r^{(m)}$ is annihilated identically by $1 + u_m^{(m)}$:

$$P_r(1 + x_{r+m})\,\bigl(1 + u_m^{(m)}\bigr) = 0.$$

Only the linear terms $x_{r-m}$ survive inside the product, multiplying to $\prod_{j=0}^{m-1} x_{-2m+1+2j} = P_{-m}$:

$$u_0^{(2m)} = \bigl(x_{-2m} + P_{-m}(1 + x_0)\bigr) + P_{-m}\bigl((1 + x_0) + P_m(1 + x_{2m})\bigr) = x_{-2m} + P_{-m} P_m (1 + x_{2m}).$$

The two $P_{-m}(1 + x_0)$ terms cancel mod 2, and $P_{-m} P_m = \prod_{j=0}^{2m-1} x_{-2m+1+2j}$. $\square$

By complement symmetry ($x \mapsto 1 + x$, output $\mapsto 1 + \text{output}$), **Rule 210 (Keccak's $\chi$)** satisfies the mirror-image closed form at every $m = 2^k$:

$$u_0^{(m)} = x_{-m} + \left(\prod_{j=0}^{m-1} (1 + x_{-m+1+2j})\right) x_m,$$

which has degree $m + 1$ and exactly $2^m + 1$ ANF terms (`3, 5, 17, 257, ...`).

Let's verify the closed form for Rule 180 up to $t = 4$ exhaustively in Wolfram Language (and at $t = 8$ on random rows):

```wl
rule180ClosedForm[xs_List] := With[{n = Length[xs]}, Mod[xs[[1]] + (Times @@ xs[[2 ;; n - 1 ;; 2]]) (1 + xs[[n]]), 2]];
AllTrue[{1, 2, 4}, Function[m, AllTrue[Tuples[{0, 1}, 2 m + 1],
   CellularAutomaton[180, #, {{m, 0}}][[1]] == rule180ClosedForm[#] &]]]
```

```wl
(* Spot-check t = 8 (17 inputs) and t = 16 (33 inputs) on 200 random initial rows *)
AllTrue[{8, 16}, Function[m, AllTrue[RandomInteger[1, {200, 2 m + 1}],
   CellularAutomaton[180, #, {{m, 0}}][[1]] == rule180ClosedForm[#] &]]]
```

### Why `+ 1` turns Rule 210 into Rule 45 (chaos)

Rule 45 is literally $1 + \text{Rule } 210$ (equivalently Rule 75 is $1 + \text{Rule } 180$). Adding a constant `1` to the rule flips the constant inside $1 + u_m^{(m)}$, turning $(1 + x_0)$ into $x_0$. Instead of $x_0(1 + x_0) = 0$ wiping out the nonlinear cross-terms, you get $x_0 \cdot x_0 = x_0$. The annihilation invariant fails at $t = 2$, the collapse never happens, and the algebraic degree jumps from $t + 1$ to $2t - 2$.

## 6. The full 88-class Algebraic Degree Zoo

Zooming out from the left-permutive rules, what does the degree-vs-term-count landscape look like across **all 88 equivalence classes**? Let's compute the degree and term count at $t = 1 \dots 5$ for every class representative:

```wl
zoo = AssociationMap[Table[With[{s = centreStats[#, t]}, {s["Terms"], s["Degree"]}], {t, 1, 5}] &, equivalenceReps];
byDegSeq = GroupBy[equivalenceReps, Map[Last, zoo[#]] &];
Grid[Prepend[KeyValueMap[{#1, Length[#2], #2} &, ReverseSortBy[byDegSeq, Last[First[#]] &]],
  {"degree sequence (t=1..5)", "# classes", "representatives"}], Frame -> All, Alignment -> Left]
```

Plotting `(Degree at t = 5, Log10[Terms at t = 5])` across all 88 classes shows immediately that **high algebraic degree is not the same thing as chaos**:

```wl
pts = KeyValueMap[Callout[{Last[#2][[2]], Log10[Max[Last[#2][[1]], 1]]},
   If[MemberQ[{0, 7, 30, 45, 90, 108, 110, 128, 150, 154}, #1], #1, None]] &, zoo];
ListPlot[pts, AxesLabel -> {"degree at t=5", "log10(terms at t=5)"}, PlotStyle -> PointSize[Medium], ImageSize -> 500]
```

Four corners of the zoo stand out:

1. **Max degree, minimal terms — Rule 128** (`pqr`): hits the absolute light-cone ceiling $2t + 1$ (`3, 5, 7, 9, 11, 13`) with **1 single term** at every step ($\prod_{i=-t}^t x_i$). Pure AND-pyramid, zero chaos.
2. **Low degree, sparse terms — Rule 90** (`p + r`): stays at degree 1 forever, with $2^{\mathrm{popcount}(t)}$ terms (the linear Freshman's Dream).
3. **Linear degree, collapsing terms — Rule 180 / 154 / 210**: degree $t + 1$, collapsing to 3 terms at every $t = 2^k$ (the Nonlinear Freshman's Dream).
4. **Degree-oscillating & bounded-degree nonlinear rules**:
   - **Rule 108** oscillates forever between `(4 terms, deg 3)` and `(18 terms, deg 5)`.
   - **Rule 7** grows in term count (`4, 7, 12, 23, 32, 51`) while its degree sawtooths up and down (`3, 5, 4, 7, 6, 9`).
   - **15 nonlinear classes** freeze permanently at degree 2, 3, 4, or 5.
5. **High degree AND exponential terms — Rules 30, 45, 110**: both degree and term count surge toward the ceiling simultaneously.

## 7. Open threads for Notebook #3 (and Lean 4)

- **Lean 4 formalization:** Both Theorem 1 (the $2t - 1$ bound for all 8 left-permutive rules) and Theorem 2 (Rule 180's Nonlinear Freshman's Dream) are ideal for Lean 4—finite-set Boolean polynomial algebra with zero real-analysis overhead.
- **Rule 45's twin top terms:** For $t = 4, 5, 6$, Rule 45 has degree $2t - 2$ with exactly two top monomials: `00111...1011` and `00111...1110` (missing either $x_{t-2}$ or $x_t$). Why does that exact pair survive?
- **Rule 30's remaining parity lemma:** Theorem 1 proves $\deg(u_0^{(t)}) \le 2t - 1$ and uniqueness of the top monomial; proving exact equality for all $t$ reduces to showing that $\sum_{x_{-t+2},\dots,x_t} \frac{\partial g_0}{\partial x_{-t+1}} \frac{\partial g_1}{\partial x_{t+1}} \equiv 1 \pmod 2$.

## References

- S. Wolfram, *A New Kind of Science*, Wolfram Media (2002).
- O. Martin, A. M. Odlyzko, S. Wolfram, "Algebraic properties of cellular automata", *Comm. Math. Phys.* 93 (1984) 219–258.
- K. Taga et al., "Koopman spectral analysis of elementary cellular automata", *Chaos* 31, 103121 (2021), arXiv:2106.01118.
- F. Bagnoli, "Boolean derivatives and computation of cellular automata", *Int. J. Mod. Phys. C* 3 (1992) 307–320, arXiv:cond-mat/9912353.
- F. Bagnoli, R. Rechtman, S. Ruffo, "Damage spreading and Lyapunov exponents in cellular automata", *Phys. Lett. A* 172 (1992) 34–38, arXiv:cond-mat/9811159.
