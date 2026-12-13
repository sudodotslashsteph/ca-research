"""Finite exact-integer probes for (odd-prime gap)/2 - 1; standard library only."""
from itertools import count, pairwise, product
from math import isqrt
import json


def odd_primes(number):
    result = []
    for candidate in count(3, 2):
        if all(candidate % d for d in range(3, isqrt(candidate) + 1, 2)):
            result.append(candidate)
            if len(result) == number:
                return result


def differences(row):
    return [abs(right - left) for left, right in pairwise(row)]


def triangle(row):
    while row:
        yield row
        row = differences(row)


def stack_difference(a, b):
    """Count mismatched levels of two integer threshold stacks."""
    return sum((a >= k) ^ (b >= k) for k in range(1, max(a, b)+1))


def single_front(binary_prefix, d):
    """The distinguished right-edge value after all prefix sites have met it."""
    triggers = [row[-1] for row in triangle(binary_prefix)]
    counts = sum(triggers)
    residual = d-counts if d >= counts else (counts-d) % 2
    right_edge = [row[-1] for row in triangle(list(binary_prefix)+[d])]
    expected = d
    for bit, observed in zip(triggers, right_edge[1:], strict=True):
        expected = abs(expected-bit)
        assert observed == expected
    assert residual == right_edge[-1]
    return {"initial_front": d, "trigger_sequence": triggers, "K": counts,
            "front_values": right_edge, "wall_value": residual}


def summarize(initial):
    thresholds = (1, 2)
    # A single binary impulse reaches exactly the odd entries of Pascal's row.
    # Union here means ANY impulse would change it separately, before cancellations.
    seeds = {b: [index for index, value in enumerate(initial) if value > b]
             for b in thresholds}
    stats = {b: {"count": 0, "min_j": None, "last_t": None,
                 "first_outside_union_of_single_seed_xor_supports": None}
             for b in thresholds}
    wall_range = []
    parity = [entry % 2 for entry in initial]
    previous = None
    threshold_stack_updates_checked = 0
    upper = list(initial)
    wall_rows_certified = 0
    first_inconclusive_wall = None
    upper_cells_checked = 0
    for t, row in enumerate(triangle(initial)):
        if previous is not None:
            assert row == [stack_difference(a,b) for a,b in pairwise(previous)]
            threshold_stack_updates_checked += len(row)
        assert parity == [entry % 2 for entry in row]
        assert all(actual <= bound for actual, bound in zip(row, upper, strict=True))
        upper_cells_checked += len(row)
        if upper[0] <= 1:
            wall_rows_certified += 1
        elif first_inconclusive_wall is None:
            first_inconclusive_wall = {"t": t, "upper": upper[0], "actual": row[0]}
        # |a-b| = max(a-b, b-a); each sibling is at least its parity.
        upper = [max(upper[j]-parity[j+1], upper[j+1]-parity[j])
                 for j in range(len(row)-1)]
        parity = [a ^ b for a, b in pairwise(parity)]
        wall_range.append(row[0])
        for j, value in enumerate(row):
            for b in thresholds:
                if value <= b:
                    continue
                result = stats[b]
                result["count"] += 1
                result["min_j"] = j if result["min_j"] is None else min(j, result["min_j"])
                result["last_t"] = t
                # Elementary threshold nesting traced locally across parents.
                assert previous is None or value <= max(previous[j], previous[j+1])
                if result["first_outside_union_of_single_seed_xor_supports"] is None:
                    visible = any(0 <= k-j <= t and ((k-j) & t) == k-j for k in seeds[b])
                    if not visible:
                        result["first_outside_union_of_single_seed_xor_supports"] = {
                            "t": t, "j": j, "value": value,
                            "triangle": list(triangle(initial[j:j+t+1]))
                        }
        previous = row
    assert threshold_stack_updates_checked == len(initial) * (len(initial)-1) // 2
    assert upper_cells_checked == len(initial) * (len(initial)+1) // 2
    wall_certificate = {
        "consecutive_certified_rows_from_t0": (first_inconclusive_wall or {"t": len(initial)})["t"],
        "first_inconclusive_row": first_inconclusive_wall,
        "certified_rows_total": wall_rows_certified,
        "upper_cells_checked": upper_cells_checked
    }
    return {"parity_sibling_wall_certificate": wall_certificate,
            "threshold_stack_updates_checked": threshold_stack_updates_checked, "wall_min": min(wall_range), "wall_max": max(wall_range), "thresholds": stats}


