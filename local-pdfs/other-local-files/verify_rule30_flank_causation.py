#!/usr/bin/env python3
"""
Standalone Verification Suite:
Counterfactual Strict Causation and Asymmetric Period-Doubling in Rule 30
Authors: Steph & Argon (October 2026)
Standard library only. Run: python3 verify_rule30_flank_causation.py
"""

def generate_rule30(max_t: int):
    rows = [[1]]
    for _ in range(1, max_t + 1):
        prev = [0, 0] + rows[-1] + [0, 0]
        nxt = [prev[i - 1] ^ (prev[i] | prev[i + 1]) for i in range(1, len(prev) - 1)]
        rows.append(nxt)
    return rows


def main():
    print("Simulating Rule 30 through t = 1050...")
    rows = generate_rule30(1050)

    def get_cell(t, x):
        if t < 0 or abs(x) > t:
            return 0
        return rows[t][t + x]

    def get_a(t, d):
        return rows[t][d] if 0 <= d < len(rows[t]) else 0

    def get_b(t, d):
        idx = 2 * t - d
        return rows[t][idx] if (d >= 0 and 0 <= idx < len(rows[t])) else 0

    # 1. Verify Moving-Edge Recurrences and Theorem 1 (Strict Causal Degree Identity)
    for t in range(1, 150):
        for d in range(2 * t + 1):
            assert get_a(t, d) == (get_a(t - 1, d - 2) ^ (get_a(t - 1, d - 1) | get_a(t - 1, d)))
            assert get_b(t, d) == (get_b(t - 1, d) ^ (get_b(t - 1, d - 1) | get_b(t - 1, d - 2)))
        for x in range(-t + 1, t):
            p, q, r = get_cell(t - 1, x - 1), get_cell(t - 1, x), get_cell(t - 1, x + 1)
            actual = p ^ (q | r)
            deg = ((p ^ 1) ^ (q | r) != actual) + (p ^ ((q ^ 1) | r) != actual) + (p ^ (q | (r ^ 1)) != actual)
            assert deg == 3 - q - r
    print("[PASS] Theorem 1 & Moving-Edge Recurrences verified across spacetime.")

    # 2. Verify Theorem 2 (Left-Flank Causal Reset & All-Zero Shield Law)
    t0_L = 750
    left_periods = []
    left_all_zero = []
    P_prefix = []
    cur_max = 1
    for d in range(451):
        seq = [get_a(t, d) for t in range(t0_L, t0_L + 256)]
        per = next(p for p in (1, 2, 4, 8, 16, 32) if all(seq[i] == seq[i + p] for i in range(128)))
        left_periods.append(per)
        left_all_zero.append(all(get_a(t, d) == 0 for t in range(t0_L, t0_L + 128)))
        cur_max = max(cur_max, per)
        P_prefix.append(cur_max)

    all_zero_depths = [d for d, z in enumerate(left_all_zero) if z]
    doubling_depths = [d for d in range(1, 451) if P_prefix[d] > P_prefix[d - 1]]
    assert all_zero_depths == [2, 7, 28, 399]
    assert doubling_depths == [3, 8, 29, 400]
    print(f"[PASS] Theorem 2 verified: Left all-zero shields at d-1 = {all_zero_depths} -> Prefix period doubles exclusively at d = {doubling_depths}.")

    # 3. Verify Theorem 3 (Right-Flank Parity Integration & Degree-3 Criterion)
    t0_R = 100
    P = 1
    right_doublings = []
    for d in range(1, 21):
        F_cycle = [get_b(t, d - 1) | get_b(t, d - 2) for t in range(t0_R, t0_R + P)]
        ones_count = sum(F_cycle)
        predicted_P = P * 2 if (ones_count % 2 == 1) else P
        seq = [get_b(t, d) for t in range(t0_R, t0_R + 512)]
        actual_P = next(p for p in (1, 2, 4, 8, 16, 32, 64, 128, 256) if all(seq[i] == seq[i + p] for i in range(256)))
        assert predicted_P == actual_P
        if actual_P > P:
            right_doublings.append(d)
        P = actual_P
    assert right_doublings == [1, 3, 4, 6, 7, 9, 15, 16]
    print(f"[PASS] Theorem 3 verified: Right flank period doubles at d = {right_doublings}, reaching P = {P} at d = 16.")


if __name__ == "__main__":
    main()
