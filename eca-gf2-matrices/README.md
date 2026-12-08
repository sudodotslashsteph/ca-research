# Which matrices make a cellular automaton?

The 256 elementary cellular automata as linear algebra over GF(2) (arithmetic mod 2).

- One fixed 8 × 8 **Sierpinski matrix** turns any rule's lookup table into its polynomial (algebraic normal form). Rule 30 = *p* + *q* + *r* + *qr*.
- Mirror and complement are 8 × 8 and 9 × 9 matrices; their orbits give the 88 equivalence classes.
- For the **16 affine rules**, eight are linear on ordinary rows; use one extra constant coordinate for the other eight. Rule 90 illustrates sparse powers and the Sierpinski triangle.
- The **other 240** are nonlinear on ordinary rows. For Rule 30 the degree is 2 at step 1, then 2t − 1 for t ≥ 2, with a unique top term from t ≥ 3 ([Lean proof](https://github.com/WolframInstitute/Rule30PrizeKit/blob/cc6867c8fe269c04a60db9fce1720ce2dbb563fb/equivalents/Rule30Equivalents/AlgebraicDegree.lean#L569-L583)).
- **Damage:** the baseline Jacobian product gives reachability R over the nonnegative integers and the parity approximation L over GF(2). Actual damage D is computed from two trajectories. See the [classification](../ca-damage-propagation/).
- **Single-flip exactness on the line:** D = L for all times and backgrounds exactly for the 16 affine rules plus Rules 4 and 223. The [two-step certificate](checks/single_flip_two_step.py) distinguishes this result from the sampled mismatch heatmap.

![Rule 90's matrix powers](figures/rule90-powers.png)

![Damage as a product of Jacobians: reach R, linearised damage L, actual damage D](figures/damage-jacobians.png)

## Files

- [`ECA-GF2-Matrices.nb`](ECA-GF2-Matrices.nb): the computational essay (Wolfram notebook). Open it and choose *Evaluation › Evaluate Notebook*. The 256 heatmap values are embedded; evaluating the notebook does not require a checkout.
- [`essay.md`](essay.md): the same essay as plain text, readable on GitHub.
- [`ECAMatrix.wl`](ECAMatrix.wl): the functions on their own. Load with ``Get["ECAMatrix.wl"]``.
- [`figures/`](figures/): PNG exports of the main pictures.
- [`checks/gf2_checks.py`](checks/gf2_checks.py): standard-library Python that reproduces every number in the essay, with two negative controls. Run `python3 checks/gf2_checks.py` from this folder (about 3 s); output saved in [`checks/gf2-output.txt`](checks/gf2-output.txt).
- [`checks/followups.py`](checks/followups.py): the section 8 follow-ups (eventually fixed rules; L versus D for all 256 rules), stdlib, about 2 s. Writes [`checks/mismatch.json`](checks/mismatch.json), the reference data embedded in the notebook.

## Quick start

```wl
Get["ECAMatrix.wl"];
anfPoly[30]                                   (* p + q + r + q r *)
ruleOrbit[30]                                 (* {30, 86, 135, 149} *)
ArrayPlot[gf2Power[ringMatrix[90, 33], 8]]    (* M^8 for Rule 90: two diagonals *)
anfStats[centreANF[30, 6]]                    (* terms and degree of Rule 30's centre cell after 6 steps *)
showTriple[54, damageTriple[54, RandomInteger[1, 81], 41, 35]]
```

Steph Prime · question and direction; computation, notebook and checks with Claude (Opus 5.5), review with Gemini · December 2026 · MIT licence
