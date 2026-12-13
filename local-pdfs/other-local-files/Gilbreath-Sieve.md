# Fifteen rows for every prime

## Adding one prime to a sieve, and why its Gilbreath wall holds

*Steph Prime · draft for Wolfram Community (Ruliology) · December 2026*

*In this Markdown copy the pictures are Python previews of the notebook's plots.*

Write down the primes, take absolute differences of neighbors, and repeat. Gilbreath's conjecture says that every row after the first starts with 1. Proth stated it in 1878, and Gilbreath rediscovered it in 1958. Odlyzko checked the first 3.4 × 10¹¹ rows in 1993, and it is still open.

This notebook looks at the same triangle for **sieves** instead of primes. Keep 3, 5, 7 and the odd numbers with no factor 3, 5 or 7. Then sieve by one more prime *r*. The result I like:

> For **every** prime *r* ≥ 41, the triangle is entirely 0s and 1s from row 15 on, and its left edge never leaves {0, 1}. Row 14 still has a 2.

The sieve's period grows with *r*. The depth stays at 15. Lean 4 checks the whole statement, for all *r* at once.

**Short version:**
- **Normalized gaps.** Halve each gap between odd primes and subtract 1. The left column of their difference triangle is the **wall**. Gilbreath's conjecture says exactly that the wall stays in {0, 1}.
- **A 2 can reach the wall.** An artificial sieve sends one 2 down Pascal's triangle mod 2, and it hits the wall at rows 25, 27, 29 and 31.
- **One 1 is a shield.** In a row of 0s, 1s and 2s, the first nonzero entry decides everything: a 1 protects the wall forever.
- **Adding a prime drops defects.** Each number the new prime removes merges two gaps. In the sieve through 7 there are only 48 places a defect can land, and every one dies by row 15.
- **Spacing does the rest.** Removed numbers are at least 2*r* apart, and 16 consecutive old gaps span at most 76. For *r* ≥ 41, no row-15 cell ever sees two defects.

## 1. The triangle and its wall

Start with the odd primes 3, 5, 7, 11, …. Their gaps are even, so I halve them and subtract 1. A twin-prime gap becomes 0, a gap of 4 becomes 1, and so on. Then I take absolute differences of neighbors, row after row. That makes a cellular automaton with integer states: each cell is |*a* − *b*| of the two cells above it. Rows are anchored on the left, so column 0 is the wall.

```wl
normGaps[s_List] := Differences[s]/2 - 1;
diffTriangle[row_List, depth_Integer] := NestList[Abs[Differences[#]] &, row, Min[depth, Length[row] - 1]];
gColors = {-1 -> White, 0 -> RGBColor["#efefef"], 1 -> RGBColor["#84b9f3"], 2 -> RGBColor["#f47230"], _ -> RGBColor["#a8340c"]};
trianglePlot[tri_List, opts___] := ArrayPlot[PadRight[#, Length[First[tri]], -1] & /@ tri, opts,
   ColorRules -> gColors, Mesh -> True, MeshStyle -> GrayLevel[0.92], Frame -> False];
lab[s_] := Style[s, 12, Black];
gLegend = SwatchLegend[{RGBColor["#efefef"], RGBColor["#84b9f3"], RGBColor["#f47230"], RGBColor["#a8340c"]},
   {"0", "1", "2", "3 or more"}, LabelStyle -> Black];
```

Here are the first 64 normalized gaps and their whole triangle. Gray is 0, blue is 1, and orange and red cells are the **excess**, values of 2 or more:

```wl
primeRow = normGaps[Prime[Range[2, 66]]];
Legended[trianglePlot[diffTriangle[primeRow, 63], ImageSize -> 520,
  PlotLabel -> lab["Normalized gaps of the odd primes and their differences"]], gLegend]
```

```wl
Max[First /@ diffTriangle[primeRow, 63]]
```

The wall never leaves {0, 1}, but plenty of excess floats around inside the triangle. Gilbreath's conjecture is the claim that the excess never drifts all the way to the left edge.

