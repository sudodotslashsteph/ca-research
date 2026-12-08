# Which matrices make a cellular automaton?

## The 256 elementary rules as linear algebra over GF(2)

*Steph Prime · draft for Wolfram Community (Ruliology) · December 2026*

Here's a question I couldn't answer: **is there a matrix behind an elementary cellular automaton, and if so, which matrices were multiplied to make the pattern?**

The short answer turned out to have four parts, and this notebook takes them one at a time:

1. **One fixed 8 × 8 matrix** (a little Sierpinski triangle) turns any rule's lookup table into a polynomial. Rule 30 becomes *p* + *q* + *r* + *qr*.
2. For **16 of the 256 rules** the polynomial has no products. Eight act by a matrix on rows; the other eight add a constant. One extra coordinate makes all sixteen matrix updates. Rule 90 is where the Sierpinski pattern shows up.
3. For the **other 240 rules** no matrix on rows works. The multiplication still exists, but in a lifted space that grows exponentially, and you can watch it grow.
4. The same matrix language describes **damage**: flip one cell, and the reach of that flip is a product of Jacobian matrices. That connects this notebook to my damage-propagation classification.

Everything here is mod 2: 1 + 1 = 0, so "+" means XOR and "×" means AND.

## 1. A rule is a vector of 8 bits

A rule looks at three cells, left *p*, centre *q* and right *r*, and outputs a new centre value. There are 8 neighbourhoods, so a rule is just a list of 8 output bits. Wolfram's rule number is that list read as a binary number.

```wl
RulePlot[CellularAutomaton[30]]
```

I'll index the neighbourhoods by *c* = 4*p* + 2*q* + *r*, so entry *c* + 1 of the vector is the output for neighbourhood *c*:

```wl
ruleVector[r_Integer] := Reverse[IntegerDigits[r, 2, 8]];
vectorRule[v_List] := FromDigits[Reverse[v], 2];
ruleVector[30]
```

## 2. The Sierpinski matrix turns a table into a polynomial

Every Boolean function can be written uniquely as a sum (XOR) of products (AND) of its inputs. This is its **algebraic normal form** (ANF). For three inputs there are 8 possible products, 1, *r*, *q*, *qr*, *p*, *pr*, *pq*, *pqr*, so the ANF is also a vector of 8 bits.

Going from the lookup table to the ANF is a single matrix multiplication. The matrix is the 2 × 2 matrix {{1, 0}, {1, 1}} tensored with itself three times:

```wl
S2 = {{1, 0}, {1, 1}};
S8 = KroneckerProduct[S2, S2, S2];
ArrayPlot[S8, Mesh -> True, ImageSize -> 180]
```

Row *m* of *S*₈ has a 1 in column *c* exactly when the bits of *c* are a subset of the bits of *m*. Keep tensoring and the picture is unmistakable:

```wl
ArrayPlot[Nest[KroneckerProduct[#, S2] &, S2, 6], ImageSize -> 300]
```

(This is the Möbius transform of the Boolean lattice. Mod 2, it is its own inverse, so the same matrix turns a polynomial back into a table.)

```wl
Mod[S8 . S8, 2] == IdentityMatrix[8]
```

Now the ANF of any rule is one product:

```wl
monomials = Table[Times @@ Pick[{p, q, r}, IntegerDigits[m, 2, 3], 1], {m, 0, 7}];
anf[r_Integer] := Mod[S8 . ruleVector[r], 2];
anfPoly[r_Integer] := anf[r] . monomials;
anfDegree[r_Integer] := Max[Total /@ IntegerDigits[Flatten[Position[anf[r], 1]] - 1, 2, 3], -1];
Grid[Prepend[{#, anfPoly[#]} & /@ {30, 90, 150, 110, 54, 184, 128}, {"rule", "ANF (mod 2)"}], Frame -> All, Alignment -> Left]
```

So **Rule 30 = p + q + r + qr**. That is Rule 150 (p + q + r) plus a single product term. Wolfram's own `BooleanConvert` agrees:

```wl
BooleanConvert[BooleanFunction[30, {p, q, r}], "ANF"]
```

To be sure the indexing is right for every rule, evaluate each polynomial on all 8 neighbourhoods and compare with the rule's own bits:

```wl
AllTrue[Range[0, 255], Function[k,
  AllTrue[Tuples[{0, 1}, 3], Mod[anfPoly[k] /. Thread[{p, q, r} -> #], 2] == BitGet[k, FromDigits[#, 2]] &]]]
```

## 3. Eight building blocks, and an atlas of all 256

Each product term is itself a rule. The columns of the Sierpinski matrix are their lookup tables, so these 8 rules are a basis: **every rule is the XOR of the basis rules for its terms**.

