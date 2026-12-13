When do paths of local sensitivity in a cellular automaton reliably describe the effects of flipping one initial cell? A path records a chain of possible one-step influences, but several influences can cancel or interact during evolution. Path existence and an actual downstream change therefore need not agree.

The setting is an **elementary cellular automaton (ECA)**: an infinite line of binary cells, updated simultaneously by the same rule using each cell and its two nearest neighbors. There are 256 such rules. Compare two trajectories: the **baseline** starts from any chosen configuration; the **perturbed rerun** starts from the same configuration with exactly one cell flipped, then evolves normally under the same rule.

A local input is **sensitive** when flipping that input alone, while holding the other two inputs fixed at their baseline values, changes the next output. Connect each sensitive input to that output, and follow these edges through the baseline trajectory. For a chosen source, target, and elapsed time, write **S** when such a path exists and **E** when the target actually differs in the perturbed rerun. Thus **E ⇒ S** means paths miss no actual effects; **S ⇒ E** means every path-reachable target really changes.

**The interval theorem:** if a rule is **center-permutive**, meaning that flipping the center input always flips the output regardless of its neighbors, then the sites reachable by baseline sensitivity paths form an interval containing every actual changed site at every time. Consequently, every such rule satisfies **E ⇒ S**. The changed sites themselves need not form an interval, and the theorem does not assert the converse.

Combining this theorem with the other rule-family proofs and finite counterexamples gives the complete all-horizon classifications: **32 rules satisfy E ⇒ S, 76 satisfy S ⇒ E, and 10 satisfy both.** Each property is required for every initial configuration, source, target, and elapsed time in the single-flip, infinite-lattice setting. The inclusion arguments have been separately checked symbolically; the computational exclusion certificates were cross-checked by two implementations from the same researcher, not independently executed by the symbolic reviewer. **Novelty is unestablished.**

# Interval theorem

Let x^t = F^t(x), and let y^t be ordinary evolution after flipping one initial source j. Define D_t = {i : x_i^t ≠ y_i^t}, and R_t as the set of sites i reached by a baseline sensitivity path from (j,0) to (i,t). The desired implication is D_t ⊆ R_t.

**Theorem.** Every binary radius-one cellular automaton whose center input is sensitive in every neighborhood satisfies D_t ⊆ R_t for every initial configuration, source, and horizon on the infinite lattice.

The center condition D_c f(l,c,r) = 1 is equivalent to f(l,c,r) = c XOR g(l,r).

## Reachability stays an interval

Initially R₀ = {j}. Suppose R_t = [L,U]. Every site in this interval remains reachable at the next time through its sensitive vertical edge. Radius one permits new reachable sites only at L−1 and U+1. Therefore R\_(t+1) is another nonempty integer interval containing R_t.

## The interval contains every damaged site

At time zero D₀ ⊆ R₀. Assume D_t ⊆ R_t.

For a target i in R_t, its vertical edge already guarantees i in R\_(t+1). For a target i outside R_t, its three-parent neighborhood intersects the interval R_t in at most one site. By induction, at most one parent differs between the trajectories. If none differs, the outputs agree. If one parent differs and the outputs differ, that isolated-parent flip is sensitive on the baseline neighborhood. Its parent is reachable, so its edge reaches i.

Thus D\_(t+1) ⊆ R\_(t+1), completing an all-horizon proof without extrapolating finite searches.

# Center permutive rule examples

| Rule | g(l,r) in f = c XOR g |
| -: | - |
| 54 | l OR r |
| 57 | l OR NOT r |
| 108 | l AND r |
| 156 | l AND NOT r |

Rules **54, 57, 99, 108, 147, 156, 198, and 201** are all directly center-permutive, so the theorem proves E ⇒ S for each. The table gives four examples of the neighbor function g; XOR means addition modulo two. No symmetry transfer is needed. A separate symbolic auditor confirmed the theorem and these eight inclusions without a bounded-search assumption.

