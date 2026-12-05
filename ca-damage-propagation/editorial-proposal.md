# A clearer document for the CA result

Rebuilt editorial proposal, 2 December 2026. The six-page PDF implements Steph's accepted revisions; this note preserves the reasoning behind its structure.

## Recommendation

Use a short illustrated research note as the primary shareable document. Keep the full interval proof in the main text and the broader proof record, code, and Lean project in the companion. A one-page overview can be derived later. The original one-pager tried to introduce two dynamics, state three classifications, explain seven mechanisms, and describe verification at once.

The organizing idea is **classification by damage propagation**. The title is direct, with no subtitle. Technical terminology is introduced where it becomes useful. The diagrams use square cells: blue outlines mean reachable through baseline sensitivity edges, orange means actually different between two runs. This color encoding does not represent bit values.

## Reading sequence

| Page | Purpose |
|---|---|
| 1 | Define the two sets and show Rule 54's reached interval with gaps in actual damage. |
| 2 | Explain cancellation in Rule 90 and joint effects in Rule 128. |
| 3 | State and prove the interval theorem beside the boundary diagram. |
| 4 | Present all 256 rules, the overlapping counts, and family mechanisms. |
| 5 | Separate mathematical proof, finite verification, and Lean certification; provide a glossary. |
| 6 | Give literature context, precise citations, and reproduction instructions. |

## What improves legibility

Keep D(t) and R(t) throughout the reader-facing document. Historical source snapshots retain their original E/S notation. Explain each inclusion in words. Make the universal quantifiers explicit: all initial rows, all single sources, all finite times on the infinite line.

Use four disjoint classification categories to avoid treating 32 and 76 as disjoint totals: 22 forward-only, 10 exact, 66 reverse-only, and 158 neither. A failed guarantee means one counterexample exists, not that every run fails.

Give each visual a specific purpose. The first distinguishes interval reachability from noncontiguous damage. The second explains both possible errors in a path overlay. The third makes the inductive step visible. Every simulated panel is generated from the local rule and accompanied by exact data.

## Sources and Lean

Two short quotations give context without taking over the note. The Bagnoli–Rechtman–Ruffo passage introduces interacting damage. Baetens–Gravner directly compares defect dynamics and damage spreading, including Rule 54. Its quoted asymptotic-shape statement is explicitly distinguished from this universal finite-time question. Mariot and coauthors support the center-permutive XOR decomposition; Rollier–Baetens supplies affine path/parity context.

Keep the prose proof in the main text. The now-available Lean source belongs in the companion, with the exact toolchain and successful axiom reports. Certifying the interval theorem and its Rule 54 specialization is distinct from formalizing the 32/76/10 classification. The reconstructed source has been checked again; this is no longer an unverified availability claim.

## Sharing

The PDF is a discussion draft. Give a technical reader the repository folder or companion ZIP when they want to inspect the proofs or rerun the checks. An expert-feedback cover message can ask whether the universal interval statement and classification appear in prior work and whether the proof decomposition fits a short-note format. Novelty remains unestablished; no outside contact or publication is implied by preparing this package.
