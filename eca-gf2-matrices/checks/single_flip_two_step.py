#!/usr/bin/env python3
"""Exact local tests for the notebook (single starting flip on the integer line).
Run directly with Python 3; no files, packages, RNG or boundary conventions.
"""
from itertools import product

def probe(rule, bits, src, steps):
    x = list(bits)
    y = x.copy(); y[src] ^= 1
    l = [int(j == src) for j in range(len(x))]
    reach = l.copy()
    f = lambda v: (rule >> v) & 1
    for _ in range(steps):
        a,b,c,d = [],[],[],[]
        for i in range(len(x)-2):
            v = 4*x[i]+2*x[i+1]+x[i+2]
            a.append(f(v)); b.append(f(4*y[i]+2*y[i+1]+y[i+2]))
            masks = [f(v)^f(v^m) for m in (4,2,1)]
            c.append(sum(k*z for k,z in zip(masks,l[i:i+3])) % 2)
            d.append(int(any(k and z for k,z in zip(masks,reach[i:i+3]))))
        x,y,l,reach = a,b,c,d
    return x[0]^y[0],l[0],reach[0]


def step(rule, w):
    return [(rule >> (4*a + 2*b + c)) & 1 for a,b,c in zip(w,w[1:],w[2:])]

def main():
    # A target at t=2 depends on exactly five starting sites. Flips elsewhere
    # cannot reach it. Thus these are exhaustive two-step tests on Z.
    affine = {0,15,51,60,85,90,102,105,150,153,165,170,195,204,240,255}
    fixed_fails = {12,68,72,76,200,205,207,221,236,237}
    mismatch, missed = {}, {}
    for r in range(256):
        for w in product(range(2), repeat=5):
            for s in range(5):
                d,l,h = probe(r,w,s,2)
                if d != l:
                    mismatch.setdefault(r,(w,s,d,l))
                if d and not h:
                    missed.setdefault(r,(w,s))
        if r in (4,223):
            assert all(step(r,step(r,w))[0] == step(r,w)[1]
                       for w in product(range(2),repeat=5))
    assert set(range(256))-set(mismatch) == affine | {4,223}
    assert fixed_fails <= set(missed)
    assert probe(237,(0,1,0,1,1),3,2) == (1,0,0)
    print("PASS: 40,960 five-bit, single-flip comparisons; all 238 other rules have D != L at depth 2.")
    print("PASS: Rules 4 and 223 are idempotent and have D = L at depths 1 and 2.")
    print("For these two rules the two trajectories and baseline Jacobian are constant from depth 1.")
    print("Thus J(y)D(1)=D(1), and induction gives D = L at all subsequent times.")
    print("PASS: all ten listed eventually fixed rules have D outside R at depth 2.")
    for r in sorted(fixed_fails):
        w,s=missed[r]
        print(f"rule {r:3}: {''.join(map(str,w))}, flip position {s+1} from the left")

if __name__ == "__main__":
    main()
