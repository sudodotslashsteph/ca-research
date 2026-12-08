# CA Graph DataStructure

## An alternative to array-based computation, optimized for causal structure analysis

*Steph Prime · draft for Wolfram Community (Ruliology) · December 2026*

The usual way to compute an elementary cellular automaton is an array: row *t* is a list of bits, and row *t*+1 is computed from it. That is the right tool for speed. But many of the questions I care about are not "what is the pattern?" but "**what caused this cell?**" and "**which earlier cells actually mattered?**". Those are questions about edges, not about rows.

So in 2025 I designed a small data structure where every cell of the spacetime diagram is a **node** that knows its time step *t*, its field index *f*, its value, the 3-bit neighbourhood that produced it, and direct links to its three parents and two siblings. This notebook ports that design (originally specified for TypeScript) to the Wolfram Language, checks it against `CellularAutomaton` for all 256 rules, and shows the kinds of causal questions it makes easy.

Along the way I'll be honest about which parts of the original design turned out to be degenerate, and what replaced them.

## 1. The structure

Formally, the graph is *G* = (*V*, E_parent, E_sibling). Each node is a tuple *v* = (*t*, *f*, *σ*, *r*, *φ*) with *t* ≥ 0, |*f*| ≤ *t* (the light cone of a single seed), state *σ* ∈ {0, 1}, rule number *r*, and derived attributes *φ*:

- **isCenter**: *f* = 0
- **producedBy**: 4·*σ*(left parent) + 2·*σ*(middle parent) + *σ*(right parent), so the node's value is bit producedBy of *r*
- **isImplied**: the node stands for the default background rather than computed content
- **isMarkable**: at least one parent is not implied
- **isParent**: at least one child is markable
- **expansionStabilityCounter (ESC)**: on the left half, one more than the ESC of the right (inward) parent when that parent is 1; on the right half, the mirror image; otherwise 0

Parents outside the stored generation are treated as implied nodes carrying the background value.

The implementation stores nodes in an `Association` keyed by {*t*, *f*}, so parent and sibling links are O(1) key lookups rather than object pointers.

