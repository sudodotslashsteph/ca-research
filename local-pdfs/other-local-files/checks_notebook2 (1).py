#!/usr/bin/env python3
"""Independent verification of every claim in Notebook #2:
   'The Algebraic Degree Zoo & a Nonlinear Freshman's Dream'.
   Standard library only; runs in ~2 seconds.
"""

from collections import defaultdict


def rule_anf(r: int) -> list[int]:
    a = [(r >> c) & 1 for c in range(8)]
    for b in range(3):
        step = 1 << b
        for s in range(8):
            if s & step:
                a[s] ^= a[s ^ step]
    return a


def mirror_rule(r: int) -> int:
    res = 0
    for c in range(8):
        mc = ((c & 1) << 2) | (c & 2) | ((c >> 2) & 1)
        if (r >> mc) & 1:
            res |= 1 << c
    return res


def comp_rule(r: int) -> int:
    res = 0
    for c in range(8):
        if not ((r >> (7 - c)) & 1):
            res |= 1 << c
    return res


def orbit(r: int) -> list[int]:
    return sorted({r, mirror_rule(r), comp_rule(r), mirror_rule(comp_rule(r))})


def precompute_inputs(t: int):
    n = 2 * t + 1
    N = 1 << n
    row = []
    for i in range(n):
        period = 1 << (n - 1 - i)
        block = ((1 << period) - 1) << period
        val = 0
        reps_cnt = N // (2 * period)
        chunk = block
        width = 2 * period
        while reps_cnt > 0:
            if reps_cnt & 1:
                val = (val << width) | chunk
            reps_cnt >>= 1
            if reps_cnt:
                chunk = (chunk << width) | chunk
                width <<= 1
        row.append(val)
    return n, N, row


def centre_anf_stats(r: int, t: int, inp):
    n, N, init_row = inp
    row = list(init_row)
    a = rule_anf(r)
    ones_mask = (1 << N) - 1
    for _ in range(t):
        new_row = []
        for i in range(1, len(row) - 1):
            p, q, rr = row[i - 1], row[i], row[i + 1]
            res = ones_mask if a[0] else 0
            if a[1]:
                res ^= rr
            if a[2]:
                res ^= q
            if a[3]:
                res ^= q & rr
            if a[4]:
                res ^= p
            if a[5]:
                res ^= p & rr
            if a[6]:
                res ^= p & q
            if a[7]:
                res ^= p & q & rr
            new_row.append(res)
        row = new_row
    f_int = row[0]
    f = [(f_int >> s) & 1 for s in range(N)]
    for b in range(n):
        step = 1 << b
        for s in range(N):
            if s & step:
                f[s] ^= f[s ^ step]
    ones = [s for s, v in enumerate(f) if v]
    if not ones:
        return 0, -1, 0, []
    max_deg = max(s.bit_count() for s in ones)
    top = [format(s, f"0{n}b") for s in ones if s.bit_count() == max_deg]
    return len(ones), max_deg, len(top), top


def main():
    # 1. Left-permutive rules == exact multiples of 15
    lp = [r for r in range(256) if rule_anf(r)[4:] == [1, 0, 0, 0]]
    assert lp == [15 * k for k in range(1, 17)], f"Mismatch: {lp}"
    print("[PASS] All 16 left-permutive rules are exact multiples of 15.")

    # 2. Three-way split of the 8 nonlinear left-permutive rules (t=1..6)
    inps = {t: precompute_inputs(t) for t in range(1, 7)}
    expected_degs = {
        30: [2, 3, 5, 7, 9, 11],
        135: [2, 3, 5, 7, 9, 11],
        120: [2, 3, 5, 7, 9, 11],
        225: [2, 3, 5, 7, 9, 11],
        45: [2, 3, 4, 6, 8, 10],
        75: [2, 3, 4, 6, 8, 10],
        180: [2, 3, 4, 5, 6, 7],
        210: [2, 3, 4, 5, 6, 7],
    }
    for r, exp in expected_degs.items():
        got = [centre_anf_stats(r, t, inps[t])[1] for t in range(1, 7)]
        assert got == exp, f"Rule {r}: got {got}, expected {exp}"
    print("[PASS] Three-way split of all 8 nonlinear left-permutive rules verified for t=1..6.")

    # 3. Rule 180 Nonlinear Freshman's Dream at t=1, 2, 4, 8 (exhaustive!)
    for m in (1, 2, 4, 8):
        n, N, init_row = precompute_inputs(m)
        ones_mask = (1 << N) - 1
        row = list(init_row)
        for _ in range(m):
            row = [row[i - 1] ^ (row[i] & (ones_mask ^ row[i + 1])) for i in range(1, len(row) - 1)]
        prod = ones_mask
        for idx in range(1, n - 1, 2):
            prod &= init_row[idx]
        pred = init_row[0] ^ (prod & (ones_mask ^ init_row[n - 1]))
        assert row[0] == pred, f"Rule 180 closed form failed at t={m}"
    print("[PASS] Rule 180 closed form verified exhaustively at t = 1, 2, 4, 8 (up to 131,072 inputs).")

    # 4. Rule 210 (Keccak chi) closed form at t=1, 2, 4, 8 (exhaustive!)
    for m in (1, 2, 4, 8):
        n, N, init_row = precompute_inputs(m)
        ones_mask = (1 << N) - 1
        row = list(init_row)
        for _ in range(m):
            row = [row[i - 1] ^ ((ones_mask ^ row[i]) & row[i + 1]) for i in range(1, len(row) - 1)]
        prod = ones_mask
        for idx in range(1, n - 1, 2):
            prod &= ones_mask ^ init_row[idx]
        pred = init_row[0] ^ (prod & init_row[n - 1])
        assert row[0] == pred, f"Rule 210 closed form failed at t={m}"
    print("[PASS] Rule 210 (Keccak chi) closed form verified exhaustively at t = 1, 2, 4, 8.")

    # 5. 88 equivalence classes count + showcase checks
    reps = sorted({orbit(r)[0] for r in range(256)})
    assert len(reps) == 88
    assert [centre_anf_stats(128, t, inps[t])[:2] for t in range(1, 7)] == [(1, 2 * t + 1) for t in range(1, 7)]
    assert [centre_anf_stats(108, t, inps[t])[:2] for t in range(1, 7)] == [(2, 2), (4, 3), (18, 5), (4, 3), (18, 5), (4, 3)]
    assert [centre_anf_stats(7, t, inps[t])[1] for t in range(1, 7)] == [3, 5, 4, 7, 6, 9]
    print("[PASS] All 88-class zoo landmarks (Rule 128, Rule 108, Rule 7) verified.")


if __name__ == "__main__":
    main()