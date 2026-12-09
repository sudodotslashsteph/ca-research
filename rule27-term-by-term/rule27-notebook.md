# Rule 27, term by term

## Counting the terms of one cell's polynomial

*Steph Prime · December 2026*

Gemini spotted a strange sequence while surveying the 256 elementary rules. Write one cell of Rule 27 as a polynomial over GF(2) in the starting bits, and count its terms after t steps: **1, 4, 9, 12, 25, 28, 57, 60, 121, …** The counts go up by 3, then by about double, then by 3 again.

This notebook computes those polynomials, finds the reason for the pattern, and draws it. The short version: **compare a cell with its right-hand neighbour two steps later.** The two almost always agree. They differ only on a pattern of `10` pairs that grows by one pair every two steps, and that pattern has a power of 2 as its number of terms.

Everything is mod 2: "+" means XOR and multiplication means AND. The proof is in [rule27.md](rule27.md) ([PDF](rule27.pdf)).

## 1. The rule as a polynomial

Rule 27 looks at left, centre and right cells *p*, *q*, *r*:

```wl
RulePlot[CellularAutomaton[27]]
```

Its algebraic normal form is 1 + *q* + *qr* + *pr*. Wolfram's `BooleanConvert` writes the leading 1 as a `Not`:

```wl
BooleanConvert[BooleanFunction[27, {p, q, r}], "ANF"]
```

Reading it off by cases is easier: if *r* = 0 the new cell is 1 + *q*, and if *r* = 1 it is 1 + *p*. The right neighbour chooses whether the cell copies its own complement or its left neighbour's.

```wl
f[p_, q_, r_] := Xor[True, q, q && r, p && r];
AllTrue[Tuples[{False, True}, 3], f @@ # === BooleanFunction[27, 3] @@ # &]
```

## 2. The centre cell after t steps

Start with independent bits *x*[-t], …, *x*[t], apply the rule t times, and keep the centre cell. `toPoly` turns Wolfram's ANF into an ordinary polynomial mod 2, so we can count terms and read the degree.

```wl
toPoly[e_] := PolynomialMod[e /. {Not -> (1 + # &), Xor -> Plus, And -> Times, True -> 1, False -> 0}, 2];
cell[t_, i_] := Module[{row = Table[x[j], {j, i - t, i + t}]},
  Do[row = Table[f @@ row[[k - 1 ;; k + 1]], {k, 2, Length[row] - 1}], {t}];
  toPoly[BooleanConvert[First[row], "ANF"]]];
cell[2, 0]
```

That is the 9-term polynomial at t = 2. Now the table for t = 0 to 9:

```wl
stats = Table[With[{c = cell[t, 0]}, {t, Length[MonomialList[c]], Exponent[c /. x[_] -> z, z]}], {t, 0, 9}];
Grid[Prepend[stats, {"t", "terms", "degree"}], Frame -> All]
```

The formulas from the proof are N(2m) = 2^(m+3) − 7 and N(2m+1) = 2^(m+3) − 4, with degree t + 2 from t = 2 on:

```wl
nFormula[t_] := If[EvenQ[t], 2^(t/2 + 3) - 7, 2^((t - 1)/2 + 3) - 4];
{stats[[All, 2]] == nFormula /@ Range[0, 9], stats[[3 ;;, 3]] == Range[2, 9] + 2}
```

```wl
GraphicsRow[{
  ListLogPlot[{stats[[All, {1, 2}]], Table[{t, nFormula[t]}, {t, 0, 8, 2}], Table[{t, nFormula[t]}, {t, 1, 9, 2}]},
   Joined -> {False, True, True}, PlotStyle -> {PointSize[Large], Gray, Gray},
   PlotLabel -> "terms (log scale)", Frame -> True, FrameLabel -> {"t", None}],
  ListPlot[{stats[[All, {1, 3}]], Table[{t, t + 2}, {t, 2, 9}]}, Joined -> {False, True},
   PlotStyle -> {PointSize[Large], Gray}, PlotLabel -> "degree vs t + 2", Frame -> True, FrameLabel -> {"t", None}]},
 ImageSize -> 600, LabelStyle -> Black]
```