```wl
ClearAll["CA*", "ca*"];

caRuleBit[r_Integer, code_Integer] := BitGet[r, code];
caInCone[{t_, f_}] := Abs[f] <= t;
(* background row value at each step: 0 for even rules; odd rules turn 000 into 1, so it can flicker *)
caBackground[r_, T_] := NestList[caRuleBit[r, 7 #] &, 0, T];

CAGraphGenerate[r_Integer /; 0 <= r <= 255, T_Integer?NonNegative] := Module[
  {nodes = <||>, bg = caBackground[r, T], get, pl, pm, pr, code, esc},
  (* a parent outside generation t-1 is an implied node carrying the background value *)
  get[t_, f_] := Lookup[nodes, Key[{t, f}],
    <|"t" -> t, "f" -> f, "Value" -> bg[[t + 1]], "IsImplied" -> True, "ESC" -> 0, "Virtual" -> True|>];
  nodes[{0, 0}] = <|"t" -> 0, "f" -> 0, "Value" -> 1, "Rule" -> r,
     "IsCenter" -> True, "IsImplied" -> False, "IsMarkable" -> False,
     "ProducedBy" -> 0, "ESC" -> 0, "Parents" -> {}|>;
  Do[
   pl = get[t - 1, f - 1]; pm = get[t - 1, f]; pr = get[t - 1, f + 1];
   code = 4 pl["Value"] + 2 pm["Value"] + pr["Value"];
   esc = Which[
     f == 0, 0,
     f < 0, If[pr["Value"] == 1 && ! pr["IsImplied"], pr["ESC"] + 1, 0],
     True, If[pl["Value"] == 1 && ! pl["IsImplied"], pl["ESC"] + 1, 0]];
   nodes[{t, f}] = <|"t" -> t, "f" -> f, "Value" -> caRuleBit[r, code], "Rule" -> r,
     "IsCenter" -> f == 0,
     "IsImplied" -> Abs[f] >= 2 t + 1,                 (* exactly as in the 2025 spec *)
     "IsMarkable" -> AnyTrue[{pl, pm, pr}, ! #["IsImplied"] &],
     "ProducedBy" -> code, "ESC" -> esc,
     "Parents" -> {{t - 1, f - 1}, {t - 1, f}, {t - 1, f + 1}}|>,
   {t, 1, T}, {f, -t, t}];
  nodes = Association@KeyValueMap[
     #1 -> Append[#2, "IsParent" -> AnyTrue[{#1 + {1, -1}, #1 + {1, 0}, #1 + {1, 1}},
          TrueQ[Lookup[nodes, Key[#], <||>]["IsMarkable"]] &]] &, nodes];
  CAGraphData[<|"Rule" -> r, "T" -> T, "Background" -> bg, "Nodes" -> nodes|>]];

CANode[CAGraphData[d_], {t_, f_}] := d["Nodes"][{t, f}];
CAGeneration[CAGraphData[d_], t_] := Table[d["Nodes"][{t, f}], {f, -t, t}];
CASiblings[CAGraphData[d_], {t_, f_}] := Select[{{t, f - 1}, {t, f + 1}}, caInCone];

CAValueArray[CAGraphData[d_]] := With[{T = d["T"]},
   Table[If[Abs[f] <= t, d["Nodes"][{t, f}]["Value"], d["Background"][[t + 1]]], {t, 0, T}, {f, -T, T}]];
CAPropertyArray[CAGraphData[d_], prop_, outside_: 0] := With[{T = d["T"]},
   Table[If[Abs[f] <= t, d["Nodes"][{t, f}][prop], outside], {t, 0, T}, {f, -T, T}]];

(* which parents, flipped alone, would flip this node?  {left, middle, right} *)
caSensitive[r_, code_] := Table[caRuleBit[r, code] != caRuleBit[r, BitXor[code, 2^k]], {k, {2, 1, 0}}];
CASensitiveParents[CAGraphData[d_], {t_, f_}] /; t > 0 && Abs[f] <= t :=
  Select[Pick[{{t - 1, f - 1}, {t - 1, f}, {t - 1, f + 1}},
     caSensitive[d["Rule"], d["Nodes"][{t, f}]["ProducedBy"]]], caInCone];
CASensitiveParents[_, _] := {};

(* backward: all ancestors, or only those joined by sensitive edges *)
CAAncestors[g_CAGraphData, {t_, f_}, sensitiveOnly_: False] := Module[{front = {{t, f}}, all = {{t, f}}},
  While[front =!= {} && front[[1, 1]] > 0,
   front = Union @@ (If[sensitiveOnly, CASensitiveParents[g, #],
          Select[{# + {-1, -1}, # + {-1, 0}, # + {-1, 1}}, caInCone]] & /@ front);
   all = Join[all, front]];
  all];

(* forward: cells reachable from a source node along sensitive edges *)
CAReachable[g : CAGraphData[d_], src_: {0, 0}] := Module[{reach = {src}, cur = {src}},
  Do[cur = Select[Table[{t, f}, {f, -t, t}], IntersectingQ[CASensitiveParents[g, #], cur] &];
   reach = Join[reach, cur], {t, src[[1]] + 1, d["T"]}];
  reach];

CAToGraph[g : CAGraphData[d_], Tmax_: 6] := Module[{verts, edges, sens},
  verts = Flatten[Table[{t, f}, {t, 0, Tmax}, {f, -t, t}], 1];
  edges = Flatten[Table[DirectedEdge[#, {t, f}] & /@ Select[{{t - 1, f - 1}, {t - 1, f}, {t - 1, f + 1}}, caInCone],
     {t, 1, Tmax}, {f, -t, t}]];
  sens = Flatten[Table[DirectedEdge[#, {t, f}] & /@ CASensitiveParents[g, {t, f}], {t, 1, Tmax}, {f, -t, t}]];
  Graph[verts, edges,
   VertexCoordinates -> ({#[[2]], -#[[1]]} & /@ verts),
   VertexStyle -> (# -> If[d["Nodes"][#]["Value"] == 1, Black, White] & /@ verts),
   VertexSize -> 0.35,
   EdgeStyle -> Join[(# -> Directive[Red, Thick] & /@ sens), (# -> GrayLevel[0.8] & /@ Complement[edges, sens])],
   ImageSize -> 500]];

CAHighlight[g : CAGraphData[d_], cells_, color_: Red] := With[{T = d["T"], arr = CAValueArray[g]},
  ArrayPlot[arr, ColorRules -> {1 -> GrayLevel[0.75], 0 -> White},
   Epilog -> {color, Opacity[0.7], Rectangle[{#[[2]] + T, T - #[[1]]}, {#[[2]] + T + 1, T - #[[1]] + 1}] & /@ cells},
   Frame -> False, ImageSize -> 400]];

CATextView[CAGraphData[d_], Tmax_] := Column[Table[
    StringJoin["t=", IntegerString[t, 10, 2], ": ", StringRepeat[" ", Tmax - t],
     Table[With[{n = d["Nodes"][{t, f}]}, Which[
        n["IsImplied"], If[n["Value"] == 1, "I", "\[CenterDot]"],
        n["IsMarkable"], If[n["Value"] == 1, "\:2588", " "],
        True, If[n["Value"] == 1, "\:2593", "\:2591"]]], {f, -t, t}]], {t, 0, Tmax}],
   BaseStyle -> {FontFamily -> "Courier New"}];

CAGenerationStats[g_CAGraphData, t_] := With[{gen = CAGeneration[g, t]},
  <|"t" -> t, "Total" -> Length[gen], "Active" -> Count[gen, _?(#["Value"] == 1 &)],
   "Implied" -> Count[gen, _?(#["IsImplied"] &)], "Markable" -> Count[gen, _?(#["IsMarkable"] &)],
   "Parent" -> Count[gen, _?(#["IsParent"] &)],
   "Density" -> N[Count[gen, _?(#["Value"] == 1 &)]/Length[gen]]|>];

CAMarkableWidth[g_CAGraphData, t_] := With[{m = Select[CAGeneration[g, t], #["IsMarkable"] &][[All, "f"]]},
   If[m === {}, 0, Max[m] - Min[m] + 1]];

(* number of strictly causal parents of a node (0-3), counting implied parents at the edges too *)
CACausalDegree[CAGraphData[d_], {t_, f_}] /; t > 0 := Count[caSensitive[d["Rule"], d["Nodes"][{t, f}]["ProducedBy"]], True];
CACausalDegree[_, _] := 0;

(* flip one node and recompute everything downstream of it; returns the cells whose value changed *)
CAImpact[CAGraphData[d_], {t0_, f0_}] := Module[{T = d["T"], r = d["Rule"], bg = d["Background"], v, val},
  v = Association[KeyValueMap[#1 -> #2["Value"] &, d["Nodes"]]];
  v[{t0, f0}] = 1 - v[{t0, f0}];
  val[t_, f_] := Lookup[v, Key[{t, f}], bg[[t + 1]]];
  Do[v[{t, f}] = BitGet[r, 4 val[t - 1, f - 1] + 2 val[t - 1, f] + val[t - 1, f + 1]], {t, t0 + 1, T}, {f, -t, t}];
  Select[Keys[v], v[#] =!= d["Nodes"][#]["Value"] &]];
```

