# The bit behind “or more”

## Rule 30's left side, period 64, and one coin flip

*Steph Prime · draft for Wolfram Community (Ruliology) · December 2026*

In the notes to *A New Kind of Science* (p. 871), Stephen Wolfram lists the depths in from the left edge where Rule 30's diagonals, grown from one black cell, first reach periods 2, 4, 8, 16, 32 and 64. They are 3, 8, 29, 400, 87,867, and then **“2,107,985,255 or more”**.

That “or more” is a hedge on a very precise number. This notebook shows where the hedge comes from, proves the part of the claim that can be proved, and reproduces the one bit that decides the rest.

**Short version:**
- Period 64 cannot appear before depth 2,107,985,255. That part is proved.
- It appears *exactly* there if one free bit, at depth 1,420,878,969, is 1. That conditional is proved too.
- An independent billion-step band simulation reads that bit as 1. This part is evidence, not proof.

## 1. Rule 30, seen from its left edge

Measure depth *d* inward from the moving left edge: *a*ₜ(*d*) = *s*ₜ(−*t* + *d*). Rule 30, *s*′ = *p* ⊕ (*q* ∨ *r*), becomes

*a*ₜ₊₁(*d*) = *a*ₜ(*d*−2) ⊕ (*a*ₜ(*d*−1) ∨ *a*ₜ(*d*)).

**Depth *d* never reads a deeper cell.** That one fact drives everything below. Store row *t* as an integer whose bit *d* is *a*ₜ(*d*), and one step becomes three bit operations:

```wl
edgeStep[a_Integer] := BitXor[BitShiftLeft[a, 2], BitOr[BitShiftLeft[a, 1], a]];
rows = NestList[edgeStep, 1, 200];
ca = CellularAutomaton[30, {{1}, 0}, 200];
And @@ Table[Reverse[IntegerDigits[rows[[t + 1]], 2, 2 t + 1]] == ca[[t + 1, 201 - t ;; 201 + t]], {t, 0, 200}]
```

That checks against `CellularAutomaton` for 200 steps. Big-integer arithmetic is fast enough to run 130,000 steps in under a second. We keep 64 consecutive rows from a step that is a multiple of 32:

```wl
T0 = 129920; a = 1; Do[a = edgeStep[a], {T0}];
win = NestList[edgeStep, a, 63];
```

## 2. The doubling depths in one line each

A diagonal (fixed *d*) is eventually periodic. The first depth where rows *t* and *t* + *p* differ is the lowest set bit of their XOR, and the smallest such depth over a window is where period *p* stops being enough:

```wl
firstNotPeriodic[p_] := Min[Table[IntegerExponent[BitXor[win[[k]], win[[k + p]]], 2], {k, 1, 32}]];
firstNotPeriodic /@ {1, 2, 4, 8, 16}
```

The output is {3, 8, 29, 400, 87867}: the first five NKS numbers. Here is the crystal (blue) growing into the chaos (grey):

```wl
crystalBit[d_, t_] := BitGet[win[[Mod[t, 32] + 1]], d];
With[{T = 360}, Module[{rs = NestList[edgeStep, 1, T - 1]},
  ArrayPlot[Table[Module[{on = True, v},
      Table[If[d > 2 t, 4, v = BitGet[rs[[t + 1]], d];
        If[on && v != crystalBit[d, t], on = False]; v + If[on, 0, 2]], {d, 0, 2 T - 1}]], {t, 0, T - 1}],
   ColorRules -> {0 -> RGBColor["#dce8f8"], 1 -> RGBColor["#257de0"], 2 -> RGBColor["#f4f4f4"], 3 -> RGBColor["#3a3a3a"], 4 -> White},
   AspectRatio -> 1/2, ImageSize -> 600, Frame -> False,
   PlotLabel -> "Rule 30 from its left edge: crystal (blue) and chaos (grey), steps 0 to 359"]]]
```

## 3. How one diagonal is made from the two before it

Write each diagonal as its repeating word, indexed by *t* mod *P*. Diagonal *d* obeys *c*(*t*+1) = *u*(*t*) ⊕ (*v*(*t*) ∨ *c*(*t*)), where *u* is diagonal *d*−2 and *v* is diagonal *d*−1. There are two cases:

- **Reset.** If *v* has a 1 anywhere, the OR gate wipes diagonal *d*'s memory there, and its word is completely determined.
- **Integrator.** If *v* is all white, diagonal *d* is a running XOR of *u*. After one period it has flipped by the parity of *u*.
  - Odd parity: the period doubles.
  - Even parity: the period stays, but the word is fixed only up to swapping 0 and 1. That swap is a **free bit**.

Here are depths 392 to 404 over 32 steps. Depth 399 is the all-white stripe, and depth 400 is where period 8 becomes 16:

