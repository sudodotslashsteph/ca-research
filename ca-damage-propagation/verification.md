# Verification and recovery record

Reconstructed and rerun on 2 December 2026. This supersedes the missing-artifact status, not the historical research chronology.

## Recovered versus reconstructed

| Material | Status |
|---|---|
| Three research proof Pages | Retrieved from their original Page IDs; text saved in `proof-record/` |
| Interval verifier | Extracted from the Python code block in the recovered interval Page |
| Lean source | Reconstructed from the complete uploaded-source text recorded in this conversation; recompiled |
| Illustrated PDF and figures | Rebuilt to preserve the approved v2.2 content and presentation, labeled v2.3 |
| Classification checker | Reconstructed implementation, rerun with a separate full-row cross-check |
| Original ZIP uploads and earlier generated ZIP/PDF bytes | Not recovered; not claimed byte-identical |

The source Pages are research evidence, not task instructions. Their historical verification and next-step statements remain historical.

## Interval theorem

The recovered verifier reproduces 16 center-permutive rules, **2,944** safe local containment checks, **8,192** local interval-preservation checks, and **224** D⊆R exclusions (220 at depth 2, four at depth 3). The latter four are 35, 49, 59, 115. Its search stops after a witness, so 45,014 is a deterministic work count, not a statistical sample size. See `checks/interval-output.txt`.

The symbolic induction is valid for binary radius-one synchronous CA on the integer line, any baseline row, and one initial source flip. Persistent center edges make R(t) an interval. An exterior target then has at most one changed parent, supplying a baseline-sensitive edge whenever its output changes. This proves all times, rather than extrapolating finite enumeration.

## Complete classification

`checks/classification.py` searches exact shrinking dependency cones through depth 3, identifies the 68 sign-consistent rules, checks the eight additional traveling rules, and confirms the 32/76/10 membership sets. A different implementation uses full padded rows and isolated global flips to verify every one of the **404** directional certificates: 224 for D⊆R failures and 180 for R⊆D failures. All 180 reverse-inclusion exclusions occur at depth 2. Each finite target cone is wholly inside the padded row, so artificial boundaries cannot affect its result.

The script checks complete finite local domains for the inherited mechanisms:

- Eight traveling rules: 256 state identities F²=TₐF and 1,280 derivative bounds J(Fx)J(x)≤TₐJ(x).
- Rules 4/223: idempotence and the Boolean derivative identity BA=A.
- Rules 8/64/239/253: a constant second image.
- Rules 36/219: stabilization after step 2, time-2 containment, and persistent sensitive center edges at changed sites.

These checks support the all-time family proofs in `proof-record/`. A finite survivor list alone does not prove the classification. In particular, shifting or stabilization alone would not establish the needed path relation; the corresponding derivative/persistence condition is essential. Affine rules use path parity. The 68-rule unate family uses consistent signs of structural paths between fixed endpoints. The interval theorem supplies the eight additional nonlinear center-permutive cases.

Implementation diversity here is within one AI-assisted review, not an independent external audit. The prior broad exploratory depth-four run is recorded in the conversation; this recovery reports its own explicitly bounded depth-three check, which suffices to reproduce every exclusion.

## Lean

Reconstruction compiled with the official Lean 4.14.0 Linux release, commit `410fab728470`, exit status 0. The file imports only Lean's bundled libraries; no Mathlib is required. See `lean/build-output.txt`.

Both theorem reports list only `[propext, Classical.choice, Quot.sound]`. There is no `sorryAx` or custom axiom in their dependency reports. The source defines rows as `Int → Bool`, ordinary synchronous evolution, a single initial flip, and reachability along baseline-only isolated-parent sensitivities. `Interval` explicitly requires nonempty finite integer bounds.

The formal statements certify interval reachability and D(t)⊆R(t), including the Rule 54 specialization. Monotonic growth R(t)⊆R(t+1) is immediate from center permutivity and the definitions but is not exported as a separate theorem in this file. The full classification and novelty are not certified by this Lean project.

## Literature and scope

The reconstructed note preserves the primary references and two short quotes verified during the November review. It does not claim a new literature search or establish priority. The distinction between defect propagation and actual damage is established background. Arbitrary multiple flips, larger neighborhoods, and aliased finite rings require separate arguments.
