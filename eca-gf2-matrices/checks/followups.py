#!/usr/bin/env python3
"""Section 8 follow-ups, standard library only.

Run from eca-gf2-matrices/:  python3 checks/followups.py
Writes checks/followups-output.txt. Seeded; a few seconds.
Reads ../ca-damage-propagation/checks/classification-results.json from this repository.
1. Which rules are "eventually fixed" (F^(k+1) = F^k as block maps, k <= 3), and how that
   accounts for the 8 D-subset-R rules that are neither affine nor centre-permutive.
2. How closely the mod-2 Jacobian product L(t) tracks actual damage D(t), per rule.
"""
import itertools, json, os, random, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = []
def say(*a):
    s = " ".join(str(x) for x in a); print(s); OUT.append(s)
failed = False
def check(name, ok):
    global failed
    say(("PASS " if ok else "FAIL ") + name); failed |= not ok

bit = lambda r, c: (r >> c) & 1
cls = json.load(open(os.path.join(HERE, "..", "..", "ca-damage-propagation", "checks", "classification-results.json")))
C, G = set(cls["contains"]), set(cls["guarantees"])
def anf(r): return [sum(bit(r, c) for c in range(8) if (c & ~m) == 0) % 2 for m in range(8)]
affine = {r for r in range(256) if not any(anf(r)[m] for m in (3, 5, 6, 7))}
cp = {r for r in range(256) if (lambda a: a[2] == 1 and not (a[3] or a[6] or a[7]))(anf(r))}

# ---------- 1. eventually fixed rules ----------
def block(r, w, k):
    for _ in range(k): w = [bit(r, 4 * w[i - 1] + 2 * w[i] + w[i + 1]) for i in range(1, len(w) - 1)]
    return w
def settle(r, kmax=3):
    for k in range(kmax + 1):
        if all(block(r, list(w), k + 1)[0] == block(r, list(w), k)[1] for w in itertools.product((0, 1), repeat=2 * k + 3)):
            return k
    return None
K = {r: settle(r) for r in range(256)}
for k in range(4):
    rs = [r for r in range(256) if K[r] == k]
    say("F^(%d) = F^(%d): %d rules %s" % (k + 1, k, len(rs), rs))
say("never settles by k = 3:", sum(v is None for v in K.values()), "rules")
EF = {r for r in range(256) if K[r] is not None}
exc = sorted(C - affine - cp)
check("the 8 leftover D-subset-R rules are all eventually fixed (k <= 2)", exc == [4, 8, 36, 64, 219, 223, 239, 253] and all(K[r] in (1, 2) for r in exc))
check("every D-subset-R rule is affine, centre-permutive or eventually fixed", C <= affine | cp | EF)
say("eventually fixed but NOT D-subset-R:", sorted(EF - C))
check("negative control: eventually fixed alone is not sufficient (10 counterexamples)", len(EF - C) == 10)
say("eventually fixed rules in R-subset-D:", sorted(EF & G))
for r in (8, 64, 239, 253):
    check("Rule %d: F^2 is constant (all damage gone after 2 steps)" % r,
          len({block(r, list(w), 2)[0] for w in itertools.product((0, 1), repeat=5)}) == 1)

# ---------- 2. L(t) versus D(t): bit-parallel rows on a ring ----------
N, T, RUNS = 161, 60, 30
MASK = (1 << N) - 1
rol = lambda x: ((x << 1) | (x >> (N - 1))) & MASK     # cell i takes cell i-1 (left neighbour)
ror = lambda x: ((x >> 1) | (x << (N - 1))) & MASK     # cell i takes cell i+1 (right neighbour)
def table_fn(r):
    # returns f(P, Q, R) on bit-rows as XOR of AND-monomials (ANF), plus the three derivatives
    a = anf(r)
    def f(P, Q, R):
        mons = [MASK, R, Q, Q & R, P, P & R, P & Q, P & Q & R]; v = 0
        for m in range(8):
            if a[m]: v ^= mons[m]
        return v
    return f
def run(r, rng):
    f = table_fn(r)
    x = rng.getrandbits(N); y = x ^ (1 << (N // 2)); L = 1 << (N // 2)
    sym = uni = 0; first = None
    for t in range(1, T + 1):
        P, Q, R = rol(x), x, ror(x)
        base = f(P, Q, R)
        dp, dq, dr = base ^ f(P ^ MASK, Q, R), base ^ f(P, Q ^ MASK, R), base ^ f(P, Q, R ^ MASK)
        L = (dp & rol(L)) ^ (dq & L) ^ (dr & ror(L))
        x, y = base, f(rol(y), y, ror(y))
        D = x ^ y
        sym += bin(D ^ L).count("1"); uni += bin(D | L).count("1")
        if first is None and D != L: first = t
    return sym, uni, first
rng = random.Random(2026)
stats = {}
for r in range(256):
    S = U = 0; firsts = []
    for _ in range(RUNS):
        s, u, fst = run(r, rng); S += s; U += u; firsts.append(fst)
    stats[r] = (S / U if U else 0.0, firsts)
always = sorted(r for r in range(256) if all(f is None for f in stats[r][1]))
say("D(t) = L(t) in every sampled run (%d runs, %d cells, %d steps):" % (RUNS, N, T), always)
check("those are exactly the 16 affine rules plus Rules 4 and 223", always == sorted(affine | {4, 223}))
check("D(1) = L(1) for every rule (no first divergence at t = 1)", all(f != 1 for r in range(256) for f in stats[r][1]))
def klass(r): return "Exact" if r in C and r in G else "Contains" if r in C else "Guarantees" if r in G else "Neither"
for k in ("Exact", "Contains", "Guarantees", "Neither"):
    v = [stats[r][0] for r in range(256) if klass(r) == k]
    say("class %-10s rules %3d  mean mismatch |D xor L| / |D or L| = %.3f" % (k, len(v), sum(v) / len(v)))
for r in (30, 110, 54, 90, 184, 128):
    fs = sorted(f for f in stats[r][1] if f is not None)
    say("rule %3d mismatch %.3f  first divergence: median %s, never in %d/%d runs" % (
        r, stats[r][0], fs[len(fs) // 2] if fs else "-", sum(f is None for f in stats[r][1]), RUNS))
json.dump({r: round(stats[r][0], 4) for r in range(256)}, open(os.path.join(HERE, "mismatch.json"), "w"))
say("ALL PASS" if not failed else "SOME CHECKS FAILED")
open(os.path.join(HERE, "followups-output.txt"), "w").write("\n".join(OUT) + "\n")
sys.exit(1 if failed else 0)