```wl
basisRules = AssociationThread[monomials, vectorRule /@ Transpose[S8]];
Grid[Partition[KeyValueMap[Labeled[RulePlot[CellularAutomaton[#2], ImageSize -> 160], Row[{#1, " = Rule ", #2}]] &, basisRules], 4]]
```

Rule 30 = *p* + *q* + *r* + *qr*, so it should be Rules 240, 204, 170 and 136 XORed together, bit by bit:

```wl
BitXor @@ Lookup[basisRules, {p, q, r, q r}]
```

The **degree** of a rule is the size of its biggest product term. Coloured on a 16 × 16 grid of rule numbers:

```wl
degColors = <|-1 -> White, 0 -> GrayLevel[0.85], 1 -> RGBColor[0.2, 0.5, 0.9], 2 -> RGBColor[0.95, 0.65, 0.2], 3 -> RGBColor[0.75, 0.2, 0.25]|>;
Legended[
 ArrayPlot[Partition[anfDegree /@ Range[0, 255], 16], ColorRules -> Normal[degColors], Mesh -> True,
  Epilog -> Table[Text[Style[16 i + j, 7], {j + 0.5, 15.5 - i}], {i, 0, 15}, {j, 0, 15}], ImageSize -> 450],
 SwatchLegend[Values[degColors], {"zero", "constant", "degree 1", "degree 2", "degree 3"}]]
```

```wl
KeySort[Counts[anfDegree /@ Range[0, 255]]]
```

Half the rules (128) have degree 3: the coefficient of pqr is the XOR of all eight table entries. The even-weight tables are exactly the 128 rules of degree at most 2. In coding-theory terms these are the Reed–Muller code RM(2,3); the 16 affine tables form its subcode RM(1,3).

```wl
AllTrue[Range[0, 255], (anf[#][[8]] == Mod[DigitCount[#, 2, 1], 2]) &]
```

## 4. Symmetries are matrices too

Two symmetries relate rules that behave the same way up to a change of viewpoint. **Mirror** swaps left and right. **Complement** swaps 0 and 1 everywhere. Both act on the 8-bit rule vector.

Mirror is a permutation matrix. Complement sends *v* to *J v* + 1, where *J* reverses the order. The "+ 1" makes it affine rather than linear, so I add a ninth coordinate that is always 1, which turns it into an ordinary 9 × 9 matrix:

```wl
mirrorCode[c_] := FromDigits[Reverse[IntegerDigits[c, 2, 3]], 2];
Pm = Table[Boole[i - 1 == mirrorCode[j - 1]], {i, 8}, {j, 8}];
J8 = Reverse[IdentityMatrix[8]];
Cc = ArrayFlatten[{{J8, ConstantArray[1, {8, 1}]}, {ConstantArray[0, {1, 8}], 1}}];
mirrorRule[r_] := vectorRule[Pm . ruleVector[r]];
complementRule[r_] := vectorRule[Most[Mod[Cc . Append[ruleVector[r], 1], 2]]];
ruleOrbit[r_] := Union[{r, mirrorRule[r], complementRule[r], mirrorRule[complementRule[r]]}];
Row[{MatrixForm[Pm], "   ", MatrixForm[Cc]}]
```

```wl
{ruleOrbit[30], ruleOrbit[110], ruleOrbit[90]}
```

The four matrices {identity, mirror, complement, both} form a group, and its orbits are the familiar **88 equivalence classes**:

```wl
Length[Union[First /@ ruleOrbit /@ Range[0, 255]]]
```

What do the symmetries do to the polynomial? Conjugate them by the Sierpinski matrix. Mirror commutes with it, so mirror simply swaps *p* and *r* in the polynomial. Reversal becomes an upper-triangular "binomial" matrix, which is the substitution *x* → 1 + *x*:

```wl
Row[{Mod[S8 . Pm . S8, 2] == Pm, "   ", MatrixForm[Mod[S8 . J8 . S8, 2]]}]
```

A substitution like that can't change the degree. Complement also adds 1, which only matters for the two constant rules (0 has no terms at all, 255 is the constant 1). Apart from that pair, **degree is a property of the whole symmetry class**:

```wl
AllTrue[Complement[Range[0, 255], {0, 255}], Length[Union[anfDegree /@ ruleOrbit[#]]] == 1 &]
```

## 5. The 16 affine rules: one matrix, multiplied *t* times

When a rule's polynomial has degree 1 or less (no products), the new row is a fixed linear combination of the old one, plus maybe a constant. There are 16 such **affine** rules: 8 linear ones and their complements.