## 2. Does it compute the right automaton?

Before trusting any analysis, compare the graph's values with `CellularAutomaton` for **every** elementary rule. One subtlety: for odd rules, 000 → 1, so the "empty" background itself evolves (it can flicker 0, 1, 0, 1, …). The original design assumed implied parents are always 0, which is only right for the 128 even rules. Here implied parents carry the evolving background, and all 256 rules agree:

```wl
Select[Range[0, 255],
  CAValueArray[CAGraphGenerate[#, 30]] =!= CellularAutomaton[#, {{1}, 0}, {30, {-30, 30}}] &]
```

An empty list means no rule disagrees.

## 3. Looking at the graph

Rule 30 for 60 steps, built as a graph and drawn from the graph's own values:

```wl
g30 = CAGraphGenerate[30, 60];
ArrayPlot[CAValueArray[g30], ImageSize -> 450]
```

The same thing as an actual `Graph` for the first six steps. Each vertex is a node {*t*, *f*}; each directed edge is a parent link. Red edges are **sensitive**: flipping that parent alone would flip the child (section 5).

```wl
CAToGraph[CAGraphGenerate[30, 6], 6]
```

A single node, with everything it knows about itself, and its siblings:

```wl
{Dataset[CANode[g30, {10, 0}]], CASiblings[g30, {10, 0}]}
```

