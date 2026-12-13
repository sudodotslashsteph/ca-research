---
title-meta: Reading a missing prime gap from its neighbors
documentclass: article
fontsize: 11pt
geometry: [letterpaper, left=0.86in, right=0.86in, top=0.75in, bottom=0.72in]
colorlinks: true
urlcolor: teal
header-includes:
  - \usepackage{lmodern,microtype,titlesec,xcolor}
  - \titleformat{\section}{\Large\bfseries\sffamily}{}{0pt}{}
  - \titleformat{\subsection}{\large\bfseries\sffamily\color{teal!70!black}}{}{0pt}{}
  - \titlespacing*{\section}{0pt}{5pt}{6pt}
  - \titlespacing*{\subsection}{0pt}{7pt}{4pt}
---

# Reading a missing prime gap from its neighbors

Hide the gap between two consecutive primes. On each side keep only the *distances* to neighboring primes. Erase the primes themselves, so the two sides can slide. In 40 fresh cases with hidden gap **642**, we allowed every even answer from **2 through 4,096**. Between **18 and 43 extra endpoints per side** sufficed to rule out every wrong answer by divisibility alone.

## Sliding the two sides together

Write $L$ for the offsets on the left, relative to the last prime before the gap, and $R$ for the offsets on the right, relative to the first prime after it. Both lists contain zero. For a proposed gap $g$, the combined offsets are $L\cup(g+R)$. If they fill every residue class modulo a prime $\ell$, every translation contains a multiple of $\ell$. This excludes a realization in primes larger than $\ell$. With $m$ endpoints only primes $\ell\le m$ need checking, since $m$ offsets cannot cover more than $m$ classes. Passing these tests is called **admissibility**. All actual endpoints here exceed the tested primes. Realizing an admissible pattern in consecutive primes is a further condition.

![](flank_plot.png){width=97%}

The plot shows the eight earlier cases under the original ceiling of 642. For the wider ceiling of 4,096, the eight required 18 to 32 extra endpoints per side. We then measured all **40** occurrences in a separate interval starting at $8\times10^{18}$, with width $2^{38}$ and **6,315,292,746** prime starts. Their median first recovery radius was **24.5**. The sample was selected for gap 642. Recovery rates at other gap sizes remain unmeasured.

## The endpoint that ruled out 12

In the hardest fresh case, the last two possibilities after 42 extra endpoints per side were **12 and 642**. Modulo 13 the left anchor could be 4 or 10, while the right had to be 9. The next left endpoint was 1,882 units earlier. Since $-1882\equiv3\pmod{13}$, a left anchor of 10 would put a multiple of 13 there. Now the gap must be $9-4\equiv5\pmod{13}$. **642 passes. 12 fails.**

Steph’s $6n\pm1$ columns also distinguish which flanks can be joined. Pair each fresh left flank with each of the 39 *other* right flanks, keeping a gap of 642 and 581 extra endpoints per side. Of 1,560 ordered joins, **762** pass modulo 6, **250** modulo 30, **48** modulo 210 and **4** modulo 2,310. Adding 13 to the wheel rules out the last four. All 40 original pairings pass.

The ceiling matters. In any finite window of $m$ endpoints, adding a multiple of the product of all primes through $m$ to a proposed gap gives exactly the same admissibility tests. A finite wheel can isolate a gap inside a stated range while leaving infinitely many admissible candidates beyond it.

\newpage

# Estimating how long a gap leaves a trace

The same neighboring gaps feed the Gilbreath difference triangle. Start with normalized row 1, the half-gaps between consecutive odd primes. Each update replaces neighbors by their absolute difference. Take a second copy and shorten only the 642 to 6. This changes one value on row 1 from 321 to 3. Let $T$ be the first row on which all descendants of the edit agree in both copies. Outside its cone the copies already agree, so the effect has ended permanently at $T$.

The eight earlier gaps suggested a short calculation. At **row 65**, read the heights at the two outer edges of the genuine gap’s cone and keep the larger one. It uses just 129 original half-gaps. This number ordered all eight observed lifetimes. We fixed the score, the outcome and how ties would count **before examining the fresh lifetimes**.

![](holdout.png){width=96%}

Among the 40 fresh cases, 729 pairs had the predicted ordering and 47 reversed it. Three pairs tied only on score and one only on lifetime. That is **729 of 776 comparable pairs (93.94%)**, with $T$ ranging from 65 to 593. These pair counts reuse the same 40 observations.

