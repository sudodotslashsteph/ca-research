# Schrödinger-Steph: where the investigation stands

**Continuation handoff · Steph + Astra · 9 October 2026**

Source: [Blockchain death proof ideas — shared conversation](https://chatgpt.com/share/6ac915a2-feac-83ea-a6d4-2abe6833a35d).

This summarizes the shared thread, including its final incarnation/epoch framing. It is an investigation notebook, not a finished protocol or a claim of novelty. Experimental numbers below are results reported in that conversation; they have not been rerun for this handoff. “Review notes” identify qualifications added while preparing this summary.

## Where we landed

We started with a blockchain dead-man switch and ended up asking a more general question:

**Given incomplete, differently located evidence, what actions may a distributed system take, over what scope, and with what reversibility?**

The system cannot establish human death from silence. It can collect observations, retain their provenance, challenge alternative explanations, and authorize consequences under an explicit fault model. The interesting object is the relationship between **evidence, independent failure domains, and authority**.

The final turn added a useful boundary: termination can close **one incarnation’s authority**. A returning principal can enter a new incarnation without rewriting the old history or pretending an irreversible release never happened.

We deliberately stopped before implementation. The agreed direction was to preserve the invariants and try the smallest abstract machine that could satisfy them. Blockchain, networking code, probabilities, and a product were not prerequisites. Cellular automata were left as an inviting next branch.

## How the idea evolved

| Starting intuition | What it became | Boundary we found |
|---|---|---|
| Friends and family coordinate using prior shared information; insiders solve faster | Relationship-issued capabilities, threshold cooperation, possible trapdoor fast paths | Possession of a capability does not prove a relationship or sincere belief; wall-clock speed is a weak authentication signal |
| Pick a random point and draw a circle; get an even-ish sample | Deterministic sortition over committed membership, then failure-aware representative selection | Hash-space distance does not imply independence; random selection does not provide Sybil resistance |
| More trusted nodes make forgery harder | Measure the cheapest correlated failure or compromise that defeats a certificate | Many nodes can still share one fatal dependency |
| Spread representatives across the space | Nets, packing/covering, conflict graphs, failure hypergraphs | A metric can hide overlapping correlations; local maximality and coverage are harder to certify than membership |
| Locate yourself using lighthouses | Multiple reference maps: network position, attested dependencies, relational trust | Position is not independence; anchors themselves have dependencies |
| Add distant acquaintances | Separate local routing/discovery from deliberate nonlocal cross-checks | Hidden dependencies can defeat an otherwise excellent diversity optimizer |
| Local decisions matter locally; other regions should lag and corroborate | An “epistemic wavefront”: wider consequences require stronger independent evidence | Relaying a claim must not turn one observation into several witnesses |
| Ask which worlds remain possible | Explicit indistinguishability boundaries and liveness/death quorum duality | Some combinations of safety, availability, and partition assumptions have no solution |
| All regions finalize, then Steph returns as a new node | Identity as `(principal, incarnation)`; termination, fencing, fresh admission | Unanimity can block forever; a new incarnation cannot undo old side effects |

Steph’s contributions drove the successive changes in abstraction: geometry, lighthouses, regional lag, impossibility-first reasoning, and finally incarnation semantics. The conversation’s center of gravity moved with those ideas.

## The model worth keeping

### 1. Failure space is the threat model

Represent overlapping shared dependencies explicitly: household, credential custody, operator, provider, region, software supply chain, jurisdiction, and communication path. A hyperedge can represent witnesses that fail together. Geometry may help index or visualize that structure, but it does not establish the underlying independence.

A useful question is: **What is the smallest or cheapest set of modeled failures that can disable the operation—or manufacture enough authorization to execute it falsely?** Those are separate failure objectives and need separate analysis.

The Boolean failure-space detour treated each modeled domain as an axis and a system predicate as the boundary between working and failed states. Minimal cut sets, reliability, and sensitivity were ways to inspect that boundary. The “calculus” intuition became a question about which dependency changes most affect resilience.

The keeper from the lighthouse experiments: local knowledge helps a node locate itself; deliberately nonlocal knowledge helps it challenge assumptions inherited from its neighborhood. Routing and witness diversity need not use the same overlay.

### 2. Evidence is mergeable; authority is policy

Observers emit provenance-bearing observations. Policies decide what those observations authorize. Regional certificates can summarize observations, but must preserve access to their roots and dependencies.

Evidence merge should be idempotent, commutative, and associative. Repeated delivery and different arrival orders should converge on the same evidence set/DAG. A forwarded copy contributes no new independent observation.

This suggests CRDT-like evidence convergence, without requiring identical local decisions. Two regions can possess the same evidence and legitimately have different action policies.

**Review note:** growing an evidence log does not mean suspicion or authority can only increase. Refutation, expiry, contradictions, and revised dependency knowledge may reduce what is justified. Content hashes deduplicate identical objects; they do not automatically recognize differently worded reports of the same underlying event.

### 3. Actions have scope and consequences

The thread proposed a jurisdiction function `J(E)` and the constraint `scope(action) ≤ J(E)`. A local reversible freeze may be justified before a global irreversible release.

This is a useful sketch, not yet a formal policy algebra. Scope and reversibility may be partially ordered rather than one ladder. A supposedly local action also needs its real downstream effects included in its scope.

Under unresolved partition uncertainty, the preferred tradeoff was to restrict irreversible authority and wait. The system can preserve differing regional knowledge instead of immediately forcing one global “dead” bit.

### 4. Probes challenge surviving explanations

Rather than simply accumulating silence, issue a fresh challenge through routes chosen to cross different modeled dependencies. Record the challenge, attempted route, outcome, provenance, and failure footprint.

The possible-worlds framing asks which alive-but-unreachable explanations remain consistent with the observations and assumptions. Authorization becomes possible when the remaining counterexamples fall outside the declared fault model—not when silence becomes metaphysical proof.

**Review note:** a signature establishes current key control under the key-custody assumptions. Treating it as human liveness requires an additional assumption; an automated signer could continue after its owner dies.

## Invariants on the whiteboard

| Invariant | Operational meaning |
|---|---|
| Silence is not proof of death | A timeout must expose the delivery, clock, and responsiveness assumptions it relies on |
| Propagation does not create evidence | Repeated rumors retain the same roots; certificate count is not witness independence |
| Authority grows only with justified support | Wider or irreversible consequences need appropriate independent evidence and policy |
| Uncertainty restricts jurisdiction | Unresolved partition uncertainty can block global execution while bounded local action continues |
| Fresh liveness defeats stale suspicion | A valid current refutation blocks the relevant pending decision once received and enforced |
| Old absence cannot authorize new consequences | Bind authorization to the principal, incarnation, roster, challenge, action, and decision round |
| Honest intersection supplies the veto | Every execution quorum must include an honest witness whose current liveness knowledge blocks it |
| Availability must survive withholding | Under each allowed fault set, some usable quorum must remain outside it |
| Independence is model-relative | Unknown or falsely described dependencies invalidate claimed guarantees |
| Finality closes an incarnation | A new incarnation does not reopen old authority or reverse released secrets/assets |

The earlier phrase “instant global veto” was an aspiration, not a delivery guarantee. Refutation cannot cross an arbitrary partition instantly. The executor must have a defined way to observe and enforce it.

## The strongest formal result—and its assumptions

Let `U` be the witness universe, `F` an allowed faulty set, `D` an allowed execution quorum, and `L` a possible footprint of fresh liveness knowledge for the relevant decision.

The proposed safety condition was:

**For every allowed F, D, and L: `(D ∩ L) \ F ≠ ∅`.**

Every execution quorum therefore crosses the liveness footprint at an honest witness. That witness must be able to prevent a usable authorization for this decision.

The corresponding availability obligation was:

**For every allowed F, there exists D with `D ∩ F = ∅`.**

This is a structural requirement, not a complete progress proof: remaining witnesses must still communicate, become eligible to sign, and reach the executor.

### Threshold version from the thread

For `n` witnesses, up to `f` Byzantine witnesses, execution threshold `d`, and at least `ℓ` liveness recipients whose honesty is otherwise unspecified:

- Worst-case intersection size: `d + ℓ − n`.
- Require an honest intersection: `d + ℓ ≥ n + f + 1`.
- Preserve a quorum despite withholding: `d ≤ n − f`.
- A threshold satisfying both exists only if `ℓ ≥ 2f + 1`, under this arbitrary-set model.

The thread’s illustrative `n = 7, f = 2` enumeration was:

| Guaranteed recipients ℓ | Safe and structurally available thresholds d |
|---:|---|
| 1–4 | None |
| 5 | 5 |
| 6 | 4 or 5 |
| 7 | 3, 4, or 5 |

**Review correction:** the conversation then identified “proof reaches every nonfaulty participant” with a generic footprint of size `n − f` and obtained the familiar `n ≥ 3f + 1` shape. Those assumptions are different. If *all honest witnesses* receive the proof before authorizing, `d > f` already ensures an honest veto; combined with `d ≤ n − f`, this particular veto problem needs `n ≥ 2f + 1`. That does not solve consensus or establish an implementable timing guarantee. Retain the original inequality for unspecified-recipient footprints, but do not treat `3f + 1` as a universal theorem about this investigation.

### The temporal hole we found

A witness may see liveness today after signing an absence authorization yesterday. An attacker can retain the old signature. Set intersection alone therefore does not prove safety.

The thread proposed challenge/epoch binding, expiry, or fresh participation. These are necessary design directions; **expiry alone is not a complete fix**. A still-valid share can be used after refutation unless ordering, revocation, a final participation step, or the executor’s validation rules prevent it.

Likewise, waiting helps only under a model that guarantees fresh liveness would spread during that wait. More elapsed time does not independently establish wider knowledge.

## What the toy experiments showed

These are synthetic results reported in the source, not deployment measurements, universal constants, or validated security guarantees.

| Experiment | Reported result | What to carry forward |
|---|---|---|
| 30 guardians, choose 5, require 3; 300,000 simulated failure states | Unavailability about 1.82% for random selection versus 0.46% for failure-aware selection; 165/200 random committees had a one-domain cut, versus none of 100 diversity-aware committees | Choosing across modeled dependencies can matter much more than raw node count |
| 300 guardians, 7-member committees; local candidates plus distant peers | One-domain-cut committees fell from 98% with zero distant candidates to 3.5% with 10, and 0% with 20 or 40 in that run | Pure locality can trap selection inside one failure domain; sparse nonlocal candidates can help |
| Hidden supply-chain dependency | Some committees that looked robust regained a one-domain cut | The optimizer cannot certify resilience against omitted dependencies |
| Five-region propagation model | Given an already false local event, adding two remote corroborations reduced false globalization to about 0.264%; adding three reached about 0.203%, while true-event propagation fell from 98.81% to 89.08% | Additional votes hit the modeled common-cause floor and may hurt availability |

The last experiment used arbitrary illustrative rates, including a 0.2% common-cause event. Its percentages are conditional on the toy setup. Outage resilience should not be silently reinterpreted as resistance to Byzantine forgery.

## Finality, return, and the open identity question

Steph’s last proposal was: finalize when the regions agree, then return as a new node. The response reframed this as `Steph/41 CLOSED`, followed by `Steph/42 LIVE`.

That separates the human from a particular authorization epoch. Old side effects remain real. The protocol can recognize a new incarnation without declaring the earlier observation history nonexistent.

Still unresolved:

- Who can authorize the next incarnation, especially after key loss or compromise?
- How do executors fence the old incarnation, including during partitions?
- How are competing claims to the next incarnation resolved?
- Is unanimity required, or does an explicit liveness/fault model justify another quorum family?
- What does “return” mean for each action already partially or fully executed?

New incarnation numbers do not establish priority merely by being larger. Their issuance and enforcement require a protocol.

## Where to pick up next

**The actual stopping point:** write down the invariants, then construct the tiniest abstract machine satisfying them. Preserve the option that no machine exists under a chosen assumption set. That was the spirit of Steph’s exam story: prove the requested table impossible before filling cells.

A proposed next-session worksheet—not an already agreed specification:

1. Pick one concrete irreversible action and one reversible local action.
2. Separate human liveness, key control, and incarnation authority.
3. Choose a tiny witness universe and explicit allowed fault/liveness sets.
4. Define evidence atoms, dependency references, and idempotent merge.
5. Define one pending challenge, refutation, authorization, and finalization transition.
6. Specify what the executor checks and when old signatures become unusable.
7. Attack it with partitions, withheld messages, duplicated rumors, hidden dependencies, roster changes, stale shares, and return after partial execution.

The smallest useful outcome could be a transition table plus counterexample traces. No blockchain or implementation is needed to make progress.

Other threads deliberately left open: learning hidden failure dimensions from correlated outages; authenticated proofs of diverse committee selection; privacy versus correlated sortition; and whether local cellular-automaton rules can preserve provenance and containment while generating larger evidence structures. Cellular automata should inherit the invariants rather than silently replace them.

## Paste-forward context

> We are investigating distributed decisions under uncertain evidence, originally inspired by a blockchain dead-man switch. The core is failure-domain-aware evidence, provenance-preserving merge, regional scope of authority, and active probes of remaining alive-world explanations. Propagation must not manufacture corroboration. Irreversible execution needs an honest liveness veto under explicit fault, timing, and membership assumptions; those assumptions may make safety and availability incompatible. Freshness must be enforced at the executor, not merely written into certificates. Our last conceptual move was termination of an incarnation rather than a claim of human death. We want to explore a minimal abstract machine and counterexamples, not turn this into a product. Cellular automata are a possible next branch. The threshold inequalities and toy results are model-dependent; the handoff flags a correction to the earlier universal-looking 3f+1 claim.

*Goggles on the bench. Schrödinger-Steph remains alive in a non-eliminated world. The cellular-automata box is still waiting.*