![Terms and degree for t = 0 to 9](figures/terms-degree.png)

The counts sit on two parallel exponential tracks (grey lines), one for even t and one for odd t. From t = 2 on, the degree climbs by exactly one per step.

## 3. Two steps later, one cell to the right

Here is the idea that explains the counts. Compare the cell at site 0 and time t with the cell at site 1 and time t + 2. On a random row they almost always agree. Black marks a disagreement:

```wl
SeedRandom[27];
evo = CellularAutomaton[27, RandomInteger[1, 80], 16];
gap = Table[BitXor[RotateLeft[evo[[t + 3]], 1], evo[[t + 1]]], {t, 0, 14}];
GraphicsRow[{ArrayPlot[evo, PlotLabel -> "Rule 27"], ArrayPlot[gap, PlotLabel -> "time t+2, site 1  vs  time t, site 0"]},
 ImageSize -> 650, LabelStyle -> Black]
```

![Rule 27 and the two-steps-later comparison](figures/two-steps-later.png)

So define the difference Δ(t) = (cell at time t + 2, site 1) + (cell at time t, site 0). As a polynomial it is tiny compared with either cell:

```wl
delta[t_] := PolynomialMod[cell[t + 2, 1] + cell[t, 0], 2];
delta[1]
```

## 4. The pattern of pairs

Let D(j) = x[j](1 + x[j+1]); it is 1 exactly when sites j, j+1 read `10`. The proof builds two families of patterns from these pairs, spaced three sites apart:

- P(n, a): n pairs starting at a, a + 3, …, b = a + 3(n − 1), and the two bits next to the last pair (sites b − 1 and b + 2) must differ.
- Q(n, a): the same, plus one extra 0 at site a − 2.

```wl
pairD[j_] := x[j] (1 + x[j + 1]);
pP[n_, a_] := With[{b = a + 3 (n - 1)}, PolynomialMod[Product[pairD[a + 3 k], {k, 0, n - 1}] (x[b - 1] + x[b + 2]), 2]];
qQ[n_, a_] := PolynomialMod[(1 + x[a - 2]) pP[n, a], 2];
pattern[t_] := If[OddQ[t], pP[(t + 3)/2, -(t + 1)/2], qQ[t/2 + 1, 1 - t/2]];
Table[delta[t] === pattern[t], {t, 1, 7}]
```

Each step of the rule turns a P into a Q, and each Q into a P with one more pair. Drawn row by row for t = 1 to 9 (black = 1, white = 0, orange = the two bits that must differ, grey = free; the red outline is site t + 1):

```wl
patternRow[t_] := Module[{n, a, b, row = ConstantArray[0, 24]},
  {n, a} = If[OddQ[t], {(t + 3)/2, -(t + 1)/2}, {t/2 + 1, 1 - t/2}]; b = a + 3 (n - 1);
  Do[row[[a + 3 k + 12]] = 1; row[[a + 3 k + 13]] = 2, {k, 0, n - 1}];
  row[[b + 11]] = 3; row[[b + 14]] = 3; If[EvenQ[t], row[[a + 10]] = 2]; row];
ArrayPlot[Table[patternRow[t], {t, 1, 9}],
 ColorRules -> {0 -> GrayLevel[0.9], 1 -> Black, 2 -> White, 3 -> Orange}, Mesh -> True,
 Epilog -> {EdgeForm[{Red, Thick}], FaceForm[], Table[Rectangle[{t + 12, 9 - t}, {t + 13, 10 - t}], {t, 1, 9}]},
 FrameTicks -> {{Table[{t, t}, {t, 9}], None}, {Table[{s + 12, s}, {s, -10, 12, 2}], None}},
 Frame -> True, FrameLabel -> {"t", "site"}, ImageSize -> 600, LabelStyle -> Black]
```

![The pair pattern of Δ(t) for t = 1 to 9](figures/pair-pattern.png)

## 5. Why the counts add

Two facts finish the count.

