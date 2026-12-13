Field note · Steph's CA research · 16 October 2026

# Rule 30's crystal front

Grown from one black cell, Rule 30 has a regular left side and a random-looking right side. The boundary between them drifts left. *A New Kind of Science* gives two nearby speeds: about 0.252 cells per step for that boundary, and 0.2428 for the left edge of a difference pattern, which it calls “a similar but not identical rate.” Our measurements say the difference is real but temporary. The 0.252 belongs to the first 117,324 steps, while the regular region is a period-16 crystal. After that, the boundary moves at the difference-pattern speed.

### Rule 30, single black cell

Steps Seed

Hover the pattern to read a cell.

## What the boundary is

Every diagonal parallel to the left edge eventually repeats. The periods are powers of two and only ever double: 1, 2, 4, 8, then 16 from depth 400 and 32 from depth 87,867 (depth counts cells in from the left edge). These record depths are OEIS [A364239](https://oeis.org/A364239); its sixth term, 87,868 in its indexing, had not been independently reproduced in print, and our simulation reproduces it exactly.

Now continue each diagonal's repeating pattern past the boundary, all the way to the right edge. You get a second, virtual Rule 30 history: a crystal filling the whole cone. The real pattern agrees with it on the left and differs from it on the right. So the boundary is exactly the left edge of a difference pattern between the real evolution and this virtual crystal. Switch the picture above to *Difference from crystal* to see it: the chaotic region is the orange damage.

That pins down how the boundary moves. Rule 30 is f(l, c, r) = l XOR (c OR r). A difference sitting at the right input r gets through only when c = 0. So disorder can leak one cell into the crystal exactly when the crystal cell beside the boundary is 0. These are one-step Boolean sensitivities, the same edges Steph's CA Trace Explorer draws. In the 10-million-step run the boundary moved one cell left on 58.9% of steps, held still on 14.7%, and moved right by one or more cells on the rest, when cells just past it happened to fall into step with the crystal.

## The speed changes when the crystal's period doubles

We ran the pattern for 10,000,000 steps with an exact bit-parallel simulation. The boundary reaches the first period-32 diagonal at step 117,324. Before that it moved left at 0.2511 cells per step. Afterwards it moves at 0.2433. We cut the run into windows of 117,324 steps: the first window (period 16) is faster than every one of the 84 windows that follow.

0.2511cells per step, steps 0 to 117,324 (crystal period 16). NKS and Wolfram's 2019 prize post quote about 0.252.

0.2433cells per step, steps 117,324 to 10,000,000 (period 32); fit uncertainty about ±0.0003.

0.2437left edge of single-cell damage on random backgrounds, 140 runs, ±0.0003. NKS gives 0.2428.

### Boundary speed in consecutive 117,324-step windows

period-16 window (steps 0 to 117,324) period-32 windows random-background damage speed ±2 s.e.

## The crystal's period sets the speed

Rule 30's own history happens only once, so we built more crystals. We forced the two outermost diagonals to random repeating words of period P, let the crystal grow from them into random cells, and measured the front, 80 runs per period over 100,000 steps each. For periods of 24 and up the front moves at 0.2433 ± 0.0003, which matches, within error, the 0.2437 ± 0.0003 at which damage spreads through random Rule 30. Period 16 is measurably faster, at 0.2469 ± 0.0005.

The cleanest test runs inside single systems. In 61 runs a period-16 crystal doubled to period 32 partway through. In the same run, the boundary slowed by 0.0046 ± 0.0007 cells per step after the doubling. A separate Python implementation that shares no code with the C one gives the same split: 0.2476 ± 0.0005 for period 16 and 0.2435 ± 0.0004 for period 32.

### Front speed against crystal period (synthetic crystals, mean ± 2 s.e.)

synthetic crystals Rule 30's own history random-background damage speed ±2 s.e.

Table

| Period | Runs | Speed (cells/step) | Std. error |
| --- | --- | --- | --- |

## Every seed gives the same boundary

The left structure does not depend on where you start. We ran 30 random seeds, 10 each 16, 1,000 and 100,000 cells wide. Each gave the same record depths (29, 400, 87,867) and the same boundary trajectory, cell for cell, shifted in time by between −52 and +132 steps. Information in Rule 30's edge frame only flows away from the edge, so the edge writes the crystal, and whatever the seed did gets pushed off to the right. Comparing two seeds for 600,000 steps, the patterns also agreed for roughly a thousand cells past the boundary, in the chaotic part. Pick *random 24 cells* above to see the same crystal appear.

## The next doubling needs a bit from the chaos

Each crystal diagonal is driven by the two diagonals nearer the edge. When the inner driver contains a 1, the next profile is fully determined. When the driver is all zeros, the diagonal integrates, and an odd sum doubles the period. As a rough model, each period-P era should last about 2P+1 diagonals. The observed eras run 3, 5, 21, 371 and 87,467 diagonals against 4, 8, 32, 512 and 131,072, so the next doubling should land somewhere near depth 1010, around step 1010.

Iterating the period-32 crystal on its own (it reproduces all 7.5 million simulated diagonals with no mismatches) runs into a wall at depth 1,420,878,969. There the driver is all zeros with an even sum, so the diagonal keeps period 32, but its phase is a single bit that only the actual chaotic boundary layer can supply, at around step 1.88 billion. Further such bits follow. The crystal is the predictable part of Rule 30, and it still takes orders from the unpredictable part.

## Audit of the S = E classification

Astra's report left one check open: an independent look at the 246 computational exclusions. We rewrote the experiment from the definitions alone. Our code reproduces every number in the report, including the witness triangles, all four depth totals and the depth-4 controls. Exactly the ten listed rules satisfy S = E through depth 8, and all 246 others fail at depth 2. We also classified three related properties for the explorer.

| Property (all configurations, all horizons) | Rules passing through depth 8 | First failure of the rest | Status |
| --- | --- | --- | --- |
| S = E: a sensitive path exists exactly when the flip changes the target | 10 | all at depth 2 | inclusion proofs checked; exclusions now independently reproduced |
| P = E: path count mod 2 equals the effect | 18 | all at depth 2 | the 16 affine rules plus 4 and 223, all proved (rule 4's identity BA = A also holds mod 2) |
| E ⇒ S: no path means no effect | 32 | depth 2, except 35, 49, 59, 115 at depth 3 | proved for 20 by a local lemma; 12 computational |
| S ⇒ E: a path means a real effect | 76 | all at depth 2 | computational |

Local lemma: if every multi-input change at an image neighbourhood that alters the output also contains a single sensitive input, then any changed cell has a sensitive edge from a changed parent, and following those edges back reaches the flipped source. That proves E ⇒ S for the 16 affine rules and rules 8, 64, 239 and 253.

## Known, new, and not yet settled

### Already known

- Left diagonals are eventually periodic with power-of-two periods, and the doubling criterion (a white stripe plus odd parity): [Rowland 2006](https://wpmedia.wolfram.com/uploads/sites/13/2018/02/16-3-4.pdf); [Brunnbauer 2019](https://brunni.de/findings30/).
- Record depths 1, 4, 9, 30, 401, 87868 ([A364239](https://oeis.org/A364239)) and unbounded periods: [Nersissian 2026](https://arxiv.org/abs/2609.25077).
- The boundary speed of about 0.252 and the difference-pattern speed of 0.2428: [NKS notes to section 6.3](https://www.wolframscience.com/nks/notes-6-3--properties-of-difference-patterns/); [Wolfram 2019](https://writings.stephenwolfram.com/2019/10/announcing-the-rule-30-prizes/).
- Sensitivity paths versus actual damage in cellular automata: [Bagnoli, Rechtman and Ruffo 1992](https://arxiv.org/abs/cond-mat/9811159).

### New here, as far as a targeted search found

- The boundary is the left edge of a difference pattern against the virtual crystal, and its moves follow one-step sensitivity.
- The boundary speed depends on the crystal's period. The quoted 0.252 is the period-16 value, and from step 117,324 the speed is 0.2433, the same as the damage speed.
- The crystal and the boundary trajectory are the same for every seed, up to a time shift.
- The period-32 crystal cannot reach its next doubling by itself: the first undetermined bit is at depth 1,420,878,969.
- An independent reproduction of A364239's sixth term.

### Not settled

- All of this is measurement, not proof. Rule 30's own period-16 window is a single 117,324-step realisation; its gap from the later speed is about 2.7 standard deviations, and the controlled experiments carry most of the weight.
- Why period 16 is faster is open. The front advances just as often in both eras; after a period-16 advance, fewer cells beyond it happen to fall into step.
- Nothing here proves anything about the Rule 30 prize problems. It does bear on a worry raised next to them, that the ordered left side might one day fluctuate across the centre column. The boundary does change speed when the crystal doubles, but for periods of 24 and up the speed settles at the damage speed, about 0.243 cells per step away from the centre.

## How it was computed

- Edge frame: measure depth from the moving left edge. Then at+1(d) = at(d−2) XOR (at(d−1) OR at(d)), so depth d never depends on deeper cells. Truncating at any depth is exact below it.
- Boundary at step t: the first depth not yet on its periodic tail, read as the first difference between the rows at t + 64 and t. Once a prefix matches with a fixed lag it matches forever, so the test is exact.
- C, 64 cells per machine word, 10,000,000 steps; a Python implementation agrees step for step to 1,000,000. The crystal recurrence was validated against 7,467,185 simulated diagonals.
- Code and data are in the project under `Project2/rule30-front/`.