For d = x XOR y, the exact perturbation recurrence is:

```text
d'_i = d_i XOR g(x_(i−1), x_(i+1))
       XOR g(x_(i−1) XOR d_(i−1), x_(i+1) XOR d_(i+1)).
```

Together with baseline evolution and sensitivity reachability, this preserves two sufficient invariant constraints: R_t is one nonempty finite interval, and D_t is contained in that interval. **The damage set D_t need not itself be contiguous.** These are sufficient constraints, not a claim that every pair satisfying them is globally reachable. The proof specifically uses binary states, radius one, and a single initial source flip; it does not silently generalize to larger radii or multiple flips.

An initial finite-window abstraction omitted the global interval constraint and produced spurious abstract violations for rules 54, 57, and 156 through window width seven. These were **not CA counterexamples**. Rule 108's abstraction closed at width seven with 8,707 words after 13 rounds. The interval theorem resolves the issue without larger sweeps.

# Complete effect implies path classification

The exact 32-rule inclusion list is:

```text
0,4,8,15,36,51,54,57,60,64,85,90,99,102,105,108,
147,150,153,156,165,170,195,198,201,204,219,223,
239,240,253,255
```

The 32 inclusions split into disjoint families: 16 affine rules; eight additional center-permutive rules; 4/223; 36/219; and the four constant-square rules 8/64/239/253. All 32 inclusion arguments have been independently checked symbolically across the proof audits. Proofs for the other families are preserved in the [one-sided classification report and symbolic addendum](https://chatgpt.com/space/page_fd4f4b362408819189d701e35059a4cd) and the [equality classification report](https://chatgpt.com/space/page_036ab985e360819183f9e5fe4888e510). Exact classification additionally relies on the 224 reported computational exclusions, not independently executed by the symbolic reviewer.

All 224 excluded rules were freshly reproduced and checked with a second implementation by the same researcher: 220 fail at depth two, and 35, 49, 59, 115 first fail at depth three. Separate symbolic review did not execute these certificates, and no proof-assistant certification is claimed.

The complementary question, whether a sensitivity path always produces an actual effect, has a [76-rule S ⇒ E classification](https://chatgpt.com/space/page_fd4f4b362408819189d701e35059a4cd). Its intersection with the 32-rule E ⇒ S class is the [ten-rule equality classification](https://chatgpt.com/space/page_036ab985e360819183f9e5fe4888e510). The checker below verifies the E ⇒ S exclusions, not those two other classifications. Boundary-touching finite grids and rings with aliased variables remain outside the infinite-lattice theorem's stated scope.

# Prior work and remaining literature gaps

A bounded targeted search did not locate the exact interval-containment theorem or the 32/76/10 classifications. **This is not a novelty determination or a systematic exclusion of prior work.** The candidate contribution is the all-depth containment result and exact classifications, not Boolean derivatives, error propagation, or permutivity themselves.

[Mariot, Manzoni and Dennunzio 2020](https://d-nb.info/1214989292/34), section 2, provides the center-permutivity XOR decomposition; section 3, Theorem 1 concerns a different balanced blocked-update property. [Sontag, Molecular Systems Biology and Control](https://www.sontaglab.org/FTPDIR/05cdc_ejc_oct05.pdf), printed pages 31–32, treats coherent signed graphs, equal path-sign parity, and Boolean monotonicity, rather than these trajectory-local support counts.

The full [institutional manuscript of Choudhury et al. 2009, Investigation of global dynamics of cellular automata using Boolean derivatives](https://www.isical.ac.in/~hmg/HMG_files/CA_CAM.pdf) has now been obtained and inspected. Section 4, Theorem 4.1, pages 1340–1342, characterizes f = gradient(f) · x over GF(2) by algebraic normal forms containing only odd-degree terms. Sections 5.3 and 6.3, pages 1345–1349, use the error F(x) XOR J(x)x to capture even-degree terms, not single-flip propagation error or ordinary sensitive-path reachability. Section 7, pages 1349–1350, modifies Jacobians to reconstruct state updates. Its 32 subclasses of eight rules are not the 32 qualifying rules in this study.

No interval-containment theorem or matching classification was found in the inspected full text. This resolves the specific unread-source gap, not the question of novelty. Full-text review of [Vichniac 1990](https://www.sciencedirect.com/science/article/abs/pii/016727899090174N) remains outstanding: publisher access requires access or purchase, and no verified open copy has been located. No payment, external contact, or access bypass was undertaken.

# Research provenance

The interval theorem resolved the eight cases left open by the preceding classification work: 54, 57, 99, 108, 147, 156, 198, and 201. That chronology is background, not an assumption of the theorem.

Source: completed **Test CA causal influence** research report, 16 October 2026, commit `b0c8300fbe303a5bf5c6b68de7b61f1c8ed390b1`. The checkout was reported clean. [Research summary](https://chatgpt.com/space/page_8ad07915d1408191bba1606cf568aab5) · [Earlier one-sided proofs and symbolic addendum](https://chatgpt.com/space/page_fd4f4b362408819189d701e35059a4cd)

# Delivered reproduction archive

**ca-interval-proof-2026-10-16.zip** was successfully saved to Library and delivered as a native attachment to Steph at 18:37 UTC on 16 October 2026. The packaged checker reproduced its output and certificates exactly after extraction.

The archive contains the new interval proof, runnable checker, 224 exclusion certificates, exploratory source, and exact outputs. It is **not a complete archive of all prior research history**.

Archive SHA-256: `c46511924f5f96fa439b9074c41cd3c0a55aafddc96f2ac04de0f1953378fa64`.

# Runnable verification source

Run the following packaged verify.py with Python 3 and the standard library. Source and output below are preserved verbatim from the 16 October 2026 interval-theorem report. The checker writes exclusions.json alongside the script.

```python
"""Standard-library finite checks supporting the interval proof; no lab imports."""
from itertools import product
import json
from pathlib import Path

def f(rule, w):
    return (rule >> (4*w[0]+2*w[1]+w[2])) & 1

def step(rule, row):
    return tuple(f(rule,row[i:i+3]) for i in range(len(row)-2))

def reach(rule, x, s):
    out=[]
    for i in range(len(x)-2):
        w=x[i:i+3]; v=f(rule,w)
        out.append(int(any(s[i+j] and f(rule,w[:j]+(1-w[j],)+w[j+1:]) != v
                           for j in range(3))))
    return tuple(out)

def interval(s):
    ones=[i for i,v in enumerate(s) if v]
    return not ones or ones == list(range(ones[0],ones[-1]+1))

def trial(rule, x, j):
    y=x[:j]+(1-x[j],)+x[j+1:]
    s=tuple(int(i==j) for i in range(len(x)))
    while len(x)>1:
        s,x,y=reach(rule,x,s),step(rule,x),step(rule,y)
    return s[0],int(x[0]!=y[0])

center=[r for r in range(256) if all(f(r,w)!=f(r,(w[0],1-w[1],w[2]))
                                  for w in product((0,1),repeat=3))]
assert center == [51,54,57,60,99,102,105,108,147,150,153,156,195,198,201,204]
print('center-permutive rules:',center)

# A safe site is (baseline bit, perturbed bit, reached bit) with difference <= reached.
safe=[z for z in product((0,1),repeat=3) if (z[0]!=z[1]) <= z[2]]
checks=0
for r in center:
    for block in product(safe,repeat=3):
        x,y,s=map(tuple,zip(*block))
        if not interval(s): continue
        assert (f(r,x)!=f(r,y)) <= reach(r,x,s)[0]
        checks+=1
print('local effect-containment checks:',checks)

checks=0
for r in center:
    for x in product((0,1),repeat=5):
        for s in product((0,1),repeat=5):
            if not interval(s): continue
            assert interval(reach(r,x,s))
            checks+=1
print('local interval-preservation checks:',checks)

for r in (128,254):
    x=(1,1,0,1,1) if r==128 else (0,0,1,0,0)
    assert trial(r,x,2)==(0,1)
print('negative controls (AND, OR): PASS')

# Independently rederive all E=>S exclusions, stopping each rule at its first witness.
witnesses={}; cases=0
for depth in (2,3):
    before=len(witnesses)
    for r in range(256):
        if r in witnesses: continue
        for x in product((0,1),repeat=2*depth+1):
            found=False
            for j in range(len(x)):
                cases+=1
                if trial(r,x,j)==(0,1):
                    witnesses[r]={'depth':depth,'word':''.join(map(str,x)),'source':j}
                    found=True; break
            if found: break
    print('new exclusions at depth',depth,':',len(witnesses)-before)
    if depth==3:
        print('depth-three rules:',
              sorted(r for r,w in witnesses.items() if w['depth']==3))

affine=[]
for r in range(256):
    a=f(r,(0,0,0))
    b=[f(r,tuple(int(i==j) for i in range(3)))^a for j in range(3)]
    if all(f(r,w)==(a ^ (b[0]&w[0]) ^ (b[1]&w[1]) ^ (b[2]&w[2]))
           for w in product((0,1),repeat=3)):
        affine.append(r)
proved=set(affine+center+[4,223,8,64,239,253,36,219])
survivors=set(range(256))-set(witnesses)
assert survivors==proved
print('all-depth proved rules (using prior other-family proofs):',sorted(proved))
print('classification: proved',len(proved),'disproved',len(witnesses),
      'open',len(survivors-proved))
print('exclusion search cases (early stop per rule):',cases)

# A second implementation checks certificates using full rows and isolated global flips.
def fullstep(r,row):
    p=(0,)+row+(0,)
    table={w:(r//(2**(4*w[0]+2*w[1]+w[2])))%2
           for w in product((0,1),repeat=3)}
    return tuple(table[p[i:i+3]] for i in range(len(row)))

for r,w in witnesses.items():
    depth=w['depth']
    x=(0,0)+tuple(map(int,w['word']))+(0,0)
    j=w['source']+2
    y=x[:j]+(1-x[j],)+x[j+1:]
    reached={j}
    for _ in range(depth):
        nx=fullstep(r,x); nr=set()
        for parent in reached:
            isolated=fullstep(r,x[:parent]+(1-x[parent],)+x[parent+1:])
            nr.update(i for i in range(len(x)) if isolated[i]!=nx[i])
        x,y,reached=nx,fullstep(r,y),nr
    target=depth+2
    assert x[target]!=y[target] and target not in reached
print('full-row certificate cross-checks:',len(witnesses))
Path(__file__).with_name('exclusions.json').write_text(
    json.dumps(witnesses,sort_keys=True,indent=2)+'\n')
```

The finite local checks support the symbolic induction. The exclusion search uses shrinking light cones; its second implementation uses full rows with boundaries outside the target's light cone.

# Exact output

```text
center-permutive rules: [51, 54, 57, 60, 99, 102, 105, 108, 147, 150, 153, 156, 195, 198, 201, 204]
local effect-containment checks: 2944
local interval-preservation checks: 8192
negative controls (AND, OR): PASS
new exclusions at depth 2 : 220
new exclusions at depth 3 : 4
depth-three rules: [35, 49, 59, 115]
all-depth proved rules (using prior other-family proofs): [0, 4, 8, 15, 36, 51, 54, 57, 60, 64, 85, 90, 99, 102, 105, 108, 147, 150, 153, 156, 165, 170, 195, 198, 201, 204, 219, 223, 239, 240, 253, 255]
classification: proved 32 disproved 224 open 0
exclusion search cases (early stop per rule): 45014
full-row certificate cross-checks: 224
```