```wl
affineRules = Select[Range[0, 255], anfDegree[#] <= 1 &];
Grid[Partition[{#, anfPoly[#]} & /@ affineRules, 4], Frame -> All]
```

On a ring of *n* cells, the step is an *n* × *n* matrix *M* with the rule's coefficients for *p*, *q*, *r* on three diagonals (wrapping around the corners):

```wl
ringMatrix[r_Integer, n_Integer] := With[{a = anf[r]},
   Table[Mod[a[[5]] Boole[j == Mod[i - 2, n] + 1] + a[[3]] Boole[j == i] + a[[2]] Boole[j == Mod[i, n] + 1], 2], {i, n}, {j, n}]];
gf2Power[M_, t_] := Fold[Mod[#1 . #2, 2] &, IdentityMatrix[Length[M]], ConstantArray[M, t]];
linearEvolve[r_Integer, row0_List, T_Integer] /; anfDegree[r] <= 1 :=
  With[{M = ringMatrix[r, Length[row0]], a0 = anf[r][[1]]}, NestList[Mod[M . # + a0, 2] &, row0, T]];
Row[{ArrayPlot[ringMatrix[90, 24], Mesh -> All, ImageSize -> 200], "   ", ArrayPlot[ringMatrix[150, 24], Mesh -> All, ImageSize -> 200]}]
```

This reproduces `CellularAutomaton` exactly, for all 16 rules and any starting row:

```wl
AllTrue[affineRules, With[{x = RandomInteger[1, 41]}, linearEvolve[#, x, 30] == CellularAutomaton[#, x, 30]] &]
```

For the eight linear rules, **row(t) = M^t · row(0)**. Start with one live cell at position k, and row t is column k of M^t. For an affine step Mx + b with b nonzero, append a permanent 1 to x and use the block matrix [[M,b],[0,1]]. Here are the first eight powers of the unaugmented M for Rule 90 on 33 cells:

```wl
M90 = ringMatrix[90, 33];
Grid[Partition[Table[Labeled[ArrayPlot[gf2Power[M90, t], ImageSize -> 110], Row[{"M"^t}]], {t, 1, 8}], 4]]
```

Look at *M*², *M*⁴ and *M*⁸: only two diagonals each. That's the "freshman's dream", which is true mod 2: (*a* + *b*)² = *a*² + *b*², because the cross term 2*ab* vanishes. Rule 90 is "left + right", so squaring it just doubles the distance. Any power *M*^*t* is then a product of these almost-empty doubling matrices, one for each 1 in the binary digits of *t*, and that is exactly what draws the Sierpinski triangle.

```wl
{IntegerDigits[13, 2], gf2Power[M90, 13] == Mod[gf2Power[M90, 8] . gf2Power[M90, 4] . gf2Power[M90, 1], 2]}
```

Polynomials say the same thing more compactly. Multiplying by *M* is multiplying by *x*⁻¹ + *x* (Rule 90) or *x*⁻¹ + 1 + *x* (Rule 150). Shift by *x* to avoid negative powers, and the single-seed patterns are powers of a polynomial, mod 2:

```wl
polyRows[poly_, T_] := Table[With[{c = CoefficientList[PolynomialMod[poly^t, 2], x]},
     PadRight[PadLeft[c, Length[c] + T - t], 2 T + 1]], {t, 0, T}];
Row[{ArrayPlot[polyRows[1 + x^2, 31], ImageSize -> 250], "   ", ArrayPlot[polyRows[1 + x + x^2, 31], ImageSize -> 250]}]
```

```wl
polyRows[1 + x^2, 31] == CellularAutomaton[90, {{1}, 0}, {31, {-31, 31}}]
```

Because the step is linear, every pattern of a linear rule is an XOR of shifted copies of the single-seed pattern (superposition). One surprise from the matrix view: on a ring of 2^*k* cells, Rule 90's matrix is **nilpotent**. (*x*⁻¹ + *x*)^(*n*/2) = *x*^(*n*/2) + *x*^(−*n*/2), and on a ring of *n* cells those are the same cell, so they cancel. Every starting row on 16 cells is dead by step 8:

```wl
Table[{t, Total[gf2Power[ringMatrix[90, 16], t], 2]}, {t, 1, 8}]
```

## 6. The other 240 rules: no matrix on rows

Linearity means *F*(*a* + *b*) = *F*(*a*) + *F*(*b*). Rule 30 fails that on random rows, and so does every rule with a product term:

```wl
step[r_, row_] := CellularAutomaton[r, row, {{1}}][[1]];
linearQ[r_] := With[{a = RandomInteger[1, 20], b = RandomInteger[1, 20]}, step[r, BitXor[a, b]] == BitXor[step[r, a], step[r, b]]];
Select[Range[0, 255], And @@ Table[linearQ[#], 20] &]
```

