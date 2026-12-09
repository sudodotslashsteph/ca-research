# Rule 27, term by term

Counting the terms of one cell's polynomial.

Write one cell of elementary Rule 27 as a polynomial mod 2 (its algebraic normal form) in the starting bits, and count the terms after *t* steps: **1, 4, 9, 12, 25, 28, 57, 60, 121, …** The pattern holds at every time:

- N(2m) = 2^(m+3) − 7 and N(2m+1) = 2^(m+3) − 4, and the degree is t + 2 from t = 2 on.
- **Why:** compare a cell with its right-hand neighbour two steps later. They differ only on a growing pattern of `10` pairs. Every term of that pattern contains a variable the earlier cell never sees, so the counts simply add, and the pattern's own count is a power of 2.
- **Proved twice:** a two-page written proof, and a Lean 4 proof of the counts and the degree for every time.

![The pair pattern for t = 1 to 9](figures/pair-pattern.png)

## Files

- [`Rule27-ANF.nb`](Rule27-ANF.nb): the computational essay (Wolfram notebook). Open it and choose *Evaluation › Evaluate Notebook*; its 13 input cells take about 2 s.
- [`rule27-notebook.md`](rule27-notebook.md): the same essay as plain text, readable on GitHub, with the [figures](figures/).
- [`rule27.pdf`](rule27.pdf) ([source](rule27.md)): the two-page proof.
- [`Rule27Count.lean`](Rule27Count.lean): Lean proof of the term counts (`rule27_counts`, every m) and the degree (`rule27_degree`, every t ≥ 2). Terms and degree are defined by the Möbius recursion on the ANF.
- [`Rule27.lean`](Rule27.lean): a closed form for the cell's value on any configuration of the integer line, and a check that the local rule is Wolfram's Rule 27. [`check_rule27.py`](check_rule27.py) exhausts the short Boolean identities it uses (32 stencils, 768 and 1,024 assignments).

## Check it yourself

Lean 4.14.0, core only (no Mathlib, no `sorry`); elan reads the version from [`lean-toolchain`](lean-toolchain). From this folder:

```sh
lean Rule27Count.lean   # about 10 s
lean Rule27.lean
python3 check_rule27.py
```

Axiom audit (Lean 4.14.0, commit `410fab728470`):

```text
'Rule27Count.rule27_counts' depends on axioms: [propext, Quot.sound]
'Rule27Count.rule27_degree' depends on axioms: [propext, Quot.sound]
'Rule27.centered_forms' depends on axioms: [propext, Quot.sound]
'Rule27.cone_forms' depends on axioms: [propext, Quot.sound]
```

Steph Prime · counts spotted with Gemini · Lean count proof, notebook and checks: Claude (Opus 5.5) · December 2026 · MIT licence