1. The last pair always starts at site b = t + 1, so **every term of Δ(t) contains x[t+1]**. The cell at time t and site 0 never sees site t + 1. So the two polynomials share no terms, and the count of the cell at time t + 2 is the count at time t plus the count of Δ(t).
2. Expanding P(n, a): each factor 1 + x[j+1] gives 2 choices and x[b−1] + x[b+2] gives 2 more, all on distinct variables, so P has 2^(n+1) terms. The extra factor in Q doubles that.

```wl
Table[{t, Length[MonomialList[delta[t]]], Length[MonomialList[cell[t + 2, 0]]] - Length[MonomialList[cell[t, 0]]],
   AllTrue[MonomialList[delta[t]], ! FreeQ[#, x[t + 1]] &]}, {t, 1, 7}] // Prepend[{"t", "terms of Δ", "N(t+2) − N(t)", "all contain x[t+1]"}] // Grid[#, Frame -> All] &
```

So N(t + 2) − N(t) is 8, 16, 16, 32, 32, 64, … Starting from N(0) = 1, N(1) = 4 and N(2) = 9, the two formulas follow. The largest term of Δ(t) has degree t + 4, which is why the degree is t + 2.

## 6. What Lean checks

[`Rule27.lean`](Rule27.lean) (Lean 4.14.0, core only) proves a **closed form for the value** of a cell, for every Boolean configuration on the whole integer line and every time t ≥ 2:

- `wolfram_number`: its local rule `!q ^^ (r && (p ^^ q))` has Wolfram number 27.
- `centered_forms`: at times 2n + 2 and 2n + 3, the cell at site i equals a short formula (`evenForm` or `oddForm`) in four or five bits near the left edge of its cone, plus one "tail summary" bit that scans the rest of the cone three sites at a time.
- The audit lists only the axioms `propext` and `Quot.sound`.

The same closed form, written in Wolfram Language and checked against `CellularAutomaton` on random rows:

```wl
scan[e_, f_, g_, z_] := Xor[e, f && ! g && Xor[e, z]];
summary[z_, 0, j_] := z[j];
summary[z_, k_, j_] := scan[z[j], z[j + 1], z[j + 2], summary[z, k - 1, j + 3]];
evenForm[a_, b_, c_, d_, s_] := Xor[b, Xor[a, b] && c && ! d, c && ! a && ! d && s];
oddForm[a_, b_, c_, d_, e_, s_] := Xor[! b, Xor[a, b] && c, a && ! b && d && ! e && Xor[c, s]];
leanForm[row_, t_] := Module[{n = Floor[(t - 2)/2], z},
  z[k_] := row[[(Length[row] + 1)/2 - n - 2 + k]] == 1;
  Boole @ If[EvenQ[t], evenForm[z[0], z[1], z[2], z[3], summary[z, n, 4]],
    oddForm[z[0], z[1], z[2], z[3], z[4], summary[z, n, 5]]]];
AllTrue[Range[2, 15], Function[t, AllTrue[RandomInteger[1, {200, 2 t + 1}],
   CellularAutomaton[27, #, {{t}}][[1, t + 1]] == leanForm[#, t] &]]]
```

[`Rule27Count.lean`](Rule27Count.lean) (Lean 4.14.0, core only, no `sorry`) proves the **term counts and the degree** at every time. `rule27_counts` gives N(2m) = 2^(m+3) − 7 and N(2m+1) = 2^(m+3) − 4 for every m, and `rule27_degree` gives degree t + 2 for every t ≥ 2. Here N(t) is the ANF term count of the centre cell after t steps, computed by the Möbius recursion: peel one variable, then count the part without it plus the XOR part with it.

The proof follows section 5: `S_step` and `Qeven_step` are the two pattern identities P → Q → P, `delta_forms` identifies Δ(t) with the pattern at every time, and `cnt_add` and `dg_add` say that counts add and degrees take the maximum when every term of one polynomial contains a variable the other never reads. Both main theorems depend only on the axioms `propext` and `Quot.sound`. The written proof is in [rule27.md](rule27.md).

Steph Prime · counts spotted with Gemini · Lean count proof, notebook and checks: Claude (Opus 5.5) · December 2026 · MIT licence