Only the 8 linear rules pass. (The complements fail too, because of the constant.) So for Rule 30 there's no *M* with row *t* = *M*^*t* · row 0. But there are two honest ways to recover a matrix, by **lifting** to a bigger space.

**Lift 1: one coordinate per whole state.** On a ring of *n* cells there are 2^*n* states. Put a 1 in column *s* and row *F*(*s*), and the result is a 2^*n* × 2^*n* matrix that maps each state's indicator vector to its successor's. Powers of it are *t*-step maps. It works for every rule, but it's exponentially large and it has thrown away the geometry:

```wl
stateMatrix[r_Integer, n_Integer] := SparseArray[
   Table[{FromDigits[step[r, IntegerDigits[s, 2, n]], 2] + 1, s + 1} -> 1, {s, 0, 2^n - 1}], {2^n, 2^n}];
Row[{Labeled[ArrayPlot[stateMatrix[90, 8], ImageSize -> 220], "Rule 90, 256 states"], "   ",
  Labeled[ArrayPlot[stateMatrix[30, 8], ImageSize -> 220], "Rule 30, 256 states"]}]
```

**Lift 2: one coordinate per product term.** Treat the starting cells *x*₋*ₜ*, …, *xₜ* as variables. After *t* steps the centre cell is a polynomial in them, mod 2. For a linear rule it stays a sum of single variables. For Rule 30 each step multiplies polynomials together, and the number of terms explodes. In this view the "matrix" acts on the space of all possible product terms, which has 2^(2*t*+1) dimensions.

```wl
ruleStepVectors[r_, {pv_, qv_, rv_}] := With[{a = anf[r]},
   Mod[a[[1]] + a[[2]] rv + a[[3]] qv + a[[4]] qv rv + a[[5]] pv + a[[6]] pv rv + a[[7]] pv qv + a[[8]] pv qv rv, 2]];
moebius[v_List, n_Integer] := Module[{a = ArrayReshape[v, ConstantArray[2, n]]},
   Do[a = Transpose[Mod[S2 . a, 2], RotateLeft[Range[n]]], {n}]; Flatten[a]];
centreANF[r_Integer, t_Integer] := Module[{n = 2 t + 1, row},
   row = Transpose[Tuples[{0, 1}, n]];
   Do[row = Table[ruleStepVectors[r, row[[i - 1 ;; i + 1]]], {i, 2, Length[row] - 1}], {t}];
   moebius[First[row], n]];
anfStats[coeffs_List] := With[{ms = Flatten[Position[coeffs, 1]] - 1},
   <|"Terms" -> Length[ms], "Degree" -> If[ms === {}, -1, Max[DigitCount[ms, 2, 1]]]|>];
growth = Table[anfStats[centreANF[r, t]], {r, {90, 150, 30, 110, 54}}, {t, 1, 8}];
Grid[Prepend[MapThread[Prepend, {Map[{#["Terms"], #["Degree"]} &, growth, {2}], {90, 150, 30, 110, 54}}],
  Prepend[Range[8], "rule \\ t"]], Frame -> All]
```

Each cell shows {number of terms, degree}. As a picture:

```wl
ListLogPlot[Map[#["Terms"] &, growth, {2}], Joined -> True, PlotMarkers -> Automatic,
 PlotLegends -> {"Rule 90", "Rule 150", "Rule 30", "Rule 110", "Rule 54"}, AxesLabel -> {"t", "terms"}, ImageSize -> 450]
```

At step 8, Rule 54 has **38,108 terms**, compared with 23,094 for Rule 30 and 5,136 for Rule 110. More terms here need not mean more chaotic behaviour. For Rule 30 the degree starts at 2, then is exactly 2t − 1 for every t ≥ 2. At t = 2 two terms attain it; for t ≥ 3 there is just one: the product of the rightmost 2t − 1 starting cells. Our table checks through t = 8, the Python check through t = 11; the Rule 30 Prize Kit proves the all-time result in Lean (see References).

```wl
Table[With[{ms = Flatten[Position[centreANF[30, t], 1]] - 1}, 
   IntegerDigits[First[MaximalBy[ms, DigitCount[#, 2, 1] &]], 2, 2 t + 1]], {t, 3, 8}] // Column
```

Why the two leading zeros? The leftmost bit enters only additively. For the next one, write the time-(t−1) central subcone as x₁₋ₜ + A and the right subcone as B. Their product is x₁₋ₜ B + AB. For t ≥ 3, the previous degree bound gives deg(B) ≤ 2t − 3, so the first term has degree at most 2t − 2. The remaining product AB can use only the rightmost 2t − 1 bits. The additive subcones are also too small to attain degree 2t − 1. This explains the only possible top term; proving its coefficient is nonzero is the extra step in the cited proof.