```wl
simWord[d_, P_] := Table[BitGet[win[[k + 1]], d], {k, 0, P - 1}];
Labeled[Grid[Table[{Style[d, 12, Black, If[d == 399 || d == 400, Bold, Plain]],
     ArrayPlot[{simWord[d, 32]}, Mesh -> True, MeshStyle -> White, Frame -> False, ImageSize -> {520, 18}, AspectRatio -> Full,
      ColorRules -> {0 -> RGBColor["#dce8f8"], 1 -> RGBColor["#257de0"]}]}, {d, 392, 404}],
   Spacings -> {1, 0.2}, Alignment -> {Right, Center}],
 Style["Diagonals 392 to 404 over one 32-step window: 399 is all white, and 400 flips every 8 steps, so its period is 16.", Black, 12], Top]
```

```wl
resetWord[u_, v_] := Module[{P = Length[u], r, c, cur, t},
   r = First@FirstPosition[v, 1] - 1; c = ConstantArray[0, P]; cur = 1 - u[[r + 1]];
   Do[t = Mod[r + i, P]; c[[t + 1]] = cur; cur = BitXor[u[[t + 1]], BitOr[v[[t + 1]], cur]], {i, 1, P}]; c];
integWord[u_, b_, L_] := FoldList[BitXor, b, Table[u[[Mod[t, Length[u]] + 1]], {t, 0, L - 2}]];
```

The reset, the integrator and the two-solutions fact are proved in Lean 4 in the companion file `OrMore.lean`, with no Mathlib and no `sorry`. That file also proves the lemma that makes band simulations sound: once a cell joins the crystal, with everything shallower already on it, it stays on it forever.

## 4. Following the crystal

Start from depths 400 and 401 and build each next diagonal from the two before it. Whenever an even case asks for a free bit, read it from the simulation, and check every word we build against the simulation:

```wl
followCrystal[d0_, dmax_, P0_] := Module[{P = P0, u = simWord[d0 - 2, P0], v = simWord[d0 - 1, P0], c, events = {}, s},
  Do[
   If[Max[v] == 1, c = resetWord[u, v],
    If[OddQ[Total[u]],
     c = integWord[u, 0, 2 P]; If[c =!= simWord[d, 2 P], c = integWord[u, 1, 2 P]];
     AppendTo[events, {d, "doubling", P -> 2 P}]; u = Join[u, u]; v = Join[v, v]; P = 2 P,
     s = simWord[d, P]; c = If[s === integWord[u, 0, P], 0, 1];
     AppendTo[events, {d, "free bit", c}]; c = integWord[u, c, P]]];
   If[c =!= simWord[d, P], Return[{"mismatch", d}, Module]];
   {u, v} = {v, c}, {d, d0, dmax}];
  events];
followCrystal[402, 97000, 16] // TableForm
```

It finds Rowland's 2006 free bits at 53,208 (= 0) and 58,287 (= 1), then the doubling at 87,867, with no mismatch on any of the 96,599 diagonals.

## 5. Out to two billion diagonals

The same recurrence in C (`crystal.c`, in the companion files) follows the period-32 crystal one diagonal at a time. On one core it takes about six minutes. It meets exactly one more all-white diagonal before two billion: depth **1,420,878,969**, with even parity. That's a free bit, and what happens next depends on it:

```wl
Graph[{"87,867\nperiod 32" -> "1,420,878,969\nfree bit",
   "1,420,878,969\nfree bit" -> "bit = 1:\nperiod 64 at\n2,107,985,255",
   "1,420,878,969\nfree bit" -> "bit = 0:\nfree bit at\n3,340,408,060",
   "bit = 0:\nfree bit at\n3,340,408,060" -> "then\n4,989,445,008\n..."},
 VertexLabels -> Placed["Name", Center], VertexLabelStyle -> Directive[Black, 12], EdgeStyle -> GrayLevel[0.4], Background -> White, VertexSize -> 0.6, VertexShape -> Graphics[{RGBColor["#dce8f8"], Disk[]}],
 GraphLayout -> {"LayeredDigraphEmbedding", "Orientation" -> Left}, ImageSize -> 600]
```

So **2,107,985,255 is the earliest any branch allows**. That is the “or more”, and it is now a theorem plus a deterministic computation. The number is exact if and only if the bit is 1.

## 6. Reading the coin

The bit belongs to the chaotic layer at about step 1.877 billion. The trick, from the original field note, is to simulate only a band about 600,000 cells wide that rides along the boundary. Below the band, the crystal is known. Beyond the band, cells have to be invented.

**Can invented cells ever reach the bit?** In the worst case, yes. If we mark every invented cell as unknown and use sound 0/1/unknown logic, the unknowns move toward the boundary at about 0.26 cells per step. No fixed-width band survives 1.9 billion steps that way. Two *random* inventions behave very differently, though. Their differences barely move toward the boundary at all:

