Some Notes on Elementary Cellular Automata
-------------------------------------

This repo contains AI-assisted proofs / descriptions of some interesting properties I've explored in the field of CA.

<table>
<tr>
<td width="33%"><a href="./ca-damage-propagation/"><img src="ca-damage-propagation/figures/rule54.png" alt="Rule 54: reached cells and actual damage"></a></td>
<td width="33%"><a href="./eca-gf2-matrices/"><img src="eca-gf2-matrices/figures/rule90-powers.png" alt="Rule 90's matrix powers"></a></td>
<td width="33%"><a href="./eca-gf2-matrices/"><img src="eca-gf2-matrices/figures/damage-jacobians.png" alt="Damage as a product of Jacobians"></a></td>
</tr>
<tr>
<td><sub>Flip one bit in Rule 54: what <i>can</i> be reached stays an interval, while what actually changes gets gaps.</sub></td>
<td><sub>Rule 90 is one matrix. Its powers are just two diagonals, and stacked up they draw the Sierpinski triangle.</sub></td>
<td><sub>Damage as a product of Jacobians: reach R, linear guess L, actual damage D.</sub></td>
</tr>
</table>

## Projects

- [Classifying ECAs by sensitivity to damage when a single cell is flipped](./ca-damage-propagation/) (PDF + Lean proof + Python checks)
- [CA Graph DataStructure: an alternative to array-based computation optimized for causal structure analysis](./ca-graph-structure/) (Wolfram notebook + package)
- [Which matrices make a cellular automaton? The 256 elementary rules as linear algebra over GF(2)](./eca-gf2-matrices/) (Wolfram notebook + package)
- [Rule 27, term by term: counting the terms of one cell's polynomial](./rule27-term-by-term/) (Wolfram notebook + PDF + Lean proof)

## Highlights

Bite-sized results from the projects above. Each one links to where it is shown or proved.

- **One 8 × 8 matrix turns any rule into a polynomial.** Rule 30 is *p* + *q* + *r* + *qr*, mod 2. ([GF(2) essay §2](eca-gf2-matrices/essay.md#2-the-sierpinski-matrix-turns-a-table-into-a-polynomial))
- **Only 16 of the 256 rules are affine.** Their whole evolution is one matrix raised to the power *t*. The other 240 have no such matrix on rows. ([§5](eca-gf2-matrices/essay.md#5-the-16-affine-rules-one-matrix-multiplied-t-times), [§6](eca-gf2-matrices/essay.md#6-the-other-240-rules-no-matrix-on-rows))
- **Rule 30's centre cell blows up fast.** As a polynomial in the starting cells it has 4, 10, 30, 122, 346, 1360, … terms after 1, 2, 3, … steps, and 23,094 after 8. ([§6](eca-gf2-matrices/essay.md#6-the-other-240-rules-no-matrix-on-rows))
- **Reachability is always an interval.** For every centre-permutive rule, the cells a single flip *could* reach form an interval that contains all the cells it actually changes. Proved in Lean. ([interval theorem](ca-damage-propagation/#the-interval-theorem))
- **Only 10 rules agree exactly** on "could change" and "did change" after a single flip: 0, 4, 15, 51, 85, 170, 204, 223, 240, 255. Just 4 and 223 are nonlinear. ([classification](ca-damage-propagation/#classification))
- **Every cell is a node.** Store each spacetime cell with its parents and siblings, and "which earlier cells mattered?" becomes a graph question. ([CA Graph](ca-graph-structure/))
- **Rule 27's polynomial has an exact term count.** One cell has 1, 4, 9, 12, 25, 28, 57, 60, 121, … terms: 2^(m+3) − 7 at even times 2m and 2^(m+3) − 4 at odd times 2m + 1, with degree t + 2. Proved in Lean. ([Rule 27](rule27-term-by-term/))

## Quick links

### Lean proofs

| File | What it proves |
|---|---|
| [`Interval.lean`](ca-damage-propagation/lean/Interval.lean) | `Sensitivity.intervalTheorem`: for any centre-permutive rule, any initial row and one flipped bit, the cells reachable along sensitive edges form an interval at every time, and every actually changed cell lies inside it. `Sensitivity.rule54Interval` applies it to Rule 54. Lean 4.14.0, no Mathlib, standard axioms only ([build output](ca-damage-propagation/lean/build-output.txt)). |
| [`Rule27Count.lean`](rule27-term-by-term/Rule27Count.lean) | `Rule27Count.rule27_counts` and `rule27_degree`: Rule 27's centre cell has 2^(m+3) − 7 ANF terms at time 2m and 2^(m+3) − 4 at time 2m + 1 for every m, and degree t + 2 for every t ≥ 2. Lean 4.14.0, no Mathlib, standard axioms only. |
| [`Rule27.lean`](rule27-term-by-term/Rule27.lean) | `Rule27.centered_forms`: a closed form for Rule 27's cell value at every time t ≥ 2 on any configuration of the integer line; `wolfram_number` checks the rule number. |

Cited, not from this repo: the Rule 30 degree result used in the GF(2) essay is proved in [`AlgebraicDegree.lean`](https://github.com/WolframInstitute/Rule30PrizeKit/blob/cc6867c8fe269c04a60db9fce1720ce2dbb563fb/equivalents/Rule30Equivalents/AlgebraicDegree.lean#L569-L583) (Wolfram Institute Rule 30 Prize Kit).

### Wolfram notebooks

| Notebook | Readable on GitHub | About |
|---|---|---|
| [`CA-Graph-DataStructure.nb`](ca-graph-structure/CA-Graph-DataStructure.nb) | [essay.md](ca-graph-structure/essay.md) | Spacetime cells as a causal graph: ancestry, reachability, flip impact |
| [`ECA-GF2-Matrices.nb`](eca-gf2-matrices/ECA-GF2-Matrices.nb) | [essay.md](eca-gf2-matrices/essay.md) | The 256 rules as linear algebra over GF(2): polynomials, symmetries, damage |
| [`Rule27-ANF.nb`](rule27-term-by-term/Rule27-ANF.nb) | [rule27-notebook.md](rule27-term-by-term/rule27-notebook.md) | Rule 27's term counts, the two-steps-later comparison and its pattern of pairs |

### Wolfram Language packages

Load either one with `Get["<file>.wl"]`.

| Package | Main functions |
|---|---|
| [`CAGraph.wl`](ca-graph-structure/CAGraph.wl) | `CAGraphGenerate`, `CASensitiveParents`, `CAAncestors`, `CAReachable`, `CAImpact`, `CAToGraph`, `CAHighlight` |
| [`ECAMatrix.wl`](eca-gf2-matrices/ECAMatrix.wl) | `anfPoly`, `ruleOrbit`, `ringMatrix`, `gf2Power`, `centreANF`, `damageTriple`, `showTriple` |

### Papers, checks and explorers

| What | Run from its folder |
|---|---|
| [Damage propagation PDF](ca-damage-propagation/damage-propagation.pdf) (6 pages) and [companion ZIP](ca-damage-propagation/companion.zip) | |
| [Damage classification checks](ca-damage-propagation/checks/): the 32 / 76 / 10 rule counts and 404 certificates | `python3 checks/classification.py` |
| [GF(2) essay checks](eca-gf2-matrices/checks/): every number in the essay, with negative controls | `python3 checks/gf2_checks.py` |
| [Rule 27 proof PDF](rule27-term-by-term/rule27.pdf) (2 pages) and [identity check](rule27-term-by-term/check_rule27.py) | `python3 check_rule27.py` |
| [Interactive damage explorer](ca-damage-propagation/docs/gemini-claim-audit/eca_damage_propagation_claim_audit_interactive_explorer.html) (HTML) | download and open in a browser |

All Python checks use only the standard library.

## Changelog

- **2026-12-09**: Added [Rule 27, term by term](./rule27-term-by-term/), a Wolfram notebook, two-page proof and Lean proofs of the term counts and degree.
- **2026-12-08**: Added [Which matrices make a cellular automaton?](./eca-gf2-matrices/), a Wolfram notebook and the `ECAMatrix.wl` package.
- **2026-12-06**: Added [CA Graph DataStructure](./ca-graph-structure/), a Wolfram notebook and the `CAGraph.wl` package.
- **2026-12-05**: First release: the [damage propagation](./ca-damage-propagation/) paper, Lean interval theorem, classification checks and interactive explorer.

## About the author
I have a Comp Sci B.S. - but I am more on the practical side of things vs theoretical. So AI assistance from multiple models (OpenAI Astra 6, Claude Opus 5.5, Gemini Argon and Neon) has been utilized to present these findings in a way that I hope will be parseable by others.

If it's cool to you, I have a website with some posts on CA too: https://mishmesh.net