## 7. Damage is a product of Jacobians

Now the link to damage propagation. Flip one starting cell and run both copies. The **Boolean derivative** of the rule with respect to an input says whether flipping that input alone flips the output:

∂*f*/∂*p* = *f*(*p* + 1, *q*, *r*) + *f*(*p*, *q*, *r*)

and in ANF terms it's just "the terms that contain *p*, with *p* removed". For Rule 30, ∂*f*/∂*p* = 1, ∂*f*/∂*q* = 1 + *r*, ∂*f*/∂*r* = 1 + *q*.

At each time step, collect these derivatives along the row into a tridiagonal **Jacobian matrix** *J*ₜ. It depends on the actual row, so it changes every step. Then three things come out of the same product *J*ₜ₋₁ ⋯ *J*₁ *J*₀ applied to the flipped site:

- **R(t):** Count the sensitive paths in ordinary arithmetic. A cell is reached when its count is nonzero.
- **L(t):** Count the same paths modulo 2. A cell is marked when its count is odd: this is the linearised damage.
- **D(t):** Run the automaton again with the chosen starting bit flipped, and compare. When changed inputs meet, their joint effect can differ from the sum of the single-input derivatives. D is measured from those two runs, not read off the matrix product.

```wl
dRule[r_, c_, k_] := BitXor[BitGet[r, c], BitGet[r, BitXor[c, 2^k]]];
jacobian[r_Integer, row_List] := With[{n = Length[row]},
   SparseArray[Flatten[Table[
      With[{c = 4 row[[Mod[i - 2, n] + 1]] + 2 row[[i]] + row[[Mod[i, n] + 1]]},
       {{i, Mod[i - 2, n] + 1} -> dRule[r, c, 2], {i, i} -> dRule[r, c, 1], {i, Mod[i, n] + 1} -> dRule[r, c, 0]}], {i, n}]], {n, n}]];
damageTriple[r_Integer, row0_List, src_Integer, T_Integer] := Module[{orig, flip, L = {}, R = {}, l, rr},
  orig = CellularAutomaton[r, row0, T];
  flip = CellularAutomaton[r, ReplacePart[row0, src -> 1 - row0[[src]]], T];
  l = rr = UnitVector[Length[row0], src];
  Do[AppendTo[L, l]; AppendTo[R, rr];
   With[{Jt = jacobian[r, orig[[t]]]}, l = Mod[Jt . l, 2]; rr = Unitize[Jt . rr]], {t, 1, T}];
  AppendTo[L, l]; AppendTo[R, rr];
  <|"D" -> BitXor[orig, flip], "L" -> Normal[L], "R" -> Normal[R]|>];
tripleColors = <|"R" -> RGBColor[0.2, 0.5, 0.9], "L" -> RGBColor[0.4, 0.4, 0.4], "D" -> RGBColor[0.95, 0.5, 0.1]|>;
showTriple[r_, d_] := Row[Append[Table[Labeled[ArrayPlot[d[k], ColorRules -> {1 -> tripleColors[k], 0 -> White}, ImageSize -> 145],
      Style[k <> "(t)", 12]], {k, {"R", "L", "D"}}], Style["Rule " <> ToString[r], 14]], "  "];
SeedRandom[2026]; x0 = RandomInteger[1, 81];
Column[showTriple[#, damageTriple[#, x0, 41, 35]] & /@ {90, 30, 54}]
```

For **Rule 90** the Jacobian never changes (*J* = *M*), and D = L exactly: the damage is the Sierpinski pattern, and the holes in it are cells reached by an even number of paths that cancel. For **Rule 30** and **Rule 54** the three differ.

Two facts follow straight from the algebra:

- **L(t) ⊆ R(t) for every rule.** An odd number of paths is at least one path.
- **D(t) = L(t) for every affine rule.** The constant cancels: (Mx + Mδ + b) + (Mx + b) = Mδ, whatever the background.

Together they give a one-line proof that **every affine rule satisfies D ⊆ R**, the first guarantee in my classification. Checking the triples on random rows:

```wl
AllTrue[affineRules, Function[r, AllTrue[Range[5], (With[{d = damageTriple[r, RandomInteger[1, 61], 31, 25]},
      d["D"] == d["L"] && Min[d["R"] - d["L"]] >= 0]) &]]]
```

### Does the polynomial predict the damage class?

