Research objective: produce a reproducible result about elementary cellular automata that can withstand expert scrutiny, with precise claims, runnable experiments, independent checks, and comparison with prior work. Novelty remains an open question.

As of 16 October 2026, the classifications are complete for synchronous binary radius-one cellular automata on the infinite lattice with one initial source flip: **32 rules satisfy E ⇒ S, 76 satisfy S ⇒ E, and 10 satisfy equality.** All 32 E ⇒ S inclusion arguments have been independently checked symbolically across the proof audits. Exactness also uses 224 reported computational exclusions, cross-checked by two implementations from the same researcher, not separately executed by the symbolic reviewer. Novelty remains unestablished.

# Second milestone on one sided influence

**Current classification: 32 E ⇒ S inclusions, 224 exclusions, zero open; 76 S ⇒ E inclusions; 10 equality rules.** The final interval theorem resolves all eight formerly open cases. [Read the final proof, full checker, exact output, and archive details](https://chatgpt.com/space/page_0b9a1ec5648c8191b2b15240a7097f1f). Earlier milestone outputs below and in linked reports remain dated historical snapshots.

The bounded search covered 1,880,320 cases, concentrating later depths on surviving candidates, not all 256 rules through depth six. A new checker reproduced the first milestone's depth-two findings. The finite travelling identities and exclusion checks are computational validation, not proof-assistant verification or external review.

[Read the earlier one-sided proofs, witnesses, checker, and symbolic addendum](https://chatgpt.com/space/page_fd4f4b362408819189d701e35059a4cd). These preserve the original partial-classification snapshots. The new interval-proof archive was delivered as a native attachment at 18:37 UTC; it is not a complete archive of prior research history.

# Exact reachability classification candidate

The reported classification is: **S = E for every configuration, source, target, and horizon on the infinite binary lattice exactly for rules 0, 4, 15, 51, 85, 170, 204, 223, 240, and 255.** Here S means existence of a baseline one-step-sensitive path; E means a target change after re-evolving a single-source flip.

The first report gives all-depth inclusion arguments for ten rules and depth-two counterexamples for the other 246. A separate symbolic review confirmed all ten inclusions and analytically excluded the eight multi-parent affine rules. The next milestone's fresh full-grid checker reproduced all 40,960 depth-two cases and 4,652 mismatches without importing the original implementation. This is a separate implementation by the same researcher, not external inspection of the complete certificate and generating code.

[Read the classification argument and full experimental report](https://chatgpt.com/space/page_036ab985e360819183f9e5fe4888e510). The record includes exact definitions, minimal witnesses, all finite counts, the Rule 4 proof, an idempotence counterexample, and caveats for narrow rings and fixed exteriors.

# Completed CA study

Source: **Test CA causal influence**, completed reports of 16 October 2026. Experimental commit `142635f` is followed by classification commit `b05066822aef907f3abc28fdeb302a8b35142c38`; the task reports a clean checkout. The experiment enumerated all 256 rules, depths 1–4, every length-(2d+1) base row, and every source position: **1,456,128 cases**, plus **81,920 separate path/grid comparisons**. These are separate calculations, not independent authorship.

- Baseline sensitivity-path reachability was **neither necessary nor sufficient** for multistep intervention effects: both false positives and false negatives occurred. The earliest reported failures were at depth 2.

- All **16 affine elementary rules** obeyed path parity exactly in the reported study. Path parity counts paths modulo 2, rather than merely asking whether at least one path exists.

- These findings support separating geometric ancestry, baseline local sensitivity, and actual interventions in the explorer. They do not establish novelty: related mechanisms already appear in Boolean-derivative and damage-spreading literature.

## Reproduction and delivery status

The task reports that a fresh extraction of the reproduction package matched every saved result and that its Git bundle passed verification. The relative report location is `ca-sensitivity/REPORT.md`; the reproduction workflow runs `study.py --out reproduced`, runs `verify.py`, and compares `results` against `reproduced` with `diff -r` from the package directory.

The original reports and classification arguments remain preserved in the linked Pages. Earlier packages and their Git bundle were not confirmed delivered. A new, narrower interval-proof archive has now been saved to Library and delivered: it contains the new proof, checker, 224 exclusion certificates, exploratory source, and exact outputs, not the full previous history.

# Source inventory

- **cellularautomata-argon.md** · 9,874 bytes. Rule 30 prime/composite and modulo 6 hypothesis, illustrative output, and full-cone encoding discussion.

- **ca-trace-explorer-1.jsx** · 49,380 bytes. Explorer implementation, including simulation, base-row fingerprints, geometric cones, local sensitivity, and forward intervention resimulation. Defaults: Rule 110, periodic boundary, width 151, 120 steps.

- **catraceexplorerimplementationplan.md** · 47,191 bytes. Implementation plan and proposed tests. Several expected outcomes need correction before use as acceptance tests.

These are the uploaded source versions. Their code and embedded numerical output have been inspected, not executed or independently reproduced in this review.

# Findings from the uploaded sources

## Three different meanings of influence

The JSX distinguishes a geometric ancestor DAG (`materializeCone`), one-step Boolean sensitivity at the observed parent triple (`computeStrictEdges`), and a changed-cell set from full forward resimulation after a bit flip (`computeImpactDiff`).

A locally sensitive path is not, by itself, evidence of an end-to-end intervention effect. Multiple paths can cancel or interact. The useful research question is when these three descriptions agree, when they differ, and whether those differences can be characterized and independently reproduced.

## Fingerprints and windows are not interchangeable

The argon document discusses a full depth-5 cone containing 1 + 3 + 5 + 7 + 9 + 11 = 36 cells, assuming an unclipped cone without periodic identification. The JSX `buildFingerprint` instead packs only the 2d + 1 cells in the base row at time t − d: 11 bits at depth 5. Under a fixed deterministic rule, those base bits determine the interior evolution, but they are not a stored 36-bit full-cone encoding.

A 10-cell current-time window is also not the same object as that 11-cell depth-5 ancestor footprint. Any comparison must specify the time slice, spatial offsets, boundary rule, and encoding.

## Rarity is retrospective

`buildMotifIndex` counts eligible fingerprints across the entire run. Its surprisal and uniqueness values describe rarity within that run, including times later than a selected cell. They are not prospective prediction scores. A predictive experiment would need past-only fitting and held-out evaluation.

## Historical prime hypothesis

The argon document associates R1 residues modulo 6 with prime/composite time steps, but does not supply a complete reproducible definition of R1. This branch is historical and deprioritized. In the [24 April conversation](https://chatgpt.com/c/69eadb57-8e10-83ea-bdc2-27291aacf558?messageId=bbb21242-072d-4627-b593-835f7ea62678), Steph said: “I think trying to connect primes to rule 30 didn't prove out really, but maybe the real treasure is the data structures we made on the way... 😅” The source is retained for context, not as evidence of a prime-detection result.

# Corrections needed before testing

1. **Rule 90 sensitivity:** its output is left XOR right. The center input is irrelevant, so not every geometric edge is locally sensitive.

2. **Constant-rule intervention tests:** the flipped origin belongs to the changed-cell set even for Rule 0 or Rule 255. Subsequent output cells can remain unchanged; distinguish origin-inclusive from future-only effects.

3. **Reflection tests:** for a reflection-symmetric run, reflected base-row fingerprints reverse bit order. Their packed integers need not be equal unless the bit pattern is palindromic or a symmetry-normalized encoding is used.

4. **Deterministic neighborhoods:** the same parent triple under the same rule produces the same next state. Divergence tests must not assume otherwise.

5. **Bit packing:** the plan uses leftmost-bit-as-LSB; the JSX uses leftmost-bit-as-MSB. Either convention can work, but fixtures, exports, and comparisons must use one explicit convention.

# Next evidence required

- **Remaining validation:** external execution and inspection of the computational certificates and code, plus a fuller exact-property literature search. The classifications have no remaining open rules within their stated scope. All 32 E ⇒ S inclusion proofs have separate symbolic review; computational exclusions are not thereby independently reproduced. No novelty claim is established.

- **Further independent checks:** the completed study includes separate path/grid calculations, but these are not independent authorship or an external replication. Check the full enumeration scope and compare the reference implementation with the uploaded explorer before treating it as validation of that UI.

- **Scope and delivery:** the interval-proof archive was delivered on 16 October 2026 at 18:37 UTC. It contains the new proof, checker, 224 exclusion certificates, exploratory source, and exact outputs, not the complete earlier research history. Do not generalize the infinite-lattice theorem to aliased rings or boundary-touching fixed-exterior grids without a separate argument.

- **Prior work:** the distinction between Boolean-derivative propagation and interacting or annihilating defects is established in [Damage spreading and Lyapunov exponents in cellular automata](https://arxiv.org/html/cond-mat/9811159). [Boolean derivatives and computation of cellular automata](https://arxiv.org/html/cond-mat/9912353) is a further comparison source. A narrower new contribution would require a precise claim and literature comparison.

- **Research scope:** prioritize causal-explorer definitions, corrected tests, and intervention experiments. Revisit the historical prime branch only if a concrete new reason warrants it.

# Cloud audit and separate experiment

Source: the **Advance CA research lab** task report, 16 October 2026. This audit is distinct from execution of the uploaded CA explorer.

The fresh checkout began at `d360d9f`. The earlier run08 commit `61b87c3` was absent and not recovered among unreachable objects, so the historical 670 comparisons remain unverified. The task reports a clean working tree at new local commit `782e7f0`; original files were preserved.

A separate bounded lost-receipts model passed **3,780 comparisons** between a tick simulator and a separately implemented arrival calculation. These checks were not independently authored. Within that model, identical requester histories can conceal either accepted cancellation or eventual execution; a lost receipt does not undo acceptance, and retries can restore confirmation later. This is a distributed-systems result, not a new CA result or a novelty claim.

Reproduction files reported by the task: `quorum-review/lost-receipts/experiment.py` and `quorum-review/lost-receipts/results.json`. The reported check runs the Python script with `-B`, captures its output to a temporary file, and compares that output with `results.json`.

The cloud task could read text from all three uploads, but raw-file download returned HTTP 403 from the network proxy. No downloaded bytes were written there; cloud-side hash and duplicate checks remain blocked. Research Goals were not activated: the CLI was present, but no control socket or activation tool was available.
