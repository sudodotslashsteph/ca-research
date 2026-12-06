# Which matrices make a cellular automaton?

## The 256 elementary rules as linear algebra over GF(2)

*Steph Prime · draft for Wolfram Community (Ruliology) · December 2026*

Here's a question I couldn't answer: **is there a matrix behind an elementary cellular automaton, and if so, which matrices were multiplied to make the pattern?**

The short answer turned out to have four parts, and this notebook takes them one at a time:

1. **One fixed 8 × 8 matrix** (a little Sierpinski triangle) turns any rule's lookup table into a polynomial. Rule 30 becomes *p* + *q* + *r* + *qr*.
2. For **16 of the 256 rules** the polynomial has no products, and then the whole spacetime pattern really is one matrix *M* multiplied by itself *t* times. Its Sierpinski shape comes from the fact that *M*², *M*⁴, *M*⁸, … are almost empty.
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

So **Rule 30 = *p* + *q* + *r* + *qr***. That is Rule 150 (*p* + *q* + *r*) plus a single product term. Wolfram's own `BooleanConvert` agrees:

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

Half the rules (128) have degree 3. That half is easy to name: the *pqr* coefficient is the sum of all 8 table entries, so a rule has the *pqr* term exactly when its rule number has an odd number of 1 bits.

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

So for these rules the answer to "which matrices were multiplied?" is literal: **row *t* = *M*^*t* · row 0**. Starting from a single 1 at position *k*, row *t* is just column *k* of *M*^*t*. Here are *M*¹ … *M*⁸ for Rule 90 on 33 cells:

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

Rule 30's count grows by roughly a factor of 4 per step, which is the same rate as the number of possible terms. Its degree is exactly 2*t* − 1 at every step I checked, and from *t* = 3 on there is exactly one top-degree term, always the same shape: the product of the rightmost 2*t* − 1 starting cells. (Checked here to *t* = 8, and separately in Python to *t* = 11. I haven't proved it.)

```wl
Table[With[{ms = Flatten[Position[centreANF[30, t], 1]] - 1}, 
   IntegerDigits[First[MaximalBy[ms, DigitCount[#, 2, 1] &]], 2, 2 t + 1]], {t, 3, 8}] // Column
```

The two leading zeros are the cells *x*₋*ₜ* and *x*₋*ₜ*₊₁. The first is easy to explain: Rule 30 is *p* + (something without *p*), and the leftmost cell of the light cone is only ever used as somebody's *p*, so *x*₋*ₜ* enters additively and never inside a product. I don't have an argument yet for why *x*₋*ₜ*₊₁ also stays out of the top term.

## 7. Damage is a product of Jacobians

Now the link to damage propagation. Flip one starting cell and run both copies. The **Boolean derivative** of the rule with respect to an input says whether flipping that input alone flips the output:

∂*f*/∂*p* = *f*(*p* + 1, *q*, *r*) + *f*(*p*, *q*, *r*)

and in ANF terms it's just "the terms that contain *p*, with *p* removed". For Rule 30, ∂*f*/∂*p* = 1, ∂*f*/∂*q* = 1 + *r*, ∂*f*/∂*r* = 1 + *q*.

At each time step, collect these derivatives along the row into a tridiagonal **Jacobian matrix** *J*ₜ. It depends on the actual row, so it changes every step. Then three things come out of the same product *J*ₜ₋₁ ⋯ *J*₁ *J*₀ applied to the flipped site:

- multiplied in **ordinary arithmetic and then "is it nonzero?"**, it gives **R(*t*)**, the cells reached by at least one sensitive path. That's the reachability set from the damage paper;
- multiplied **mod 2**, it gives **L(*t*)**, the cells reached by an **odd** number of sensitive paths. That's the linearised damage;
- the **actual damage D(*t*)** is L(*t*) plus corrections from second and third derivatives (*qr*, *pqr*, …), the joint effects when two changed parents meet.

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
showTriple[r_, d_] := Row[Append[Table[Labeled[ArrayPlot[d[k], ColorRules -> {1 -> tripleColors[k], 0 -> White}, ImageSize -> 190],
      Style[k <> "(t)", 12]], {k, {"R", "L", "D"}}], Style["Rule " <> ToString[r], 14]], "  "];
