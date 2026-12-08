#!/usr/bin/env python3
"""Standard-library checks for every number in the GF(2) matrices notebook.

Run from eca-gf2-matrices/:  python3 checks/gf2_checks.py
Writes checks/gf2-output.txt beside itself. Seeded; takes a few seconds.
Neighbourhood code c = 4p + 2q + r; monomial mask m uses the same bits (p=4, q=2, r=1).
"""
import json, os, random, sys

HERE = os.path.dirname(os.path.abspath(__file__))
OUT = []
def say(*a):
    s = " ".join(str(x) for x in a); print(s); OUT.append(s)
def check(name, ok):
    say(("PASS " if ok else "FAIL ") + name)
    if not ok: check.failed = True
check.failed = False

bit = lambda r, c: (r >> c) & 1
NAMES = {0: "1", 1: "r", 2: "q", 3: "qr", 4: "p", 5: "pr", 6: "pq", 7: "pqr"}

# ---------- 1. Sierpinski / Moebius matrix ----------
S8 = [[1 if (c & ~m) == 0 else 0 for c in range(8)] for m in range(8)]   # row m, column c: c subset of m
def matvec(M, v): return [sum(a * b for a, b in zip(row, v)) % 2 for row in M]
def matmul(A, B): return [[sum(A[i][k] * B[k][j] for k in range(len(B))) % 2 for j in range(len(B[0]))] for i in range(len(A))]
I8 = [[int(i == j) for j in range(8)] for i in range(8)]
check("S8 . S8 = I (mod 2)", matmul(S8, S8) == I8)

def vec(r): return [bit(r, c) for c in range(8)]
def anf(r): return matvec(S8, vec(r))
def deg(r):
    a = anf(r); ms = [m for m in range(8) if a[m]]
    return max(bin(m).count("1") for m in ms) if ms else -1
def poly(r): return " + ".join(NAMES[m] for m in (0, 4, 2, 1, 6, 5, 3, 7) if anf(r)[m]) or "0"
def evalpoly(a, c): return sum(a[m] for m in range(8) if (m & ~c) == 0) % 2   # monomial m is 1 iff its vars are all 1
check("ANF evaluates back to every rule's table (256 rules x 8 inputs)",
      all(evalpoly(anf(r), c) == bit(r, c) for r in range(256) for c in range(8)))
S8T = [list(col) for col in zip(*S8)]
check("negative control: transposed S8 does NOT reproduce the tables",
      not all(evalpoly(matvec(S8T, vec(r)), c) == bit(r, c) for r in range(256) for c in range(8)))
say("Rule 30 =", poly(30), "| Rule 110 =", poly(110), "| Rule 54 =", poly(54))
check("Rule 30 = p + q + r + qr", poly(30) == "p + q + r + qr")
basis = {NAMES[m]: sum(S8[c][m] << c for c in range(8)) for m in range(8)}
say("basis rules:", basis)
check("Rule 30 = 240 xor 204 xor 170 xor 136", basis["p"] ^ basis["q"] ^ basis["r"] ^ basis["qr"] == 30)
counts = {}
for r in range(256): counts[deg(r)] = counts.get(deg(r), 0) + 1
say("degree counts (-1 = zero rule):", dict(sorted(counts.items())))
check("degree counts 1/1/14/112/128", counts == {-1: 1, 0: 1, 1: 14, 2: 112, 3: 128})
check("pqr term iff odd popcount", all(anf(r)[7] == bin(r).count("1") % 2 for r in range(256)))

# ---------- 2. symmetries ----------
mirc = lambda c: int(format(c, "03b")[::-1], 2)
mirror = lambda r: sum(bit(r, c) << mirc(c) for c in range(8))
comp = lambda r: sum((1 - bit(r, 7 - c)) << c for c in range(8))
orbit = lambda r: sorted({r, mirror(r), comp(r), mirror(comp(r))})
check("orbit(30) = [30, 86, 135, 149]", orbit(30) == [30, 86, 135, 149])
check("88 equivalence classes", len({min(orbit(r)) for r in range(256)}) == 88)
Pm = [[int(i == mirc(j)) for j in range(8)] for i in range(8)]
check("S8 Pm S8 = Pm (mirror commutes with S8)", matmul(matmul(S8, Pm), S8) == Pm)
check("degree constant on symmetry classes except {0,255}",
      all(len({deg(x) for x in orbit(r)}) == 1 for r in range(1, 255)))