def main():
    primes = odd_primes(513)
    gaps = [right-left for left, right in pairwise(primes)]
    initial = [gap//2 - 1 for gap in gaps]
    assert all(gap == 2 * (value + 1) for gap, value in zip(gaps, initial))
    summaries = {}
    for n in [18, 23, 256, 512]:
        prefix = initial[:n]
        summaries[n] = summarize(prefix)
        # Restore the prime 2; the traditional wall begins one absolute difference later.
        ordinary_rows = list(triangle([2] + primes[:n+1]))
        raw_wall = [row[0] for row in ordinary_rows[1:]]
        assert raw_wall == [1] * len(raw_wall)
        for k, row in enumerate(triangle(prefix), start=1):
            interior = ordinary_rows[k][1:]
            assert interior == [2*(value+(k==1)) for value in row]
        summaries[n]["classical_wall_ones_checked"] = len(raw_wall)
    assert summaries[256]["parity_sibling_wall_certificate"]["first_inconclusive_row"] == {
        "t": 57, "upper": 2, "actual": 0
    }
    first = {}
    for label, condition in [("above_one", lambda v: v>1),
                             ("above_two", lambda v: v>2),
                             ("even_above_two", lambda v: v>2 and v%2==0)]:
        j = next(j for j, v in enumerate(initial) if condition(v))
        first[label] = dict(j=j, pair=primes[j:j+2], value=initial[j],
                            children_t1=differences(initial[j-1:j+2]))
    # The same parity and even the same three-color input need not determine the output.
    pair_examples = [[2, 2], [4, 2], [6, 2]]
    assert [differences(row)[0] for row in pair_examples] == [0, 2, 4]
    # A normalized synthetic gap prefix, with first entry zero just like the prime sample.
    synthetic = [0, 0, 0, 4]
    assert [row[0] for row in triangle(synthetic)] == [0, 0, 0, 4]
    binary_front_cases = 0
    for length in range(1, 9):
        for prefix in product((0,1), repeat=length):
            for d in range(2,11):
                single_front(prefix, d)
                binary_front_cases += 1
    assert binary_front_cases == 4590
    first_seven = initial[:7]
    assert first_seven == [0,0,1,0,1,0,1] and initial[7] == 2
    prime_gasket_counterexample = {
        "first_odd_prime_index": 255,
        "primes": primes[255:261],
        "gaps": gaps[255:260],
        "normalized_gaps": initial[255:260],
        "triangle": list(triangle(initial[255:260]))
    }
    assert prime_gasket_counterexample["normalized_gaps"] == [2,4,9,2,1]
    assert summaries[512]["thresholds"][2]["first_outside_union_of_single_seed_xor_supports"]["j"] == 255
    assert summaries[512]["thresholds"][2]["first_outside_union_of_single_seed_xor_supports"]["t"] == 4
    result = {"single_front_control": {
                  "prefix": first_seven, "prime_data": single_front(first_seven,2),
                  "synthetic": single_front(first_seven,6),
                  "formula": "K is sum of rightmost bits over binary prefix triangle; endpoint d-K if K<=d, else (K-d)%2",
                  "binary_prefix_tests": "every binary prefix of lengths 1 through 8 and d=2 through 10",
                  "binary_prefix_tests_passed": binary_front_cases
              },
              "prime_gasket_counterexample": prime_gasket_counterexample,
              "definition": "p[0]=3; H0(j)=(p[j+1]-p[j])/2-1; H(t+1,j)=abs(H(t,j+1)-H(t,j))",
              "prefix_first_18": initial[:18], "first_real_seed": first,
              "summaries_by_number_of_gaps": summaries,
              "same_parity_and_color_inputs_and_outputs": [(row, differences(row)) for row in pair_examples],
              "synthetic_nonprime_example": list(triangle(synthetic))}
    print(json.dumps(result, indent=2))


if __name__ == "__main__":
    main()
