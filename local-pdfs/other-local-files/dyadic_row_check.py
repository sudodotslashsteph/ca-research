"""Witness counts at a remote dyadic row. Requires NumPy, SymPy and primecount.

Run with --primecount /path/to/primecount to check the prime rank by a separate
prime-counting algorithm. The default reuses the recorded first prime. Supply
--figure to regenerate the figure (requires Matplotlib).
"""
import argparse
from itertools import count, islice
from pathlib import Path
import subprocess

import numpy as np
from sympy import isprime

from wall_window_check import block_weights, left_wall, primes_through


HERE = Path(__file__).resolve().parent
R = 1 << 46
W = 2048
FIRST = 2_420_094_683_001_881
DEMAND = 736


def prime_block(start, length):
    return np.fromiter(islice((p for p in count(start, 2) if isprime(p)), length),
                       dtype=np.int64, count=length)


def count_full_edges(row):
    """Entry j-1 counts all the facing ones of a length-j prefix of row."""
    bits = row.copy()
    weights = np.zeros(len(row), dtype=np.int32)
    for b in range(len(row)):
        weights[b:] += bits
        bits = bits[:-1] ^ bits[1:]
    return weights


def check_early_window():
    length = 1 << 20
    primes = primes_through(16_400_000)[:length]
    wall = left_wall((primes % 4 == 3).astype(np.uint8))
    zeros = np.flatnonzero(block_weights(wall, 16) == 0)
    n = int(zeros[0])
    assert n == 95149 and len(zeros) == 16
    assert wall[n-1] and not wall[n:n+17].any() and wall[n+17]
    doubled = block_weights(wall, 32)
    assert [int(doubled[n]), int(doubled[n+16])] == [12,16]


def compute():
    # p_0=3, so p_R has one-based rank R+2 among all primes including 2.
    assert isprime(FIRST)
    initial = prime_block(3, 2*W-1)
    distant = prime_block(FIRST, 2*W-1)
    assert distant[-1] == 2_420_094_683_144_891
    seed = ((initial % 4 == 3) ^ (distant % 4 == 3)).astype(np.uint8)
    weights = block_weights(left_wall(seed), W)
    assert len(weights) == W and int(weights.min()) == 940
    assert np.flatnonzero(weights == 940).tolist() == [366]
    # Check directly using row-R parities. At phase a, inspect the W depths
    # a..a+W-1 on local edge ending at e=a+W-1, including its bottom bit.
    for a in (0, 366, 1199, W-1):
        e = a + W-1
        bits = seed[:e+1].copy()
        total = 0
        for depth in range(e+1):
            if depth >= a:
                total += int(bits[-1])
            bits = bits[:-1] ^ bits[1:]
        assert total == weights[a]
    small = count_full_edges(seed[:W-1])
    assert np.flatnonzero(small < DEMAND)[-1]+1 == 1511
    assert small[1510] == 734 and small[1511:].min() == 742
    # Validate the large jump against literal updates in a smaller triangle.
    raw = (initial[:192] % 4 == 3).astype(np.uint8)
    row = raw.copy()
    for depth in range(1,65):
        row = row[:-1] ^ row[1:]
        if depth & (depth-1) == 0:
            assert np.array_equal(row, raw[:-depth] ^ raw[depth:])
    return small, weights


def draw(small, anchors):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    fig, (left, right) = plt.subplots(1, 2, figsize=(7.6,2.5), width_ratios=(1.25,1))
    lengths = np.arange(1,W)
    left.plot(lengths, small, lw=.75, color='#0c6667')
    left.axvline(1512, lw=.8, ls=':', color='#864522')
    left.axhline(DEMAND, lw=1, ls='--', color='#a2552a')
    left.set(xlabel='Binary prefix length', ylabel='Facing ones', xlim=(0, W),
             ylim=(0,1100), yticks=[0,400,736,1000], xticks=[0,1000,1512,2047])
    left.set_title('Entire edge for short prefixes', fontsize=10, loc='left')
    right.hist(anchors, bins=np.arange(930,1122,6), color='#228082')
    right.set(xlabel='Guaranteed ones from the window', ylabel='Number of residues',
              xlim=(930,1120), xticks=[940,1024,1113])
    right.set_title('All 2,048 residues for longer prefixes', fontsize=10, loc='left')
    for ax in (left,right):
        ax.spines[['top','right']].set_visible(False)
        ax.tick_params(axis='both',labelsize=8)
        ax.xaxis.label.set_size(9)
        ax.yaxis.label.set_size(9)
    fig.tight_layout()
    fig.savefig(HERE/'dyadic-row.png', dpi=190, bbox_inches='tight', pad_inches=.06)
    plt.close(fig)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--primecount')
    parser.add_argument('--figure', action='store_true')
    args = parser.parse_args()
    if args.primecount:
        rank = subprocess.check_output([args.primecount, str(FIRST), '--deleglise-rivat'], text=True)
        assert int(rank) == R+2
    check_early_window()
    small, anchors = compute()
    print(f'Row {R}, anchors {anchors.min()}..{anchors.max()}, last shortfall at j=1511.')
    if args.figure:
        draw(small, anchors)