Here are the classes from the damage-propagation study: one starting flip, all backgrounds and times on the integer line. The finite-ring pictures illustrate these claims only before wraparound can affect the comparison:

```wl
containsD = {0, 4, 8, 15, 36, 51, 54, 57, 60, 64, 85, 90, 99, 102, 105, 108, 147, 150, 153, 156, 165, 170, 195, 198, 201, 204, 219, 223, 239, 240, 253, 255};
guaranteesD = {0, 1, 2, 3, 4, 5, 7, 10, 12, 13, 15, 16, 17, 19, 21, 23, 31, 32, 34, 42, 48, 50, 51, 55, 63, 68, 69, 76, 77, 79, 80, 85, 87, 93, 95, 112, 119, 127, 128, 136, 160, 162, 168, 170, 171, 175, 176, 178, 179, 186, 187, 191, 192, 200, 204, 205, 207, 221, 223, 224, 232, 234, 236, 238, 240, 241, 242, 243, 245, 247, 248, 250, 251, 252, 254, 255};
damageClass[r_] := Which[MemberQ[containsD, r] && MemberQ[guaranteesD, r], "Exact", MemberQ[containsD, r], "Contains damage",
   MemberQ[guaranteesD, r], "Guarantees damage", True, "Neither"];
classes = {"Exact", "Contains damage", "Guarantees damage", "Neither"};
Grid[Prepend[Table[Prepend[Table[Count[Range[0, 255], k_ /; damageClass[k] == cl && anfDegree[k] == d], {d, -1, 3}], cl], {cl, classes}],
  {"class \\ degree", "zero", "const", 1, 2, 3}], Frame -> All]
```

Degree by itself doesn't sort the classes: the three big classes all mix degree 2 and degree 3. The one clean signal is degree 1, the affine rules: they all land in the D ⊆ R column, and none of them guarantees damage unless it uses at most one input. But specific *shapes* of polynomial do line up with the guarantees.

**D ⊆ R ("every change has a path", 32 rules)** splits into three groups:

```wl
centrePermutiveQ[r_] := With[{a = anf[r]}, a[[3]] == 1 && a[[4]] == 0 && a[[7]] == 0 && a[[8]] == 0];
cp = Select[Range[0, 255], centrePermutiveQ];
<|"affine" -> Intersection[containsD, affineRules],
  "q appears only on its own (centre-permutive)" -> Complement[Intersection[containsD, cp], affineRules],
  "neither" -> Complement[containsD, affineRules, cp]|>
```

- The **affine** rules, by the Jacobian argument above.
- The **centre-permutive** rules, *f* = *q* + *g*(*p*, *r*), where *q* appears only as a lone term. These are exactly the rules covered by the interval theorem in the damage paper, so the polynomial shape *is* that theorem's hypothesis.
- **8 exceptional rules**, {4, 8, 36, 64, 219, 223, 239, 253}, which form just three symmetry classes. Their polynomials don't show an obvious reason; the damage paper handles them with separate family proofs.

```wl
ruleOrbit /@ {4, 8, 36}
```

**R ⊆ D ("every reached cell changes", 76 rules).** Cancellation needs two paths that undo each other, and that needs a derivative that can switch direction. A rule is **unate** if flipping any single input always moves the output the same way (always 0→1, or always 1→0). Every one of the 76 rules is unate (checked over all 256):

```wl
unateQ[r_] := AllTrue[{0, 1, 2}, Function[k, ! SubsetQ[
     Union[Table[BitGet[r, BitOr[c, 2^k]] - BitGet[r, c], {c, Select[Range[0, 7], BitGet[#, k] == 0 &]}]], {-1, 1}]]];
{Count[Range[0, 255], _?unateQ], SubsetQ[Select[Range[0, 255], unateQ], guaranteesD]}
```

So being unate is necessary (104 rules are unate, 76 of them get the guarantee). Unateness is about the *signs* of the derivatives rather than which terms appear, so it isn't readable directly from the ANF. That's a fair summary of the whole section: the polynomial explains the linear part of damage exactly, the centre-permutive theorem neatly, and the rest only partially.

## 8. Follow-ups: the 8 leftover rules, and how far L tracks D

### Why the 8 leftover rules satisfy D ⊆ R

Section 7 left 8 rules, {4, 8, 36, 64, 219, 223, 239, 253}, that guarantee "every change has a path" without being affine or centre-permutive. They turn out to have one thing in common: they **stop changing**. Applying the rule once more after *k* steps does nothing new, *F*^(*k*+1) = *F*^*k*, with *k* = 1 or 2. As polynomials, that's an identity: the ANF of the (*k*+1)-step map equals the ANF of the *k*-step map, so in the lifted space of section 6 the matrix becomes idempotent.