SeedRandom[2026]; x0 = RandomInteger[1, 81];
Column[showTriple[#, damageTriple[#, x0, 41, 35]] & /@ {90, 30, 54}]
```

For **Rule 90** the Jacobian never changes (*J* = *M*), and D = L exactly: the damage is the Sierpinski pattern, and the holes in it are cells reached by an even number of paths that cancel. For **Rule 30** and **Rule 54** the three differ.

Two facts follow straight from the algebra:

- **L(*t*) ⊆ R(*t*) for every rule.** An odd number of paths is at least one path.
- **For the 16 affine rules, D(*t*) = L(*t*) exactly.** There are no product terms, so no second derivatives, so *f*(*x* + δ) + *f*(*x*) = *M*δ whatever the background.

Together they give a one-line proof that **every affine rule satisfies D ⊆ R**, the first guarantee in my classification. Checking the triples on random rows:

```wl
AllTrue[affineRules, Function[r, AllTrue[Range[5], (With[{d = damageTriple[r, RandomInteger[1, 61], 31, 25]},
      d["D"] == d["L"] && Min[d["R"] - d["L"]] >= 0]) &]]]
```

### Does the polynomial predict the damage class?

Partly, and it's worth being honest about where it stops. Here are the classes from my all-256 damage-propagation table (proved there with family arguments and finite counterexamples):

```wl
containsD = {0, 4, 8, 15, 36, 51, 54, 57, 60, 64, 85, 90, 99, 102, 105, 108, 147, 150, 153, 156, 165, 170, 195, 198, 201, 204, 219, 223, 239, 240, 253, 255};
guaranteesD = {0, 1, 2, 3, 4, 5, 7, 10, 12, 13, 15, 16, 17, 19, 21, 23, 31, 32, 34, 42, 48, 50, 51, 55, 63, 68, 69, 76, 77, 79, 80, 85, 87, 93, 95, 112, 119, 127, 128, 136, 160, 162, 168, 170, 171, 175, 176, 178, 179, 186, 187, 191, 192, 200, 204, 205, 207, 221, 223, 224, 232, 234, 236, 238, 240, 241, 242, 243, 245, 247, 248, 250, 251, 252, 254, 255};
damageClass[r_] := Which[MemberQ[containsD, r] && MemberQ[guaranteesD, r], "Exact", MemberQ[containsD, r], "Contains damage",
   MemberQ[guaranteesD, r], "Guarantees damage", True, "Neither"];
classes = {"Exact", "Contains damage", "Guarantees damage", "Neither"};
Grid[Prepend[Table[Prepend[Table[Count[Range[0, 255], k_ /; damageClass[k] == cl && anfDegree[k] == d], {d, -1, 3}], cl], {cl, classes}],
  {"class \\ degree", "zero", "const", 1, 2, 3}], Frame -> All]
```

Degree by itself doesn't sort the classes: the three big classes all mix degree 2 and degree 3. The one clean signal is degree 1, the affine rules: they all land in the D ⊆ R column, and none of them guarantees damage unless it uses just one input. But specific *shapes* of polynomial do line up with the guarantees.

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

## 8. So, which matrices?

- **Every rule**: one 8 × 8 Sierpinski matrix turns its table into its polynomial (and back).
- **The 16 affine rules**: the pattern is *M*^*t* applied to the first row, and *M*^*t* factors into almost-empty doubling matrices *M*^(2^*k*), one per binary digit of *t*. That is the Sierpinski triangle.
- **The other 240**: no matrix on rows. Lift to all 2^*n* states, or to all product terms, and a matrix exists again, but its size grows exponentially. Rule 30's centre cell gains degree 2 per step.
- **Damage, for every rule**: a product of row-dependent Jacobian matrices. Over the integers it gives reachability R, mod 2 it gives the linearised damage L, and the real damage D adds the joint effects from product terms.

Next I'd like to follow the Jacobian product further: how far L(*t*) stays a good approximation of D(*t*) for each rule, and whether the 8 exceptional D ⊆ R rules have an algebraic explanation.

## References

- S. Wolfram, *A New Kind of Science*, Wolfram Media (2002), especially chapter 3 and the notes on additive rules.
- O. Martin, A. M. Odlyzko, S. Wolfram, "Algebraic properties of cellular automata", *Comm. Math. Phys.* 93 (1984) 219–258.
- S. Prime, Damage propagation in elementary cellular automata, github.com/sudodotslashsteph/ca-research (ca-damage-propagation)
- Source for this notebook: github.com/sudodotslashsteph/ca-research (ECAMatrix.wl, MIT licence)
