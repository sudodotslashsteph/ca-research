"""Prime-gap height caps, XOR witnesses, and the two parts of the row-175 trajectory."""
import argparse
import csv
from itertools import accumulate, pairwise, product
from math import isqrt
from pathlib import Path

import numpy as np

from wall_window_check import block_weights, left_wall, primes_through

HERE = Path(__file__).resolve().parent
ROWS = 1 << 20
WIDTH = 2048


def uniform_supply(primes):
    end = ROWS + 2 * WIDTH - 2
    residues = (primes[:end+1] % 4 == 3).astype(np.uint8)
    wall = left_wall(residues)
    weights = block_weights(wall, WIDTH)
    minimum = int(weights[1:].min())
    starts = np.flatnonzero(weights == minimum)
    assert minimum == 915 and starts.tolist() == [819059]
    assert int(primes[end]) == 16_358_893
    # Second calculation at the minimizing window: an ordinary adjacent-XOR triangle.
    n = int(starts[0])
    row = wall[n:n+WIDTH][::-1]
    tips = []
    while row.size:
        tips.append(int(row[0]))
        row = row[1:] ^ row[:-1]
    assert sum(tips) == minimum
    return minimum, n, int(primes[end])


def narrow_fronts(primes):
    # Row t of this finite triangle retains ROWS+WIDTH-t columns.
    heights = (np.diff(primes[:ROWS+WIDTH]) // 2).astype(np.int32)
    early = []
    for t in range(1, 148):
        if t < 35:
            j = int(np.flatnonzero(heights > 1)[0])
            h = int(heights[j])
            prefix = heights[:j].copy()
            incoming = h
            updates = 0
            while prefix.size and incoming > 1:
                incoming = abs(incoming - int(prefix[-1]))
                prefix = np.abs(np.diff(prefix))
                updates += 1
            assert incoming <= 1
            early.append((t, j, h, updates))
        elif t == 35:
            assert int(np.flatnonzero(heights > 1)[0]) == 2179
        if t == 147:
            assert len(heights) == 1_050_477 and heights.max() <= 1
        else:
            heights = np.abs(np.diff(heights))
    # A binary prefix loses at most one guaranteed column per update.
    assert 2179 - (147 - 35) >= WIDTH
    assert len(heights) - (ROWS - 147) == WIDTH
    return early


def primes_in_range(lo, hi):
    sieve = np.ones(hi-lo+1, dtype=bool)
    for divisor in range(2, isqrt(hi)+1):
        # Composite divisors only repeat exclusions already made.
        first = max(divisor*divisor, ((lo+divisor-1)//divisor)*divisor)
        sieve[first-lo::divisor] = False
    return lo + np.flatnonzero(sieve)


def gap_trajectory(primes):
    start, end = 191_909_569, 191_913_031
    local = primes_in_range(start-2500, end)
    i = int(np.searchsorted(local, start))
    assert i >= 49 and local[i] == start and local[-2] == 191_912_783
    assert local[-1] == end and len(local[i:]) == 176
    gaps = np.diff(local[i-49:]) // 2
    assert (int(gaps[-175:].min()), int(gaps[-175:].max())) == (1,124)
    height = int(gaps[-1])
    segment = gaps[:-1]
    history = []
    for k in range(1, 224):
        sibling = int(segment[-1])
        assert height >= sibling
        height -= sibling
        history.append((k, sibling, height))
        segment = np.abs(np.diff(segment))
    assert sum(s for _,s,_ in history[:174]) == 97 and history[173][-1] == 27
    assert all(s <= 1 for _,s,_ in history[174:])
    assert sum(s for _,s,_ in history[174:]) == 26
    assert history[-1][-1] == 1 and all(h > 1 for _,_,h in history[:-1])
    with (HERE/'selection-episodes.csv').open() as file:
        observed = next(r for r in csv.DictReader(file) if int(r['row']) == 175)
    assert ''.join(str(s) for _,s,_ in history[174:]) == observed['facing_bits']
    t, j, w = 175, int(observed['column']), 256
    n = t + (j % w)
    wall = left_wall((primes[:n+w] % 4 == 3).astype(np.uint8))
    assert int(block_weights(wall, w)[n]) == 127
    return history


def lr_example(primes):
    sample = primes[(primes >= 499) & (primes <= 541)]
    caps = np.diff(sample) // 2 - 1
    assert list(caps) == [1,2,5,0,8]
    records = []
    for trial in product(*(range(int(cap) % 2, int(cap)+1, 2) for cap in caps)):
        points = list(accumulate((2*(x+1) for x in trial), initial=int(sample[0])))
        if any(p % 3 == 0 for p in points):
            continue
        orientation = ''.join('L' if p % 6 == 5 else 'R' for p in points)
        row = trial
        while len(row) > 1:
            row = tuple(abs(a - b) for a,b in pairwise(row))
        records.append((trial, orientation, row[0]))
    assert len(records) == 6 and {r[-1] for r in records} == {1,3,7}
    matching = [r for r in records if r[1] == 'RLLLRR']
    assert len(matching) == 2 and all(r[-1] == 1 for r in matching)
    return records


def save_plot(path):
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt

    x = np.arange(224)
    y = [124] + [h for _,_,h in path]
    fig, ax = plt.subplots(figsize=(7.35, 2.45))
    ax.step(x[:175], y[:175], where='post', lw=1.8, color='#17595e')
    ax.step(x[174:], y[174:], where='post', lw=2.3, color='#a5481b')
    ax.axvline(174, ls=':', color='#848484', lw=.9)
    ax.scatter([0,174,223], [124,27,1], s=22, color=['#17595e','#a5481b','#a5481b'], zorder=4)
    ax.annotate('Prime gap 248\nhalf-gap 124', (0,124), xytext=(7,77), fontsize=9,
                arrowprops={'arrowstyle':'-', 'color':'#17595e'})
    ax.annotate('First excess\nheight 27', (174,27), xytext=(150,56), fontsize=9,
                arrowprops={'arrowstyle':'-', 'color':'#a5481b'})
    ax.annotate('Height 1', (223,1), xytext=(200,20), fontsize=9)
    ax.set(xlim=(-5,229), ylim=(-4,133), xlabel='Updates since the half-gap entered the triangle',
           ylabel='Height on this diagonal', xticks=[0,50,100,150,174,223], yticks=[1,27,60,90,124])
    ax.grid(axis='y', color='#dce2e2', lw=.6)
    ax.spines[['top','right']].set_visible(False)
    fig.tight_layout()
    fig.savefig(HERE/'gap-height-path.png', dpi=180, bbox_inches='tight', pad_inches=.05)
    plt.close(fig)


def draw_lr():
    import matplotlib
    matplotlib.use('Agg')
    import matplotlib.pyplot as plt
    from matplotlib.patches import Rectangle

    fig, axes = plt.subplots(1,2,figsize=(6.4,2.3))
    cases = [('Prime gaps · RLLLRR', (1,2,5,0,8)),
             ('Comparison · RLRLRR', (1,0,1,0,8))]
    for ax,(title, row) in zip(axes,cases):
        for depth in range(5):
            for i,value in enumerate(row):
                x, y = i+depth/2, -depth
                color = '#eff2ee' if value==0 else '#d1e4df' if value==1 else '#efc79e'
                ax.add_patch(Rectangle((x-.475,y-.475),.95,.95,
                                       facecolor=color,edgecolor='white',linewidth=.5))
                ax.text(x,y,str(value),ha='center',va='center',fontsize=11,color='#233d41')
            row = tuple(abs(a-b) for a,b in pairwise(row))
        ax.set(xlim=(-.7,4.7),ylim=(-4.6,.7),aspect='equal')
        ax.set_title(title,fontsize=10.5,loc='center')
        ax.axis('off')
    fig.tight_layout()
    fig.savefig(HERE/'gap-height-lr.png',dpi=175,bbox_inches='tight',pad_inches=.08)
    plt.close(fig)


if __name__ == '__main__':
    parser = argparse.ArgumentParser(description=__doc__)
    parser.add_argument('--figure', action='store_true')
    args = parser.parse_args()
    primes = primes_through(16_400_000)
    print('Minimum ones, first minimizing window, final prime:', uniform_supply(primes))
    early = narrow_fronts(primes)
    print('Early rows cooled:', len(early), 'largest wait:', max(r[3] for r in early))
    history = gap_trajectory(primes)
    print('After 174 and 223 updates:', history[173], history[222])
    print('Local L/R control:', lr_example(primes))
    if args.figure:
        save_plot(history)
        draw_lr()