# ---------- 3. affine rules as matrix powers ----------
affine = [r for r in range(256) if deg(r) <= 1]
say("affine rules:", affine)
check("16 affine rules", len(affine) == 16)
def step(r, row):
    n = len(row); return [bit(r, 4 * row[i - 1] + 2 * row[i] + row[(i + 1) % n]) for i in range(n)]
def ring(r, n):
    a = anf(r); M = [[0] * n for _ in range(n)]
    for i in range(n):
        M[i][(i - 1) % n] ^= a[4]; M[i][i] ^= a[2]; M[i][(i + 1) % n] ^= a[1]
    return M
def mpow(M, t):
    P = [[int(i == j) for j in range(len(M))] for i in range(len(M))]
    for _ in range(t): P = matmul(P, M)
    return P
rng = random.Random(2026)
ok = True
for r in affine:
    x = [rng.randint(0, 1) for _ in range(41)]; y = x[:]; M = ring(r, 41); a0 = anf(r)[0]
    for t in range(30):
        x = step(r, x); y = [(v + a0) % 2 for v in matvec(M, y)]
        ok &= x == y
check("affine rules: row(t+1) = M row(t) + a0 reproduces direct simulation (41 cells, 30 steps)", ok)
M90 = ring(90, 33)
def diagonals(P): return sorted({(j - i) % len(P) for i in range(len(P)) for j in range(len(P)) if P[i][j]})
for k in (1, 2, 4, 8):
    say("Rule 90, ring 33: M^%d has nonzero diagonals at offsets %s" % (k, diagonals(mpow(M90, k))))
check("M^1, M^2, M^4, M^8 each have exactly two diagonals", all(len(diagonals(mpow(M90, k))) == 2 for k in (1, 2, 4, 8)))
check("M^13 = M^8 M^4 M", mpow(M90, 13) == matmul(matmul(mpow(M90, 8), mpow(M90, 4)), M90))
M16 = ring(90, 16)
check("Rule 90 on 16 cells: M^7 != 0 and M^8 = 0",
      any(map(any, mpow(M16, 7))) and not any(map(any, mpow(M16, 8))))
lin = [r for r in range(256) if all(
    (lambda a, b: step(r, [u ^ v for u, v in zip(a, b)]) == [u ^ v for u, v in zip(step(r, a), step(r, b))])(
        [rng.randint(0, 1) for _ in range(20)], [rng.randint(0, 1) for _ in range(20)]) for _ in range(20))]
say("rules passing F(a+b) = F(a)+F(b) on 20 random pairs:", lin)
check("exactly the 8 linear rules pass", lin == [0, 60, 90, 102, 150, 170, 204, 240])

