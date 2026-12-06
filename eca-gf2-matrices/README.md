# Which matrices make a cellular automaton?

The 256 elementary cellular automata as linear algebra over GF(2) (arithmetic mod 2).

- One fixed 8 × 8 **Sierpinski matrix** turns any rule's lookup table into its polynomial (algebraic normal form). Rule 30 = *p* + *q* + *r* + *qr*.
- Mirror and complement are 8 × 8 and 9 × 9 matrices; their orbits give the 88 equivalence classes.
- For the **16 affine rules**, row *t* = *M*^*t* · row 0, and *M*^*t* factors into almost-empty doubling matrices *M*^(2^*k*). That is the Sierpinski triangle.
- The **other 240 rules** have no matrix on rows. Lifted to product terms, Rule 30's centre cell has degree 2*t* − 1 after *t* steps (checked to *t* = 11).
- **Damage** after one flip is a product of row-dependent Jacobian matrices: over the integers it gives reachability R, mod 2 the linearised damage L, and D = L exactly for affine rules. Links to the [damage-propagation classification](../ca-damage-propagation/).

![Rule 90's matrix powers](figures/rule90-powers.png)

![Damage as a product of Jacobians: reach R, linearised damage L, actual damage D](figures/damage-jacobians.png)

## Files

- [`ECA-GF2-Matrices.nb`](ECA-GF2-Matrices.nb): the computational essay (Wolfram notebook). Open it and choose *Evaluation › Evaluate Notebook*. Every cell runs in a few seconds.
- [`essay.md`](essay.md): the same essay as plain text, readable on GitHub.
- [`ECAMatrix.wl`](ECAMatrix.wl): the functions on their own. Load with ``Get["ECAMatrix.wl"]``.
- [`figures/`](figures/): PNG exports of the main pictures.

## Quick start

```wl
Get["ECAMatrix.wl"];
anfPoly[30]                                   (* p + q + r + q r *)
ruleOrbit[30]                                 (* {30, 86, 135, 149} *)
ArrayPlot[gf2Power[ringMatrix[90, 33], 8]]    (* M^8 for Rule 90: two diagonals *)
anfStats[centreANF[30, 6]]                    (* terms and degree of Rule 30's centre cell after 6 steps *)
showTriple[54, damageTriple[54, RandomInteger[1, 81], 41, 35]]
```

Steph Prime · December 2026 · MIT licence