## What the two edges miss

At the gap starting at **8,000,000,054,855,935,669**, both outer heights were **zero** on row 65. Inside, **25 cells** still differed between the two copies. One genuine cell had height **60**. Complete agreement came on row **173**. This is a concrete reason to follow the interior even when the edges have gone quiet.

The divisibility test on page 1 measures something different. Nine fresh gaps all needed radius 18 to be uniquely identified among even candidates through 1,024. Their agreement rows ranged from **65 to 521**. The same amount of arithmetic information can identify neighborhoods with very different difference triangles.

\newpage

# Moving one prime across a midpoint

For three consecutive primes $p<q<r$, swapping the two gaps reflects the middle endpoint across $(p+r)/2$ to $q'=p+r-q$. If the gaps are unequal, $q'$ is a different integer strictly between two consecutive primes and is therefore composite. Every other endpoint stays fixed. This lets us change the **order** of two gaps while preserving their sizes and the distance between the outside endpoints.

In each of the 40 fresh neighborhoods, we tried the seven adjacent swaps among the eight nearest gaps on each flank. The central 642 stayed fixed throughout. Of 560 pairs, 9 had equal gaps. For **37 unequal swaps**, $q'\equiv q\pmod{12}$, so every L/R label and every mod-4 residue was preserved. In each rearranged neighborhood we measured the effect of shortening 642 to 6 again. Its agreement row changed in **30 of the 37** cases, moving earlier in 19 and later in 11.

![](reflection.png){width=96%}

The largest decrease was at the gap starting at **8,000,000,030,086,156,679**. Swapping ordinary gaps 18 and 30 on its left moved the middle endpoint by just 12 and changed the lifetime from **280 to 101**. The reflected integer’s least prime factor was 47. In another case the smallest factor was **26,357** and the lifetime moved from 362 to 385. These rearrangements are synthetic interventions on genuine prime neighborhoods.

## A limit to any fixed wheel

For every modulus $W\ge1$ and every reduced residue $a\pmod W$, there are infinitely many genuine consecutive prime triples with unequal gaps for which the reflected composite has **the same residue as the original middle prime modulo $W$**. Thus any fixed wheel can miss an invalid swap at its actual location.

This follows from Theorem 1 of Banks, Freiberg and Turnage-Butterbaugh. For sufficiently many indices $i=1,\ldots,k$, take offsets $b_i=a+W2^i$. They are coprime to $W$. They occupy a single class modulo each prime dividing $2W$ and omit $a$ modulo every other prime. Their tuple is admissible. The theorem gives a fixed triple of forms $Wn+b_i$ taking consecutive prime values infinitely often. For $i<j<l$, the first gap $W(2^j-2^i)$ is strictly smaller than the second $W(2^l-2^j)$. Reflection puts $q'$ strictly between the second and third primes in their common residue class. This corollary concerns arbitrary gaps. It supplies no lifetime claim or specified gap size. [Banks, Freiberg and Turnage-Butterbaugh, *Consecutive primes in tuples*](https://doi.org/10.4064/aa167-3-4)

\newpage

# Two prime blocks realize the first interior signal

The previous note built a periodic half-gap sequence in which two outer edges agree after two updates and an interior difference survives forever. We looked for the first few steps in genuine consecutive primes. The blocks beginning at **2,081,861** and **9,689,177** give an exact match. All six corresponding endpoints agree modulo 12. Subtracting each block’s starting prime gives the offsets above the two triangles.

![](prime-launch.png){width=96%}

The two lists of five half-gaps differ only at the center, 3 versus 9. Two updates later the outside cells agree, with **9 versus 3** between them. One more update gives **$(6,6)$ versus $(0,0)$**. At the last tip visible from these six primes, both are zero. Thus the interior signal lasts one step beyond the matching edges in two genuine blocks.

## Where the periodic explanation stops

To continue the full unedited periodic neighborhood one more step on both sides, eight prime endpoints would need offsets
$$0,\;6,\;18,\;42,\;48,\;54,\;66,\;90.$$
They cover **all five residues modulo 5**. No translation above 5 can consist entirely of primes. The actual next prime on each side gives extended three-step rows $(2,6,6,1)$ and $(1,0,0,1)$. The two interior differences persist, and the new left edges already differ.

The modular obstruction eliminates one exact periodic continuation. Gilbreath’s conjecture at all depths remains open. A question these measurements sharpen is how large a signal can still be present in the *interior* of a genuine cone after both edges become small.
