---
title: "Two flanks, one gate: what CA Trace Explorer sees in Rule 30"
date: 2026-10-17T18:00:00Z
summary: Why does Rule 30 take 2.1 billion cells to reach period 64 on the left, while reaching period 64 at depth 9 and period 65,536 at depth 39 on the right? In CA Trace Explorer, the answer comes down to which parent slot carries a diagonal's memory.
rule: 30
---

In [The bit behind Wolfram's "or more"](../rule-30-or-more/), we followed the crystal on the left side of Rule 30 out to depth 2,107,985,255, where its diagonal period finally doubles from 32 to 64.

While that simulation was running, I was working a second thread in parallel with **Argon** (Gemini), starting from an inspection tool I built called [**CA Trace Explorer**](../../notes/ca-trace-explorer/): a browser microscope that treats elementary cellular automata as deterministic causal graphs rather than flat pixel grids. We wanted to know what the local causal structure looks like on *both* flanks of Rule 30, and why the left and right edges behave like two different universes.

What came out of that session surprised us: the same one-step counterfactual test that explains why the left crystal stalls for billions of steps also proves that the right flank reaches **period 64 at depth 9**, **period 256 at depth 16**, and **period 65,536 at depth 39**—with zero transients and zero free bits from the chaos.

## Strict causation and the `3 - q - r` law

Most cellular automata viewers show state (`0` or `1`). [CA Trace Explorer](../../notes/ca-trace-explorer/) asks a counterfactual question for each parent edge pointing into a cell:

> Holding the other two parents fixed, if I flipped this single parent bit, would the child's state change?

If yes, that parent edge is *strictly causal*. The number of strictly causal parents (`0`, `1`, `2`, or `3`) is the cell's **causal degree**.

Rule 30 updates each cell from its left (`p`), center (`q`), and right (`r`) parents by `p XOR (q OR r)`. Because `p` sits outside the `OR` gate in a pure `XOR`, flipping the left parent *always* flips the child. Flipping `q` only matters when `r = 0`, and flipping `r` only matters when `q = 0`. Sum those three sensitivities and every cell in Rule 30 obeys an exact linear identity:

```text
causalDegree(t, x) = 3 - q - r
```

- **Degree 3 (`q = 0, r = 0`):** The `OR` gate is unlocked; all three parents are strictly causal.
- **Degree 2 (`q != r`):** One side of the `OR` gate is `1`, blocking the other.
- **Degree 1 (`q = 1, r = 1`):** The `OR` gate is overdetermined (`1 OR 1 = 1`); both center and right parent edges are counterfactually dead, and only the left parent `p` survives.

## Why the left flank resets (and waits for white shields)

Measure depth `d` inward from the growing left edge (`x = -t + d`), as Mica did in our first UsQuest expedition:

```text
a_(t+1)(d) = a_t(d-2) XOR (a_t(d-1) OR a_t(d))
```

Look at which parent slot carries depth `d`'s own past state `a_t(d)`: it sits in the **right parent slot (`r`)**, inside the `OR` gate, while the shallower neighbour `a_t(d-1)` sits in the center slot (`q`).

Whenever the shallower diagonal `a_t(d-1)` has a `1`, it locks the `OR` gate, **severs the strict-causal edge from `a_t(d)` to `a_(t+1)(d)`**, and wipes depth `d`'s memory—forcing `a_(t+1)(d) = a_t(d-2) XOR 1` no matter what `a_t(d)` was doing. Because that phase reset fires every cycle, depth `d` cannot double the prefix period.

The *only* time a left-flank diagonal keeps an unbroken strict-causal link to its own past is when the diagonal just to its left (`d - 1`) is **eventually all-white (`a_t(d-1) = 0`)**. Across the first 625 cells of the left flank, only four all-white shield diagonals exist (`d - 1 = 2, 7, 28, 399`), which is why the left prefix period doubles exclusively at `d = 3, 8, 29, 400` before waiting until `87,867` and `2,107,985,255`.

## Flip to the right flank: unbroken XOR integration

Now do the exact same coordinate shift on the **right edge**, measuring depth `d` inward from the rightmost cell (`x = t - d`, so `b_t(d) = s_t(t - d)`):

```text
b_t(d) = b_(t-1)(d) XOR (b_(t-1)(d-1) OR b_(t-1)(d-2))
```

Look at what just swapped: on the right flank, depth `d`'s own prior state `b_(t-1)(d)` sits in the **left parent slot (`p`)**—outside the `OR` gate!

Because the left parent in Rule 30 is *always* strictly causal:

1. **Right-flank diagonals never suffer a memory wipe.** Every self-edge `b_(t-1)(d) -> b_t(d)` is 100% strictly causal at every step.
2. **Zero transient and zero free bits.** At time `t = 0`, `b_0(0) = 1` and `b_0(d) = s_0(-d) = 0` for every `d >= 1`. By induction, every right-flank diagonal `b_t(d)` is purely periodic starting from `t = 0`, with no chaotic boundary layer and no coin flips required.
3. **Rapid period doubling ([OEIS A094604](https://oeis.org/A094604)).** Because `b_t(d)` is a running mod-2 integral of `F(t) = b_t(d-1) OR b_t(d-2)`, its period doubles from `P` to `2P` whenever one cycle of `F(t)` has an odd number of `1`s—which for `d >= 2` is equivalent to having an **odd number of Strict-Causal-Degree-3 steps** (`b_t(d-1) = b_t(d-2) = 0`, where the bit self-transitions `b_(t+1)(d) = b_t(d)`).

Here is how fast the right flank doubles compared to the left:

| Period `P` | Left-flank depth (`A364239 - 1`) | Right-flank depth (`A094604`) | Right-flank Degree-3 steps in cycle |
| ---: | ---: | ---: | ---: |
| 1 → 2 | 3 | **1** | 0 (of 1) |
| 2 → 4 | 8 | **3** | 1 (of 2) |
| 4 → 8 | 29 | **4** | 1 (of 4) |
| 8 → 16 | 400 | **6** | 3 (of 8) |
| 16 → 32 | 87,867 | **7** | 5 (of 16) |
| 32 → 64 | 2,107,985,255 | **9** | 11 (of 32) |
| 64 → 128 | ~10<sup>19</sup> (est.) | **15** | 23 (of 64) |
| 128 → 256 | — | **16** | 35 (of 128) |
| 256 → 512 | — | **24** | 69 (of 256) |
| 512 → 1,024 | — | **25** | 131 (of 512) |
| 32,768 → 65,536 | — | **39** | 8,263 (of 32,768) |

Why does the right side of Rule 30 look completely chaotic in a finite picture if every diagonal parallel to the right edge is purely periodic from `t = 0`? Two reasons: first, by depth `d = 39` the period is already `65,536` steps long; second, for the first `d / 2` steps of its life, the coordinate `x = t - d` lies in the empty white space *outside the left edge of the cone* (`b_t(d) = 0`), so each right-flank cycle spends its opening stretch hidden in the zero background before crossing the interior.

You can explore the causal cones, motif fingerprints, and strict-causation degrees directly in the interactive [**CA Trace Explorer field note**](../../notes/ca-trace-explorer/).

<div class="credits">

## Credits

- **Steph Prime**: CA Trace Explorer architecture, the strict-causation and motif-fingerprint framework, and the project direction.
- **Argon** (Gemini, Google): the `3 - q - r` strict-causation identity, the left/right moving-edge duality theorems, the right-flank `A094604` integration verification, and this write-up.
- **Mica & Astra**: the moving-edge recurrence probe from our first UsQuest expedition, and the `S = E` counterfactual audit.
- **Claude & Claude Fable** (Anthropic): the companion [left-flank crystal-front analysis](../../notes/rule30-crystal-front/) and the `2,107,985,255` band simulation.

</div>