## 4. The original flags, and what they actually mark

Here is a direct port of the original text view, using the symbols from the 2025 docs (█ markable 1, blank markable 0, ▓/░ non-markable 1/0, I/· implied):

```wl
CATextView[CAGraphGenerate[30, 12], 12]
```

Only the seed is non-markable, and nothing is implied. Per-generation counts make it explicit:

```wl
Dataset[Table[CAGenerationStats[g30, t], {t, 0, 10}]]
```

This is a consequence of the definitions, not of Rule 30. **isImplied** was written as |*f*| ≥ 2*t* + 1, but stored nodes all satisfy |*f*| ≤ *t*, so no stored node is ever implied. The only implied nodes are the out-of-cone "padding" parents at the two edges. Every node at *t* ≥ 1 has at least one in-cone parent, so **isMarkable** is true for all of them, and **isParent** is true for every node except the last generation. As a result the markable width is always the full light cone:

```wl
Union[Table[CAMarkableWidth[g30, t] == 2 t + 1, {t, 1, 60}]]
```

So the original flags mark the **light cone**, not any internal boundary. I've kept them exactly as specified so the port stays faithful. The next section replaces them with a per-edge quantity that does carry information.

ESC is kept too. Along each edge of Rule 30 it simply counts *t* (the edges are solid 1s); inside the cone it measures runs of 1s along the outward diagonals:

```wl
ArrayPlot[CAPropertyArray[g30, "ESC"], ColorFunction -> "SunsetColors", PlotLegends -> Automatic, ImageSize -> 450]
```

## 5. Causal structure: which parents actually matter?

Every node has three parents, but not every parent influences it. A parent edge is **sensitive** (strictly causal) if flipping that parent alone, holding the other two fixed, flips the child. Fraction of the 8 neighbourhoods in which each parent (left, middle, right) is sensitive:

```wl
Grid[Prepend[Table[{r, Sequence @@ (Total[Table[Boole[caSensitive[r, c]], {c, 0, 7}]]/8)}, {r, {30, 90, 110, 54, 184}}],
  {"rule", "left", "middle", "right"}], Frame -> All]
```

Rule 30 is new = left ⊕ (middle ∨ right). The left parent sits outside the OR, so it is always sensitive; the middle matters only when the right is 0, and vice versa. Counting sensitive parents gives each node a **causal degree**, and for Rule 30 that degree obeys an exact identity, degree = 3 − *q* − *r*, where *q* and *r* are the middle and right parent values. The graph confirms it on every node:

```wl
AllTrue[Flatten[Table[{t, f}, {t, 1, 60}, {f, -t, t}], 1],
 With[{c = CANode[g30, #]["ProducedBy"]}, CACausalDegree[g30, #] == 3 - BitGet[c, 1] - BitGet[c, 0]] &]
```

```wl
ArrayPlot[CAPropertyArray[g30, "ProducedBy", None] /. c_Integer :> 3 - BitGet[c, 1] - BitGet[c, 0],
 ColorRules -> {3 -> Orange, 2 -> Darker[Cyan], 1 -> GrayLevel[0.25], None -> White}, ImageSize -> 450]
```

