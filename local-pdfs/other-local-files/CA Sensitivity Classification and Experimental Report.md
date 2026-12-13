This technical record preserves the first classification argument and the scientific content of the original experiment report. Its inclusion arguments received separate symbolic review. A later fresh implementation reproduced the depth-two equality results; that computational cross-check was by the same researcher, not separate external review or proof-assistant verification. No novelty claim is established.

Source: **Test CA causal influence**, completed report dated 16 October 2026. Classification commit `b05066822aef907f3abc28fdeb302a8b35142c38` follows experimental milestone `142635f`; the task reports a clean checkout.

# Later milestone

[The one-sided milestone and symbolic addendum](https://chatgpt.com/space/page_fd4f4b362408819189d701e35059a4cd) preserve the intermediate results. The [final interval theorem and completed classification](https://chatgpt.com/space/page_0b9a1ec5648c8191b2b15240a7097f1f) now give 32 E ⇒ S inclusions, 224 exclusions, zero open cases, 76 S ⇒ E rules, and 10 equality rules. Earlier runnable checkers and outputs remain unchanged as dated snapshots; symbolic review and computational evidence remain distinguished.

# Classification candidate

On the infinite binary lattice, baseline sensitivity-path reachability equals every single-cell intervention effect, for every initial configuration and every horizon, exactly for these elementary rules:

**0, 4, 15, 51, 85, 170, 204, 223, 240, 255.**

Define Q(r) to require S_r(x,i,j,t) = E_r(x,i,j,t) for every binary configuration x on the integer lattice, source i, target j, and t ≥ 0. E compares target states in two normally evolved runs after flipping only the source. S is reachability through isolated one-step Boolean derivatives evaluated along the unperturbed run. At t = 0, the length-zero path agrees with the source's direct flip.

## Computational exclusions

Enumeration of 256 rules × 32 five-bit base rows × five source positions yields **40,960 depth-two cases**, with **4,652 mismatches covering 246 rules**. A certificate records one counterexample for each excluded rule. Explicit two-edge path enumeration agrees with the earlier mask-based implementation on every case. A five-bit shrinking dependency triangle determines its depth-two endpoint for every extension to the infinite lattice.

## All-depth inclusion arguments

**Constants 0 and 255.** Positive-time effects are erased and no sensitive edges exist.

**Rules 15, 51, 85, 170, 204 and 240.** Each reads exactly one parent, possibly negated. A flip affects the target exactly when its unique parent chain reaches the source.

**Rule 4.** Its local function is f(l,c,r) = c(1−l)(1−r), so it retains only isolated ones. Let y = F₄(x), A = J₄(x), and B = J₄(y), where products of derivative matrices below use the Boolean semiring: OR for addition and AND for multiplication. The image y is fixed, so F₄(y) = y. The key relation is BA = A:

- If y_j = 1, its neighbors were initially zero next to an initial one. Their rows in A are empty. The three sensitive parents at y_j therefore contribute only A_j.

- If y_j = 0 next to a retained one, both B_j and A_j are empty.

- If y_j = 0 with zero neighbors, B_j selects only A_j.

Thus every positive-time path relation is B^(t−1)A = A. Because F₄^t = F₄ for t ≥ 1, the true intervention relation is also A.

**Rule 223.** It is the complement conjugate CF₄C. Complementing configurations preserves both differences and sensitive paths.

A separate symbolic reviewer confirmed all ten all-depth inclusion arguments: constants, one-parent rules, Rule 4's derivative vector (c(1−r), (1−l)(1−r), c(1−l)), BA = A, complement conjugacy for Rule 223, and the idempotence lemma. The reviewer also analytically excluded the eight multi-parent affine rules by depth-two cancellation. The later one-sided milestone reproduced the full depth-two results with a fresh implementation by the same researcher. This does not constitute external inspection of the complete exclusion certificate and original generating code.

## Idempotence lemma and counterexample

For an idempotent binary CA, all-horizon exact reachability is equivalent to J(Fx)J(x) = J(x) over the Boolean semiring. Necessity follows at two steps; sufficiency follows by repeatedly applying the same derivative relation on the fixed image configuration.

Idempotence alone is insufficient. Rule 12 is idempotent, but flipping zero-based position 1 changes the triangle `01100 / 100 / 0` into `00100 / 010 / 1`, with no baseline sensitive path from that source to the target.

## Domain and novelty limits

The candidate concerns the infinite lattice and compatible finite observations with nonaliased interior cones. It does not automatically cover boundary-touching fixed-zero grids or narrow rings. Complement conjugacy changes a fixed-zero exterior to a fixed-one exterior. Aliased parent arguments on small rings require derivatives with respect to physical cells, not isolated argument slots.

The targeted literature search did not locate the exact ten-rule classification or its uniform depth-two exclusion bound. That search result is **not evidence of novelty**. The candidate contribution is specifically the nonlinear exceptions 4 and 223 together with the uniform depth-two bound, not discovery of the path/damage distinction.

## Literature position and remaining checks

[Bagnoli, Rechtman and Ruffo 1992, sections 1–2](https://arxiv.org/html/cond-mat/9811159) already distinguish interacting or annihilating damage from propagated non-interacting defects. [Rollier and Baetens 2026, section 2.3](https://arxiv.org/html/2606.14521v1) distinguish tangent-space propagation from true state differences, and section 4.4 treats path parity. [Wolfram's discussion of minimal machine-learning models](https://wolframinstitute.org/output/whats-really-going-on-in-machine-learning-some-minimal-models) also discusses single-cell change maps and the failure of simple chain-path composition.

Remaining primary-source gaps include [Vichniac 1990](https://www.sciencedirect.com/science/article/abs/pii/016727899090174N), whose full text has not been inspected, and the [Vispoel, Daly and Baetens 2024 manuscript](https://backoffice.biblio.ugent.be/download/01HYJESNCG530S03FE4CM6MDDZ/01J05PS1AEP6TCQF3HFG7V4F11), whose direct retrieval failed. Broader Boolean-network and circuit literature also remains to be checked.

Next steps are to inspect the finite exclusion implementation and every certificate witness independently, close these literature gaps, and deliver the preserved executable archive. These are pending actions, not currently running experiments. The all-depth claim must remain separated from the finite computational evidence and from any novelty claim.

# Reproduction package status

The task reports that the new classification package reproduced its results exactly after fresh extraction, and the complete-history Git bundle passed verification. From the extracted `ca-study` directory, run `python3 ca-sensitivity/classify.py`. The package includes the experimental report, classification proof, scripts, results, and exclusion certificate.

The original package and Git bundle were not confirmed delivered as Library attachments. A later, narrower **ca-interval-proof-2026-10-16.zip** was saved and delivered at 18:37 UTC on 16 October 2026. It contains the final interval proof and its verification artifacts, not this complete earlier history. This Page continues to preserve the first scientific report.

# Original experimental report

16 October 2026. Question and explorer concept: Steph. Experiments, derivations and synthesis: Codex. This is a separate computational milestone, not execution of the uploaded JSX. The original proposed-next-milestone section is historical: the classification candidate below now addresses its exact-reachability question.

## Result

For deterministic radius-one binary cellular automata, geometric ancestry bounds where a single-cell intervention can matter. Reachability through one-step Boolean-sensitive edges on the **unperturbed** trajectory is neither necessary nor sufficient for an actual multi-step endpoint change. Two time steps suffice for both failures; one step cannot fail under the distinct-parent assumptions below. For affine rules, endpoint change equals **parity** of sensitive paths, not their existence. For nonlinear rules even this parity calculation can fail.

These are established mechanisms, not a claim of new mathematics. The useful contribution here is an explicitly scoped, reproducible counterexample catalogue and regression baseline for Steph's explorer.

## Definitions and assumptions

Synchronous homogeneous ECA: f(l,c,r) = (rule >> (4l+2c+r)) & 1, rule in 0..255. Coordinates increase left to right. A displayed row reads left to right, with its leftmost bit most significant in its integer encoding. A source at coordinate j-d in the length 2d+1 base row is flipped at time zero; all other initial cells are held fixed, and all subsequent cells update normally. The target is (d,0). No later variables are clamped. This is a particular but-for intervention effect, not a general definition of actual causation.

- G: every base coordinate -d..d is a geometric ancestor. The full backward triangle contains (d+1)^2 spacetime cells.

- S: a directed edge into a child exists if flipping that one parent alone changes f at the baseline neighborhood. S(source,target) is existence of an all-sensitive directed path.

- P: the number of those paths modulo two, equivalently Jacobian multiplication over GF(2).

- E: XOR of target values in the baseline and re-evolved intervention runs.

The initial intervention itself always has E=1 at its origin, including rules 0 and 255. Our counts concern only the endpoint at d>=1. At depth zero use the length-zero path and E=P=S=1 for origin-to-itself.

We compute only the shrinking dependency triangle, from width 2d+1 down to one. No invented zeros are supplied at its edges. This gives the exact infinite-lattice target for **every** extension outside the base row, because no outside cell can reach this target in d steps. It also agrees with a fixed-zero finite grid or periodic ring whose width is at least 2d+1 and whose target's unwrapped backward cone fits within the grid. Main counts do not sample boundary targets or small rings. Width-one and width-two rings alias parent slots: flipping a physical cell can flip several arguments simultaneously, so isolated-slot sensitivity then needs a different convention. Even larger rings with width below the cone span identify base variables and are excluded.

Rows need not be reachable from an earlier chosen seed: this universe deliberately includes every local base configuration. Counts are counts of (rule, depth, base row, source position), not empirical probabilities of events in a long CA run. Opposite directions of an initial flip count separately. No confidence interval is appropriate for this finite enumeration.

## Minimal witnesses

The complete triangles are below; each successive row is shorter by two cells. Flip positions are zero-based from the left. They are temporally minimal: at one step S=P=E by the definition of a Boolean derivative. No claim of minimal ring size or minimal rule number is made. For each rule and error type, witnesses.json selects the earliest depth, then lexicographically first base, then leftmost source.

| Rule | Flip | Baseline triangle | Intervention triangle | S | P | E |
| - | - | - | - | -: | -: | -: |
| 90 | position 2 | 00000 / 000 / 0 | 00100 / 101 / 0 | 1 | 0 | 0 |
| 30 | position 1 | 00000 / 000 / 0 | 01000 / 110 / 0 | 1 | 0 | 0 |
| 30 | position 3 | 00010 / 011 / 1 | 00000 / 000 / 0 | 0 | 0 | 1 |
| 110 | position 2 | 00001 / 001 / 1 | 00101 / 111 / 0 | 0 | 0 | 1 |
| 1 | position 2 | 00000 / 111 / 0 | 00100 / 000 / 1 | 0 | 0 | 1 |

Geometric ancestry alone already overstates effect at one step: rule 0 sends 000 and 010 to 0 despite the center being a geometric parent. Rule 90 ignores the center argument entirely.

In the rule-90 witness the center flip produces two changed children, both parents of the target. Each contributes one path, and XOR cancels them. In the rule-30 false negative, f=l XOR (c OR r). At baseline final neighborhood 011, flipping c alone or r alone leaves the OR at 1; the left parent is sensitive but is unchanged and has no sensitive path from this source. Jointly changing c and r to zero changes the target. Thus the absence of a baseline sensitive path is not a certificate of no intervention effect.

## Exact study

Run `python3 study.py --out results` from this directory. It uses Python's standard library, no randomness or external data. All 256 rules, depths 1..4, all 2^(2d+1) base rows, and all 2d+1 source positions are enumerated: **1,456,128 cases**.

| Depth | Cases | E=1 | S=1 | S=1,E=0 | S=0,E=1 | P differs from E |
| -: | -: | -: | -: | -: | -: | -: |
| 1 | 6,144 | 3,072 | 3,072 | 0 | 0 | 0 |
| 2 | 40,960 | 13,424 | 15,916 | 3,572 | 1,080 | 4,096 |
| 3 | 229,376 | 61,740 | 75,476 | 20,132 | 6,396 | 26,598 |
| 4 | 1,179,648 | 246,632 | 352,066 | 138,624 | 33,190 | 150,744 |

The CSV contains every rule/depth, including these depth-four controls (4,608 cases each):

| Rule | E=1 | S=1,E=0 | S=0,E=1 | Parity errors |
| -: | -: | -: | -: | -: |
| 0 | 0 | 0 | 0 | 0 |
| 30 | 2,088 | 1,186 | 80 | 1,024 |
| 90 | 1,024 | 1,536 | 0 | 0 |
| 110 | 1,848 | 1,025 | 174 | 1,156 |
| 150 | 1,536 | 3,072 | 0 | 0 |
| 204 | 512 | 0 | 0 | 0 |
| 255 | 0 | 0 | 0 | 0 |

## Proofs and validation

Finite speed follows by induction: each target depends only on its three parents, so its depth-d dependency interval is [-d,d]. E and S are therefore subsets of geometric ancestry; neither implies the other in general, as the explicit triangles demonstrate.

For affine f(l,c,r)=k XOR a*l XOR b*c XOR e\*r, subtracting two runs over GF(2) cancels k and gives delta(t+1)=A delta(t), where A has the constant Boolean derivatives as coefficients. Induction gives delta(d)=A^d delta(0). Matrix multiplication counts paths modulo two. Thus E=P at **every depth**, and E=1 implies S=1, for all affine rules under nonaliased infinite or compatible finite-grid conventions. This proof extends beyond the tested horizons. The 16 affine rules are 0,15,51,60,85,90,102,105,150,153,165,170,195,204,240,255; eight have zero constant term and are additive.

For nonlinear f, write D_A f(z) for the XOR of f over flips of every subset of argument set A. The exact local difference for simultaneous changed inputs Delta is

```text
f(z XOR Delta) XOR f(z) = XOR over nonempty A subset Delta of D_A f(z).
```

Keeping only singleton A gives the Jacobian term; pairs and triples can contribute. This is Boolean Taylor expansion, not a new calculus. The script checks this identity on all 256 rules, eight neighborhoods and eight change masks (16,384 checks). This local check is not presented as an independently implemented full hypergraph simulator.

The main endpoint truth table uses a separate packed-integer simulation, while sensitivity paths use explicit row lists and source masks. Every baseline output agrees; intervention effects come from pairs of independently packed truth-table outputs. `python3 verify.py` adds 81,920 explicit recursive path-count / fixed-zero and wrap grid comparisons over all depth-two bases, rules and positions, plus constant-rule origin inclusion and rule-90 center independence. The false-positive and false-negative witnesses serve as negative controls: the proposed equality S=E fails. All checks passed. Both implementations were written by the same agent, so this is computational cross-checking, not independent human review.

## Primary literature and novelty assessment

1. F. Bagnoli, R. Rechtman, S. Ruffo, *Damage spreading and Lyapunov exponents in cellular automata*, Phys. Lett. A 172, 34 (1992); [author manuscript](https://arxiv.org/html/cond-mat/9811159), posted 1998. Sections 1–2 explicitly separate interacting/annihilating damage from non-interacting defects, define the Boolean Jacobian, and count directed paths by integer matrix products. Our S is positivity of that path count; our P is its parity. Their objective is trajectory stability and Lyapunov exponents, not this finite endpoint error catalogue. This directly precludes claiming discovery of the path/damage distinction.

2. F. Bagnoli, [*Boolean derivatives and computation of cellular automata*](https://arxiv.org/html/cond-mat/9912353), published in 1992; the arXiv version was submitted in 1999 and revised in 2000. Section 3 gives higher derivatives and finite Boolean Taylor expansions. It supplies the mathematical language for nonlinear joint-change terms. The experiment tests the finite identity; it does not assume a continuous-calculus chain rule for finite changes.

3. J. T. Lizier and M. Prokopenko, [*Differentiating information transfer and causal effect*](https://arxiv.org/html/0812.4373), 2008 preprint. Sections III–IV contrast intervention-based information flow with transfer entropy in CAs. Their distribution-based information measures differ from our binary, context-specific endpoint flip test. In particular, neither motif rarity nor predictive information is automatically a causal-effect measure.

4. J. Y. Halpern and J. Pearl, [*Causes and Explanations: A Structural-Model Approach, Part I: Causes*](https://arxiv.org/abs/1301.2275). Abstract consulted; full HTML retrieval failed. This broader structural-model treatment is relevant context, but was not fully reviewed here and supports no detailed equivalence claim. Our test does not search contingencies or assign causal responsibility.

The first three papers were read in relevant full-text sections, not inferred solely from search snippets. This is a targeted comparison, not a systematic novelty search. The defensible present conclusion is an implementation/semantic correction and reproducible pedagogical study; there is no established novel research result yet.

## Source scope

The supplied explorer JSX and implementation plan were reviewed as text, not executed or byte-verified in this experiment. The depth-five explorer fingerprint packs 11 base-row bits, unlike the argon document's 36-cell full cone. The prime track remains historical and deprioritized. Original files and unrelated work were preserved. No recovery of earlier local-only commits or activation of Research Goals is claimed.

## Original proposed next milestone

Build and validate an exact difference explanation layer: retain each actual changed-input set, show singleton parity and higher-order residual separately, and use these witnesses as UI regression fixtures. Label the existing overlay “baseline one-step sensitivity paths”; reserve “intervention effect” for re-simulation. At each changed target the explanation should identify cancellation or a nonzero joint-change contribution, not imply that every edge on a displayed path independently carries the total effect.

Then classify the smallest failure mechanisms across all 256 rules under reflection/complement symmetries and ask which rules admit S=E for every context and horizon. Bounded agreement is not a proof of this property. A useful next deliverable would be a proved subclass or a rigorously delimited classification, accompanied by an interactive witness viewer and an expert literature review. More research is justified on this focused track; a breakthrough or expert-worthy novelty is not yet established.