**Why 0 and 1 are the right values.** Put 2 back in front of the odd primes and take ordinary differences. From row 2 on, every entry to the right of the classical wall is exactly twice a normalized entry. A classical wall of 1 stays 1 precisely when the normalized cell beside it is 0 or 1. Lean proves this equivalence for any increasing odd sequence starting 3, 5.

## 2. A 2 that reaches the wall

A sieve can break the wall. Take the odd numbers from 3, remove the multiples of 55, and remove the multiples of 19 other than 19 itself:

```wl
artificial = Select[Range[3, 501, 2], Mod[#, 55] != 0 && (Mod[#, 19] != 0 || # == 19) &];
artTri = diffTriangle[normGaps[artificial][[;; 60]], 59];
Legended[trianglePlot[artTri, ImageSize -> 520,
  PlotLabel -> lab["The artificial 55 / 19 sieve: a single 2 rides Pascal's triangle"]], gLegend]
```

![The artificial sieve's triangle](figures/artificial-wall.png)

```wl
Flatten[Position[First /@ artTri, _?(# > 1 &)]] - 1
```

The wall is hit at rows **25, 27, 29 and 31**. Here is why. Every odd number from 3 to 53 survives, so the first 25 gaps are 0. Deleting 57 next to the missing 55 makes the gap from 53 to 59, a **2 in column 25**. The first 1 does not arrive until column 43.

On a row of 0s and 2s, the absolute difference is XOR scaled by 2. So until column 43 matters, the wall at row *t* is 2 exactly when the binomial coefficient C(*t*, 25) is odd:

```wl
Select[Range[0, 42], OddQ[Binomial[#, 25]] &]
```

Every gap in this sieve is at most 2. Among three consecutive odd numbers at most one is a multiple of 55 and at most one a multiple of 19, so one of them survives. From row 43 on, the 1 in column 43 is in every wall cell's window, and the wall is safe forever. The next section explains why one 1 is enough.

## 3. One 1 is a shield

Chase, Hunter and Tao proved a parentage lemma about the prime triangle. Its simplest case is purely about absolute differences:

> If a cell equals the largest value *m* in its starting window, then every entry of that window is 0 or *m*.

To see it for *m* = 2, look at a 2. Its parents must be 0 and 2. Each cell of that parent row is even, so all the grandparents have the same parity, and a difference of 2 forces them to be 0s and 2s. Repeat to the top.

So in a row made of 0s, 1s and 2s, **any window containing a 1 ends in 0 or 1**. If such a row starts with some 0s and then a 1, every wall cell is safe at every depth. If it starts with 0s and then a 2, that 2 reaches the wall, as in the artificial sieve.

```wl
(* for rows whose entries are all 0, 1 or 2 *)
shieldQ[row_List] := With[{first = SelectFirst[row, # > 0 &, 0]}, first < 2];
{shieldQ[normGaps[artificial][[;; 60]]], shieldQ[{0, 0, 1, 2, 2, 0, 2}]}
```

## 4. Sieves are periodic

Now the real object. Keep the sieve primes themselves and remove their other multiples. Past the largest sieve prime, the survivors repeat with period *M*, the product of the sieve primes. So the gap row is a short prefix followed by a block of *P* gaps that repeats forever. For 2, 3, 5, 7 that is a prefix of 3 gaps and a block of 48.

A periodic row can be evolved **exactly**, for the whole infinite line. Keep the prefix and one period. The last cell takes its right neighbor from the start of the period:

```wl
sieveSurvivors[primes_List, n_Integer] := Module[{k = Range[3, n, 2], keep},
   keep = ConstantArray[1, Length[k]];
   Do[keep = keep (Unitize[Mod[k, p]] + 1 - Unitize[k - p]), {p, DeleteCases[primes, 2]}];
   Pick[k, keep, 1]];
sieveRow[primes_List] := Module[{m = Times @@ primes, top = Max[primes], s, pre},
   s = sieveSurvivors[primes, top + m];
   pre = LengthWhile[s, # <= top &];
   <|"Row" -> normGaps[Append[s, s[[pre + 1]] + m]], "Prefix" -> pre, "Period" -> Times @@ (primes - 1)|>];
periodicStep[row_List, pre_Integer] := Append[Abs[Differences[row]], Abs[row[[pre + 1]] - Last[row]]];
runRow[d_Association, maxDepth_Integer : 300] := Module[{row = d["Row"], wall = {}, t = 0},
   While[Max[row] > 1 && t < maxDepth,
    AppendTo[wall, First[row]]; row = periodicStep[row, d["Prefix"]]; t++];
   <|"BinaryDepth" -> t, "WallMax" -> Max[Append[wall, First[row]]], "Period" -> d["Period"]|>];
sieveRun[primes_List] := runRow[sieveRow[primes]];
```

```wl
sieveRun[{2, 3, 5, 7}]
```

The sieve through 7 becomes entirely binary at row 14, and its wall stays in {0, 1}. Here are its first 15 rows, prefix plus one period, so 51 columns that stand for the whole infinite line:

```wl
seven = sieveRow[{2, 3, 5, 7}];
rows7 = NestList[periodicStep[#, seven["Prefix"]] &, seven["Row"], 14];
Legended[ArrayPlot[rows7, ColorRules -> gColors, Mesh -> True, MeshStyle -> GrayLevel[0.92],
  Frame -> False, ImageSize -> 520, PlotLabel -> lab["Sieve through 7: rows 0 to 14, prefix and one period"]], gLegend]
```

![The sieve through 7, rows 0 to 14](figures/sieve-7.png)

Once a row is all 0s and 1s, the absolute difference is XOR with the right neighbor. From there on the triangle is **elementary cellular automaton Rule 102**.

## 5. Adding a prime drops defects

Now add one more prime *r*. It keeps itself and removes its other multiples. Each removed number was a survivor sitting between two gaps of heights *u* and *v*. Removing it merges them into one gap of height *u* + *v* + 1. Everything else just shifts over by one.

So each removed number is a **defect** dropped into the old periodic row. In the sieve through 7 a defect can only land in 48 places, one for each position in the period. Here is a single defect in each of them, with the old row extended forever in both directions:

```wl
tail7 = seven["Row"][[seven["Prefix"] + 1 ;;]];
mergeModel[tail_List, s_Integer, h_Integer] := With[{n = Length[tail]},
   Table[Which[x < 0, tail[[Mod[s + x, n] + 1]],
     x == 0, tail[[Mod[s, n] + 1]] + tail[[Mod[s + 1, n] + 1]] + 1,
     True, tail[[Mod[s + x + 1, n] + 1]]], {x, -h, h}]];
coneRows[tail_List, s_Integer, h_Integer] := With[{tri = NestList[Abs[Differences[#]] &, mergeModel[tail, s, h], h]},
   Table[tri[[t + 1, h + 1 - t ;; h + 1]], {t, 0, h}]];
lifetime[tail_List, s_Integer, h_Integer : 40] := With[{c = coneRows[tail, s, h]},
   1 + Max[-1, Select[Range[0, h], Max[c[[# + 1]]] > 1 &]]];
lifetimes7 = Table[lifetime[tail7, s], {s, 0, 47}]
```

A defect at position 0 can only change cells whose window contains it. At row *t* those are the cells from −*t* to 0, a cone that leans left. `lifetime` is the first row after which that cone holds no excess:

```wl
{Max[lifetimes7], Flatten[Position[lifetimes7, Max[lifetimes7]]] - 1}
```

Every defect is gone by row 15. Positions 19 and 24 are the slowest. They still hold a 2 at row 14. Here are all 48 cones, rows 0 to 16, labeled with their position and lifetime:

```wl
conePlot[s_] := ArrayPlot[PadLeft[#, 17, -1] & /@ coneRows[tail7, s, 16], ColorRules -> gColors,
   Mesh -> True, MeshStyle -> GrayLevel[0.92], Frame -> False, ImageSize -> 90,
   PlotLabel -> Style[ToString[s] <> ": " <> ToString[lifetimes7[[s + 1]]], 10, Black]];
Grid[Partition[conePlot /@ Range[0, 47], 8], Spacings -> {0.5, 0.5}]
```

![The 48 defect cones](figures/defects-48.png)

## 6. Why the depth stops at 15

A cell in row 15 depends on 16 consecutive gaps. Two facts keep those 16 gaps from ever seeing two defects:

- **Removed numbers are far apart.** They are odd multiples *k r* with *k* coprime to 210, so two of them are at least 2*r* apart.
- **Old gaps are short.** Any 16 consecutive gaps of the old row span at most 76:

```wl
Max[Table[Total[2 (RotateLeft[tail7, i][[;; 16]] + 1)], {i, 0, 47}]]
```

For *r* ≥ 41 we have 2*r* ≥ 82 > 76. A window of 16 new gaps then holds at most one merged gap. Each row-15 cell therefore equals either an old cell or a cell of one of the 48 defect pictures. Both are 0 or 1. The first removed number is 11*r*, far beyond the prefix, so the early wall agrees with the old safe wall.

For *r* = 41 the removed numbers are:

```wl
Select[41 Range[2, 40], CoprimeQ[#, 210] &]
```

Row 14 still has a 2. Some removed number *k r* is congruent to 97 modulo 210, by the Chinese remainder theorem, and that is exactly position 19 of the period. So the first binary row is **exactly** 15, for every prime *r* ≥ 41:

```wl
depths = Table[{r, sieveRun[{2, 3, 5, 7, r}]}, {r, Prime[Range[5, 80]]}];
AllTrue[depths, #[[2, "WallMax"]] <= 1 &]
```

```wl
ListPlot[{#[[1]], #[[2, "BinaryDepth"]]} & /@ depths, PlotRange -> {0, 22}, Filling -> Axis,
 AxesLabel -> {lab["added prime r"], lab["first binary row"]}, ImageSize -> 520,
 PlotLabel -> lab["Sieve through 7 plus one prime r: the depth does not grow"],
 GridLines -> {{41}, {15}}, GridLinesStyle -> Directive[GrayLevel[0.8], Dashed]]
```

![First binary row against the added prime](figures/depth-vs-r.png)

Every wall is safe, for the small primes too. The period grows from 480 gaps at *r* = 11 to 19,584 at *r* = 409, but the depth stays at 15 from *r* = 23 on. The exceptions are 13 and 17, at 14, and **19, at 20**.

## 7. When two defects meet

The spike at *r* = 19 is two defects that are too close. The removed numbers 323 = 17 × 19 and 361 = 19² are only 38 apart, well under 76. They both sit in the window behind a 2 at row 19:

```wl
old7 = sieveSurvivors[{2, 3, 5, 7}, 400];
windowTip[removed_List] := Module[{ends = Take[Select[old7, # <= 383 && ! MemberQ[removed, #] &], -21]},
   {First[ends], Last[diffTriangle[normGaps[ends], 19]]}];
windowTip /@ {{323, 361}, {323}, {361}, {}}
```

With both defects the last cell is 2. Restore either one and it drops to 1. Side by side, here is the window behind that cell. Its left edge is column 65 of the sieve, not the wall:

```wl
pairPlot[removed_, title_] := trianglePlot[
   diffTriangle[normGaps[Take[Select[old7, # <= 383 && ! MemberQ[removed, #] &], -21]], 19],
   ImageSize -> 250, PlotLabel -> lab[title]];
Row[{pairPlot[{323, 361}, "remove 323 and 361"], Spacer[20], pairPlot[{361}, "remove 361 only"]}]
```

![Two defects at r = 19](figures/two-defects.png)

The standard sieve always adds the **next** prime *q*, whose first removed number is *q*². Its defects are packed far closer than the spacing argument allows. That is where Gilbreath's conjecture itself lives, and why this notebook does not prove it.

## 8. Infinitely many primes, one safe wall

The argument repeats. After adding *r*, the new sieve is periodic again, with its own binary depth. Choose the next prime large enough, so that its defects are spread out for the new period. One more condition keeps the argument going: once the row is binary, it must never die out to all zeros.

For a periodic row of bits, XOR evolution dies out exactly when the row repeats under a shift by the largest power of two dividing its period. That is the binary core of the classical theorem on Ducci sequences. Choosing each new prime ≡ 3 (mod 4) keeps the test passing at every stage.

```wl
stageReport[primes_List] := Module[{d = sieveRow[primes], run, b, k},
   run = runRow[d];
   b = Mod[d["Row"][[d["Prefix"] + 1 ;;]], 2];
   k = 2^IntegerExponent[d["Period"], 2];
   <|"sieve primes" -> primes, "period" -> d["Period"], "binary depth" -> run["BinaryDepth"],
    "wall max" -> run["WallMax"], "bits persist" -> (b =!= RotateLeft[b, k])|>];
Dataset[stageReport /@ {{2, 3, 5, 7}, {2, 3, 5, 7, 43}, {2, 3, 5, 7, 43, 67}}]
```

The next stage has a period of 9,313,920 gaps and takes a few seconds:

```wl
stageReport[{2, 3, 5, 7, 43, 67, 71}]
```

Every stage has a safe wall, and the depths go 14, 15, 24, 38. Carrying on forever gives an infinite sequence of sieve primes whose wall is safe at every stage, and also in the limit. The limit keeps every prime, and it also keeps **121**, because 11 is never used.

The limit is not the primes, though. It skips 11, 13 and many more, and if the chosen primes grow fast enough it even contains a positive fraction of the odd numbers. It thins out to density zero exactly when the sum of 1/*r* over the chosen primes diverges.

So how fast must the primes grow? Scanning every deletion position of the next stages, up to 1.17 billion of them, the depths continue **44, 52**. The primes the argument needs next go **41, 67, 101, 127, 139**: linear growth, not exponential. Along the way the depth stays close to twice the largest gap between survivors. The construction is therefore not forced to positive density. Whether it reaches density zero is a statement about every stage, though, and needs a proof that the depth stays within a fixed multiple of the largest gap.

## 9. What is proved, and where

**Lean 4.14 with its standard library, no Mathlib, and no axioms beyond the standard three.** The main theorem, for every prime *r* ≥ 41 and every increasing enumeration *e* of the survivors of the sieve by 2, 3, 5, 7 and *r*:

```lean
theorem add_prime {r : Nat} (hp : SievePrime r) (h41 : 41 ≤ r) {e : Nat → Nat}
    (he : Enumerates e (Survives (selected r))) :
    (∀ t, evolve (normalizedGaps e) t 0 ≤ 1) ∧
      ∀ t, (∀ j, evolve (normalizedGaps e) t j ≤ 1) ↔ 15 ≤ t
```

The proof formalizes Section 6 directly: the spacing of removed multiples, the 76-unit span, the reduction of each window to the old row or one of the 48 defect models, and the CRT witness at position 19. Companion files also prove the artificial wall hits, the parentage lemma, the shield, the sieve through 7, the extinction of a single defect in any periodic row whose bits persist, and the reduction from sieve walls to the classical wall.

**Checked numerically, with a written proof.** The same uniform depth for other bases: 27 for the sieve through 11 (*r* ≥ 79), 36 through 13 (*r* ≥ 107), and the infinite construction.

**Measured.** The next stage depths 44 and 52, and a depth between 1.45 and 2.43 times the largest gap in each of 1,019 sieves made of 2, 3, 5, 7 and up to three more primes.

**Not proved.** Gilbreath's conjecture. The standard sieve adds primes too close together for this argument. Whether the limit of the construction can have density zero.

**References**
- F. Proth (1878); N. L. Gilbreath (1958).
- A. M. Odlyzko, "Iterated absolute values of differences of consecutive primes," *Math. Comp.* 61 (1993).
- Z. Chase, Z. Hunter, T. Tao, "Gilbreath's conjecture: a Cramér random model and a deterministic analysis," arXiv:2607.08712 (2026). The parentage lemma is their Lemma 3.8.
- V. Granville, "Piercing Gilbreath's conjecture," arXiv:2607.04166 (2026). Its §2 studies sieve stages and arbitrary orders of sieve primes.
- Ducci sequences: A. Ciamberlini and A. Marengoni (1937); O. Andriychenko and M. Chamberland, "Iterated strings and cellular automata," *Math. Intelligencer* 22 (2000).