**Backward.** The full past light cone of the centre cell at *t* = 40 (blue), versus only the ancestors joined to it by chains of sensitive edges (red):

```wl
g40 = CAGraphGenerate[30, 40];
{all, sens} = {CAAncestors[g40, {40, 0}], CAAncestors[g40, {40, 0}, True]};
{Length[all], Length[sens]}
```

```wl
Row[{CAHighlight[g40, all, Blue], CAHighlight[g40, sens, Red]}, "  "]
```

**Forward.** Pick any node, follow sensitive edges forward (blue), and compare with what really changes when that node is flipped and everything downstream is recomputed (orange):

```wl
src = {10, 2};
{reach, impact} = {CAReachable[g40, src], CAImpact[g40, src]};
{Length[reach], Length[impact], Length[Intersection[reach, impact]]}
```

```wl
Row[{CAHighlight[g40, reach, Blue], CAHighlight[g40, impact, Orange]}, "  "]
```

Here every changed cell is reachable, but only about half of the reachable cells actually change. A sensitive path says a change *can* propagate, not that it will: when two changed parents meet, their effects can cancel. The reverse also happens. Flip the seed itself, and some cells change with no single sensitive path reaching them, because two changed parents act jointly:

```wl
Length[Complement[CAImpact[g40, {0, 0}], CAReachable[g40, {0, 0}]]]
```

When the two sets agree, and for which rules that's guaranteed, is the subject of a separate notebook on damage propagation.

## 6. Graph or array?

Each node here is an `Association` with about a dozen fields (roughly 2 KB per node), and a graph to step *T* holds (*T* + 1)² nodes. This is a structure for exploration at modest *T*, not a replacement for `CellularAutomaton`:

```wl
Table[{T, First[AbsoluteTiming[CAGraphGenerate[30, T];]], ByteCount[CAGraphGenerate[30, T]]}, {T, {50, 100, 200}}] //
  Prepend[{"T", "seconds", "bytes"}] // Grid[#, Frame -> All] &
```

The original design notes already pointed to the fix for large *T*: store indices instead of object references, and compute attributes on demand. My browser tool, CA Trace Explorer, does exactly that: it keeps a flat array of states and computes each node's sensitive-parent mask only when asked. The same idea in one line of Wolfram Language reproduces the graph's causal degrees from a plain `CellularAutomaton` array:

```wl
arr = ArrayPad[CellularAutomaton[30, {{1}, 0}, {60, {-60, 60}}], {{0, 0}, {1, 1}}];
degArr = Table[If[Abs[f] <= t, Count[caSensitive[30, FromDigits[arr[[t, 61 + f ;; 63 + f]], 2]], True], 0], {t, 1, 60}, {f, -60, 60}];
degArr === Table[If[Abs[f] <= t, CACausalDegree[g30, {t, f}], 0], {t, 1, 60}, {f, -60, 60}]
```

So the graph is the *specification*: it makes every causal relation an explicit, inspectable object. The array version is the *implementation* you reach for once you know which relation you need.

## 7. What changed from the 2025 design

- **Odd rules.** The original treated out-of-cone parents as 0, which is wrong for the 128 odd rules, where the background evolves. Implied parents now carry the background value, and all 256 rules match `CellularAutomaton`.
- **isImplied / isMarkable / isParent.** Kept as written, but as section 4 shows they reduce to "outside / inside the light cone".
- **Sensitive edges and causal degree.** Added, using the same strict-causation test as CA Trace Explorer. They take over from the flags as the structure's causal annotation: a per-edge, per-node record of which parents mattered.
- **Tracing.** Backward ancestry (all or sensitive-only), forward reachability from any node, and recomputed impact of flipping any node.

## References

- S. Wolfram, *A New Kind of Science*, Wolfram Media (2002).
- S. Prime, CA Trace Explorer, mishmesh.net/notes/ca-trace-explorer/
- Source for this notebook: github.com/sudodotslashsteph/ca-research (CAGraph.wl, MIT licence)