# ---------- 4. centre-cell polynomial growth (bitset truth tables) ----------
def rep_mask(s, N):   # bits x in [0,N) with bit s-position of x == 0, i.e. pattern (2^s zeros-high) repeated
    block = (1 << s) - 1; period = 2 * s
    return block * (((1 << N) - 1) // ((1 << period) - 1))
def centre_anf(rule, t):
    n = 2 * t + 1; N = 1 << n; full = (1 << N) - 1
    low = [rep_mask(1 << i, N) for i in range(n)]          # low[i]: x with bit i == 0
    row = [full ^ low[n - 1 - k] for k in range(n)]        # cell k (k=0 leftmost) is bit n-1-k of x
    a = anf(rule)
    for _ in range(t):
        new = []
        for i in range(1, len(row) - 1):
            P, Q, R = row[i - 1], row[i], row[i + 1]
            mons = [full, R, Q, Q & R, P, P & R, P & Q, P & Q & R]
            v = 0
            for m in range(8):
                if a[m]: v ^= mons[m]
            new.append(v)
        row = new
    f = row[0]
    for i in range(n):
        f ^= (f & low[i]) << (1 << i)
    return f, n
def stats(f, n):
    s = bin(f)[2:]; L = len(s); best = -1; tops = []; pos = s.find("1")
    while pos != -1:
        x = L - 1 - pos; d = bin(x).count("1")
        if d > best: best, tops = d, [x]
        elif d == best: tops.append(x)
        pos = s.find("1", pos + 1)
    return bin(f).count("1"), best, [format(x, "0%db" % n) for x in tops]
tmax = int(sys.argv[1]) if len(sys.argv) > 1 else 11
for rule in (90, 150, 110, 54):
    say("rule %d centre cell {terms, degree} t=1..8:" % rule, [stats(*centre_anf(rule, t))[:2] for t in range(1, 9)])
ok = True
for t in range(1, tmax + 1):
    terms, d, tops = stats(*centre_anf(30, t))
    say("rule 30 t=%d terms=%d degree=%d top-degree terms=%d first=%s" % (t, terms, d, len(tops), tops[0]))
    if t >= 2: ok &= d == 2 * t - 1
    if t >= 3: ok &= tops == ["00" + "1" * (2 * t - 1)]
check("rule 30: degree 2t-1 (t>=2), unique top term = rightmost 2t-1 cells (t>=3), up to t=%d" % tmax, ok)

# ---------- 5. damage: Jacobian products ----------
def triple(r, x0, src, T):
    n = len(x0); x = x0[:]; y = x0[:]; y[src] ^= 1
    L = [0] * n; R = [0] * n; L[src] = R[src] = 1; res = []
    for _ in range(T):
        nl = [0] * n; nr = [0] * n
        for i in range(n):
            c = 4 * x[i - 1] + 2 * x[i] + x[(i + 1) % n]
            for k, j in ((2, i - 1), (1, i), (0, (i + 1) % n)):
                if bit(r, c) != bit(r, c ^ (1 << k)):
                    nl[i] ^= L[j]; nr[i] |= R[j]
        x, y, L, R = step(r, x), step(r, y), nl, nr
        res.append(([u ^ v for u, v in zip(x, y)], L, R))
    return res
okLR = okDL = True
for r in range(256):
    for _ in range(3):
        for D, L, R in triple(r, [rng.randint(0, 1) for _ in range(81)], 40, 30):
            okLR &= all(l <= q for l, q in zip(L, R))
            if r in affine: okDL &= D == L
check("L(t) subset of R(t) for all 256 rules (3 random rows each, 81-cell ring, 30 steps, no wrap)", okLR)
check("D(t) = L(t) for the 16 affine rules (same runs)", okDL)
check("negative control: D(t) != L(t) somewhere for Rule 30 and Rule 54",
      all(any(D != L for D, L, R in triple(r, [rng.randint(0, 1) for _ in range(81)], 40, 30)) for r in (30, 54)))

cls = json.load(open(os.path.join(HERE, "..", "..", "ca-damage-propagation", "checks", "classification-results.json")))
contains, guarantees = set(cls["contains"]), set(cls["guarantees"])
cp = {r for r in range(256) if (lambda a: a[2] == 1 and not (a[3] or a[6] or a[7]))(anf(r))}
check("16 centre-permutive rules, all in D subset R", len(cp) == 16 and cp <= contains)
check("all 16 affine rules in D subset R", set(affine) <= contains)
exc = sorted(contains - set(affine) - cp)
say("D subset R rules that are neither affine nor centre-permutive:", exc, "orbits:", sorted({tuple(orbit(r)) for r in exc}))
check("exceptional set = [4, 8, 36, 64, 219, 223, 239, 253]", exc == [4, 8, 36, 64, 219, 223, 239, 253])
def unate(r):
    for k in (1, 2, 4):
        d = {bit(r, c | k) - bit(r, c) for c in range(8) if not c & k}
        if 1 in d and -1 in d: return False
    return True
U = {r for r in range(256) if unate(r)}
say("unate rules:", len(U), "| R subset D rules:", len(guarantees), "| R subset D but not unate:", sorted(guarantees - U))
check("every R subset D rule is unate (104 unate)", guarantees <= U and len(U) == 104)
table = {}
for r in range(256):
    k = ("Exact" if r in contains and r in guarantees else "Contains damage" if r in contains
         else "Guarantees damage" if r in guarantees else "Neither")
    table.setdefault(k, {}).setdefault(deg(r), 0); table[k][deg(r)] += 1
say("class x degree:", {k: dict(sorted(v.items())) for k, v in sorted(table.items())})

say("ALL PASS" if not check.failed else "SOME CHECKS FAILED")
open(os.path.join(HERE, "gf2-output.txt"), "w").write("\n".join(OUT) + "\n")
sys.exit(1 if check.failed else 0)