```wl
worst = {{175000,186648},{200000,179986},{225000,173768},{250000,167571},{275000,161484},{300000,155294},{325000,148766},{350000,142155},{375000,135371},{400000,129007},{425000,122394},{450000,115986},{475000,109474},{500000,102864},{525000,96287},{550000,90009},{575000,83369},{600000,76834}};
typical = {{175000,191882},{200000,191941},{225000,191803},{250000,191989},{275000,191915},{300000,191820},{325000,191671},{350000,191146},{375000,190971},{400000,190932},{425000,190556},{450000,190361},{475000,190487},{500000,189989},{525000,189834},{550000,190040},{575000,189617},{600000,189668}};
ListLinePlot[{typical, worst}/1000., PlotStyle -> {RGBColor["#257de0"], RGBColor["#f47230"]},
 PlotLegends -> {"two random inventions: first difference", "worst case: first unknown"},
 AxesLabel -> {"step (thousands)", "cells past boundary (thousands)"}, PlotRange -> {0, 220}, ImageSize -> 600,
 PlotLabel -> "A 192,000-cell band: worst case vs typical"]
```

We reran the full computation (`band3.c`) with two different inventions, 600,000 cells wide, from step 0 to 1,878,000,000. That took about 1 h 45 min each.

**Both runs read the bit as 1 at step 1,877,349,420.** After that the band kept passing the free bit along the branch-1 crystal, which it could never do on the wrong branch.

Here's how close the two inventions' disagreement ever came to the boundary:

```wl
repl = {{16,599296},{33,593669},{50,588852},{67,588970},{83,598022},{100,592132},{117,593449},{134,598919},{150,594058},{167,580722},{184,570557},{201,566947},{218,562985},{234,570604},{251,574241},{268,580548},{285,583987},{301,571173},{318,579302},{335,580866},{352,582166},{369,583771},{385,575732},{402,571792},{419,558363},{436,549119},{452,542135},{469,548753},{486,551123},{503,545280},{520,535816},{536,529388},{553,522310},{570,516393},{587,519006},{603,519511},{620,510683},{637,507103},{654,504495},{671,505105},{687,506857},{704,506696},{721,505494},{738,515464},{754,514988},{771,511025},{788,511323},{805,503892},{822,496791},{838,488007},{855,487952},{872,485259},{889,486292},{905,476085},{922,474739},{939,469701},{956,475116},{973,481912},{989,476785},{1006,468061},{1023,471202},{1040,466350},{1056,468212},{1073,466239},{1090,473772},{1107,475522},{1124,475331},{1140,467563},{1157,471212},{1174,464297},{1191,464477},{1207,453864},{1224,452696},{1241,456596},{1258,453734},{1275,455452},{1291,457037},{1308,453126},{1325,448562},{1342,448359},{1358,445610},{1375,446434},{1392,441361},{1409,436107},{1426,429112},{1442,421824},{1459,414463},{1476,416143},{1493,412633},{1509,401302},{1526,399919},{1543,406253},{1560,403638},{1577,398199},{1593,399070},{1610,385663},{1627,393434},{1644,398129},{1660,393593},{1677,385592},{1694,383611},{1711,373421},{1728,369069},{1744,366200},{1761,365934},{1778,361485},{1795,360254},{1811,353478},{1828,350622},{1845,351036},{1862,349864},{1878,346810}};
ListLinePlot[{#[[1]]/1000., #[[2]]/1000.} & /@ repl, PlotStyle -> RGBColor["#257de0"], PlotRange -> {{0, 1.95}, {0, 650}},
 GridLines -> {{1.877349420}, None}, GridLinesStyle -> Directive[RGBColor["#f47230"], Dashed],
 AxesLabel -> {"step (billions)", "lead (thousand cells)"}, ImageSize -> 600,
 PlotLabel -> "Two invented far ends: closest approach 346,810 cells; bit read at the dashed line"]
```

## 7. What is proved, and what isn't

```wl
Grid[{{"Claim", "Status"},
  {"Period 64 cannot appear before depth 2,107,985,255", "Proved: Lean lemmas + deterministic recurrence"},
  {"If the free bit at 1,420,878,969 is 1, period 64 appears at exactly 2,107,985,255", "Proved: same"},
  {"The free bit is 1", "Replicated by a band simulation with two inventions; not a proof"}},
 Frame -> All, Alignment -> Left, Background -> {None, {RGBColor["#dce8f8"]}}, Spacings -> {2, 1}]
```

A full proof of the bit would compute the whole region it depends on exactly. That is about 5 × 10¹⁷ cell updates. It splits naturally into a pipeline of small, restartable depth slices, which makes it a nice target for cheap distributed compute. Maybe later.

**Also in the record:** OEIS A364239 has listed 2,107,985,256 (its depths start at 1) as a(7) since October 2026.

## References

- S. Wolfram, *A New Kind of Science* (2002), notes to chapter 2, p. 871.
- E. Rowland, “Local Nested Structure in Rule 30”, *Complex Systems* 16 (2006), §5.
- M. Brunnbauer, “Diagonals in elementary cellular automaton 30” (2019).
- OEIS A363345 and A364239.
- Companion files: `OrMore.lean`, `crystal.c`, `band3.c`, and outputs.