```wl
blockStep[r_, w_List] := BitGet[r, 4 Most[Most[w]] + 2 Rest[Most[w]] + Rest[Rest[w]]];
settleK[r_, kmax_: 3] := SelectFirst[Range[0, kmax], Function[k, AllTrue[Tuples[{0, 1}, 2 k + 3],
     First[Nest[blockStep[r, #] &, #, k + 1]] == Nest[blockStep[r, #] &, #, k][[2]] &]], None];
eventuallyFixed = Select[Range[0, 255], IntegerQ[settleK[#]] &];
KeySort[GroupBy[eventuallyFixed, settleK]]
```

Rules 4 and 223 are idempotent (*F*² = *F*: Rule 4 keeps only isolated 1s, and a row of isolated 1s is fixed). Rules 8, 64, 239 and 253 are even simpler: *F*² is constant, so every flip is erased within two steps. Rules 36 and 219 settle after two steps.

Once a rule has settled, the Jacobians stop changing too, so "does D ⊆ R hold for all time?" becomes a finite check over a few steps. That's how the damage paper's proof record handles them (for Rule 4 it is the identity *J*(*Fx*) *J*(*x*) = *J*(*x*) over the Boolean semiring). Putting the three groups together:

```wl
{SubsetQ[Union[affineRules, cp, eventuallyFixed], containsD], Complement[eventuallyFixed, containsD]}
```

Every rule with D ⊆ R is affine, centre-permutive, or fixed after at most two steps. Settling alone does not suffice. All ten exceptions in the second list have a two-step witness. For Rule 237, start with 01011 and flip the fourth bit to get 01001. At depth two their centre outputs differ, yet the baseline Jacobians give no path there. Only those five starting bits can affect the target.

### How far does the linear approximation go?

L(t) tracks the first-order effect along the original run. At t = 1 it is exact for one starting flip. To measure later disagreement, I summed |D Δ L| and |D ∪ L| over 30 seeded random starts on a 161-cell ring and steps 1 through 60, then divided the totals for each rule (zero for an empty union). The 256 rounded values below are embedded so the notebook runs on its own. The repository's checks/followups.py regenerates them.

```wl
mismatch = AssociationThread[Range[0, 255], {0, 0.3826, 0.2579, 0.7422, 0, 0.645, 0.7542, 0.7294, 0.2222, 0.7884, 0.0645, 0.6507, 0.2088, 0.7593, 0.8959, 0, 0.2355, 0.755, 0.6762, 0.6577, 0.7698, 0.645, 0.74, 0.7163, 0.6656, 0.8316, 0.7256, 0.4685, 0.5926, 0.4933, 0.6464, 0.7399, 0.1429, 0.6728, 0.1489, 0.6293, 0.6308, 0.7813, 0.736, 0.3273, 0.3445, 0.7358, 0.2038, 0.8945, 0.6, 0.6687, 0.6753, 0.7115, 0.1983, 0.7237, 0.4987, 0, 0.7285, 0.3872, 0.7289, 0.7252, 0.7603, 0.7713, 0.6764, 0.6594, 0, 0.8081, 0.8556, 0.5157, 0.2667, 0.7751, 0.6524, 0.8579, 0.2469, 0.625, 0.4631, 0.3901, 0.8831, 0.7846, 0.6315, 0.6603, 0.0824, 0.7684, 0.4724, 0.7645, 0.2469, 0.6844, 0.6984, 0.3065, 0.8066, 0, 0.6543, 0.7633, 0.562, 0.6665, 0, 0.7562, 0.4027, 0.7618, 0.6767, 0.6983, 0.3025, 0.7274, 0.6707, 0.8929, 0.7124, 0.6668, 0, 0.7771, 0.8541, 0, 0.6855, 0.7358, 0.3024, 0.7552, 0.7127, 0.8617, 0.2472, 0.9025, 0.6597, 0.6226, 0.5695, 0.717, 0.8562, 0.6521, 0.6754, 0.734, 0.7129, 0.7624, 0.7353, 0.771, 0.7864, 0.6269, 0.0417, 0.7593, 0.3364, 0.8436, 0.3428, 0.6379, 0.7946, 0.653, 0.2529, 0.7271, 0.2646, 0.5534, 0.3651, 0.5025, 0.9324, 0.8303, 0.4499, 0.8502, 0.6704, 0.7397, 0.696, 0.6478, 0, 0.7288, 0.7167, 0, 0.5103, 0.7408, 0.6945, 0.6046, 0.766, 0.7446, 0.2037, 0.7207, 0.3724, 0.7216, 0.6283, 0, 0.5822, 0.7141, 0.4429, 0.6726, 0, 0.203, 0.7447, 0.4756, 0.3189, 0.2387, 0.3907, 0.6963, 0.8383, 0.7017, 0.6338, 0.6851, 0.6513, 0.6397, 0.5947, 0.7385, 0.5405, 0.198, 0.6923, 0.5036, 0.3299, 0.1897, 0.2131, 0.7247, 0.7005, 0, 0.4346, 0.5744, 0.6603, 0.5133, 0.3742, 0.3479, 0.7327, 0.5946, 0, 0.1044, 0.3872, 0.1297, 0.3078, 0.6071, 0.6154, 0.7594, 0.8715, 0.8057, 0.7372, 0.7324, 0.7855, 0.5287, 0.6311, 0.656, 0.4548, 0.1773, 0.3588, 0, 0.4414, 0.6686, 0.6523, 0.8127, 0.564, 0.5045, 0.593, 0.6701, 0.6403, 0.8491, 0.439, 0.2393, 0.6101, 0.9006, 0.4583, 0.1538, 0, 0.1829, 0.372, 0.1849, 0.2845, 0.2218, 0.4258, 0.2052, 0.316, 0.3377, 0.2466, 0.2245, 0.2609, 0.1515, 0.1951, 0}];
ArrayPlot[Partition[Lookup[mismatch, Range[0, 255]], 16], ColorFunction -> "SunsetColors", ColorFunctionScaling -> False,
 PlotLegends -> BarLegend[{"SunsetColors", {0, 1}}], Mesh -> True, ImageSize -> 450,
 Epilog -> Table[Text[Style[16 i + j, 7, If[mismatch[16 i + j] < 0.5, White, Black]], {j + 0.5, 15.5 - i}], {i, 0, 15}, {j, 0, 15}]]
```

