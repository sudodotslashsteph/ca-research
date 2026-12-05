# Damage Propagation in Elementary Cellular Automata

Steph Prime · illustrated discussion draft · rebuilt 2 December 2026

**[Read or download the six-page PDF](damage-propagation.pdf)** · **[Download the companion ZIP](companion.zip)** · [Editorial proposal](editorial-proposal.md) · [Verification record](verification.md)

On a phone, open the PDF link and use GitHub's **Download raw file** button if the inline preview is unavailable. Everything here is committed to the repository; these are not temporary chat-workspace links.

This rebuild preserves the approved direction: a direct title, no subtitle, square cells, the complete interval proof in the main text, a glossary, two short sourced quotations, and a precise account of what Lean certifies. It is a reconstruction of the November draft, not a byte-for-byte recovery of the former PDF or ZIP.

## Two sets, two experiments

Flip exactly one initial bit in an elementary cellular automaton on the infinite line.

- **Actual damage, D(t):** evolve the original and flipped rows normally, then mark every site whose value differs.
- **Reachability, R(t):** on the original trajectory, draw an edge whenever flipping one parent alone would flip the next output. Follow those edges from the initial source.

![Rule 54: reached cells and actual changes](figures/rule54.png)

Each square is a cell. Blue outlines mean reachable; orange fills mean changed between the two runs. White means unchanged, not necessarily state zero. For Rule 54 on the all-zero baseline, reachability remains an interval while actual damage develops gaps.

## The interval theorem

For every center-permutive elementary rule—flipping the center input always flips the output—reachability from one initial source is a nonempty integer interval containing every actually changed site, at every time.

**Proof idea.** Vertical sensitive edges preserve all previously reached sites. Radius one allows only the two adjacent sites to be added, so reachability stays an interval. Assuming all current damage is inside that interval, an exterior target has at most one changed parent. If its output changes, that single changed parent supplies a sensitive edge. Induction gives the result for every initial row and every finite time.

![Boundary geometry of the interval proof](figures/interval.png)

The result concerns the infinite binary line, synchronous radius-one updates, and one initial flip. It does not assert that damage itself is contiguous, or that every reachable site changes.

## Classification

All guarantees below quantify over every initial background, single source, and finite time.

| Guarantee | Number of rules |
|---|---:|
| Every actual change has a sensitive path: D(t) ⊆ R(t) | 32 |
| Every reached site actually changes: R(t) ⊆ D(t) | 76 |
| Both: exact agreement | 10 |

The sets overlap: 22 rules have only the first guarantee, 66 only the second, 10 both, and 158 neither. The exact-agreement rules are **0, 4, 15, 51, 85, 170, 204, 223, 240, 255**; only 4 and 223 are nonlinear (not affine over the two-element field).

![Cancellation in Rule 90 and a joint effect in Rule 128](figures/failures.png)

The complete family arguments are in the [recovered proof records](proof-record/). Finite counterexamples exclude all other rules; agreement in a finite search alone would not prove an all-time guarantee.

## Reproduce

From this directory, using Python 3 with its standard library:

```sh
python3 checks/interval_verify.py
python3 checks/classification.py
```

The first script was recovered from the interval proof Page. The second was reconstructed for this recovery and uses a separate full-row implementation to check all **404 directional certificates**. The scripts write their results beside themselves. Saved outputs and JSON certificates are in `checks/`.

With **Lean 4.14.0**, from this directory:

```sh
lean lean/Interval.lean
```

If using Elan, enter `lean/` first so its `lean-toolchain` selects the pinned version, then run `lean Interval.lean`. No Mathlib is required. Both `Sensitivity.intervalTheorem` and `Sensitivity.rule54Interval` compile successfully and depend only on `propext`, `Classical.choice`, and `Quot.sound`. They certify interval reachability and damage containment, **not the complete 32/76/10 classification**.

To rebuild the illustrations and PDF:

```sh
python3 figures/make_figures.py
xelatex damage-propagation.tex
xelatex damage-propagation.tex
```

Figures require matplotlib; the PDF requires XeLaTeX with the packages listed in the source, URW Base35 P052/Nimbus Sans fonts, and DejaVu Sans Mono. The figures are vector PDFs plus PNG previews; their exact numerical data are in `figures/data.json`.

## Recovery and provenance

The old generated folder was unavailable and the uploaded-file links could not be resolved on 2 December. The three linked research Pages remained accessible and were recovered directly. The Lean source was reconstructed from the complete source text preserved in the conversation, then compiled again. The figures, document, classification audit, and editorial proposal were rebuilt from the recorded work and rerun. The old upload archives and their byte-level provenance were **not** recovered; no rebuilt file is represented as an immutable original upload.

Research question and explorer direction: Steph Prime. Proof development, computation, review, and reconstruction involved Codex. This is an AI-assisted discussion draft, not external peer review. Novelty remains unestablished. See the PDF for the primary literature and quote locators.
