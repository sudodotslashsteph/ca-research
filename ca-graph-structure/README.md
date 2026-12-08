# CA Graph DataStructure

An alternative to array-based computation, optimized for causal structure analysis.

Every cell of an elementary cellular automaton's spacetime diagram becomes a **node** that knows its time step *t*, field index *f*, value, the 3-bit neighbourhood that produced it, and links to its three parents and two siblings. Causal questions ("which earlier cells actually mattered?") then become graph questions.

## Files

- [`CA-Graph-DataStructure.nb`](CA-Graph-DataStructure.nb): the computational essay (Wolfram notebook). Open it and choose *Evaluation › Evaluate Notebook*.
- [`essay.md`](essay.md): the same essay as plain text, readable on GitHub.
- [`CAGraph.wl`](CAGraph.wl): the package on its own. Load it with ``Get["CAGraph.wl"]``.

## Quick start

```wl
Get["CAGraph.wl"];
g = CAGraphGenerate[30, 60];                 (* Rule 30, 60 steps *)
ArrayPlot[CAValueArray[g]]
CANode[g, {10, 0}]                            (* one node and its attributes *)
CASensitiveParents[g, {10, 0}]                (* parents that, flipped alone, flip this node *)
CAAncestors[g, {40, 0}, True]                 (* backward tracing along sensitive edges *)
CAImpact[g, {10, 2}]                          (* flip a node, recompute, see what changed *)
```

## Main functions

| Function | What it does |
|---|---|
| `CAGraphGenerate[r, T]` | Build the graph for rule *r* from a single seed, steps 0..*T* |
| `CANode`, `CAGeneration`, `CASiblings` | Access nodes, whole generations, neighbours |
| `CAValueArray`, `CAPropertyArray` | Turn values or any node attribute into an array for plotting |
| `CASensitiveParents`, `CACausalDegree` | Strictly causal parent edges and their count |
| `CAAncestors`, `CAReachable`, `CAImpact` | Backward ancestry, forward reachability, recomputed impact of a flip |
| `CAToGraph`, `CAHighlight`, `CATextView` | `Graph` view, highlighted spacetime plots, the original text view |

The graph matches `CellularAutomaton` for all 256 elementary rules (odd rules included, where the background itself evolves). It is meant for exploration at modest *T*, roughly 2 KB per node; for large runs, compute the same relations on demand from a plain array, as [CA Trace Explorer](https://mishmesh.net/notes/ca-trace-explorer/) does.

Steph Prime · design 2025, Wolfram Language port 2026 · MIT licence