The sample gives zero mismatch for exactly 18 rules. This is also the exact single-flip list on the line: the 16 affine rules, plus **4 and 223**. Here is a short finite certificate. Rule 4 keeps isolated ones, so each of the two trajectories is fixed after its first step; Rule 223 follows by swapping 0 and 1 in inputs and output. Write y for the fixed baseline and d for the fixed difference. Testing the 32 five-bit words and all five possible flip sites checks J(y)d = d at the centre. Since L(1) = d and J(y) never changes, L(t) = d forever. The same two-step test finds a D ≠ L witness for each of the other 238 rules (checks/single_flip_two_step.py). The measurements below quantify how often they disagree, not whether they can.

```wl
Grid[Prepend[Table[{cl, Length[#], NumberForm[Mean[#], 3]} &[Lookup[mismatch, Select[Range[0, 255], damageClass[#] == cl &]]], {cl, classes}],
  {"class", "rules", "mean mismatch"}], Frame -> All]
```

Across the sampled runs, the Neither class has the largest mean mismatch (about 0.65); the Exact class has zero. Rule 30 typically first differs at t = 2, and roughly two thirds of the cells in the pooled union disagree over the 60 steps. This measures disagreement over all sampled steps, not just the last row.

## 9. So, which matrices?

- **Every rule**: one 8 × 8 Sierpinski matrix turns its table into its polynomial (and back).
- **The 16 affine rules:** use M on the original row for a linear rule, or an augmented row (x,1) if the update has a constant. Rule 90's sparsely supported powers make the Sierpinski pattern visible.
- **The other 240:** no fixed linear map on ordinary rows. A matrix can describe evolution in a larger space of states or products, but the dimension can grow exponentially.
- **Damage, for every rule**: a product of row-dependent Jacobian matrices. Over the integers it gives reachability R, mod 2 it gives the linearised damage L, and the real damage D adds the joint effects from product terms.

Next question: how does Rule 54's left–right symmetry shape its highest-degree terms? Its term count at t = 8 already outruns Rule 30's; predicting the terms, rather than counting them afterwards, would say more.

## References

- S. Wolfram, *A New Kind of Science*, Wolfram Media (2002), especially chapter 3 and the notes on additive rules.
- O. Martin, A. M. Odlyzko, S. Wolfram, "Algebraic properties of cellular automata", *Comm. Math. Phys.* 93 (1984) 219–258.
- S. Prime, Damage propagation in elementary cellular automata, companion paper and certificates (ca-damage-propagation in the research repository).
- Wolfram Institute, Rule 30 Prize Kit: [AlgebraicDegree.lean](https://github.com/WolframInstitute/Rule30PrizeKit/blob/cc6867c8fe269c04a60db9fce1720ce2dbb563fb/equivalents/Rule30Equivalents/AlgebraicDegree.lean#L569-L583). The two theorem statements separate degree from uniqueness.
