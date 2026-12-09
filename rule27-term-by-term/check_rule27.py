"""Finite Boolean identities for the symbolic induction on Rule 27.

The input stencils are seven bits long. The right-tail summary bits u, v and
w stand for H_k of the three shifted suffixes. Checking arbitrary summary
bits proves an induction step for every k, with one forced bit as documented.

In the Boolean ANF, H_1=e has one monomial and no constant. Expanding the
scan gives e + ef + efg + fH + fgH, where H only sees later variables.
These supports are disjoint, so N_(k+1)=3+2*N_k, or N_k=2^(k+1)-3.
The five unsuffixed monomials of even(bits,H) are disjoint from four copies
of H carrying distinct prefixes. The odd formula has eight unsuffixed terms
and four disjoint copies of H. Thus the counts at 2k and 2k+1, for k>=1,
are 2^(k+3)-7 and 2^(k+3)-4. The respective degrees are 2k+2 and 2k+3.
"""
from itertools import product


def rule(p, q, r):
    return 1 ^ q ^ (r & (p ^ q))


def scan(e, f, g, h):
    return e ^ (f & (1 ^ g) & (e ^ h))


def even(bits, tail):
    a, b, c, d = bits[:4]
    return b ^ ((a ^ b) & c & (1 ^ d)) ^ (c & (1 ^ a) & (1 ^ d) & tail)


def odd(bits, tail):
    a, b, c, d, e = bits[:5]
    return (1 ^ b ^ ((a ^ b) & c)
            ^ (a & (1 ^ b) & d & (1 ^ e) & (c ^ tail)))


def main():
    # At time 2, H_1 takes its very first bit.
    for x in product(range(2), repeat=5):
        row = [rule(*x[i:i+3]) for i in range(3)]
        assert rule(*row) == even(x, x[4])

    # The origin here is the leftmost of three neighboring input stencils.
    eo = oe = 0
    for x in product(range(2), repeat=7):
        for u, v, w in product(range(2), repeat=3):
            # E_k -> O_k: u starts at x[4]. At H_1 it equals x[4].
            # For all later summaries, x[5]=0 forces the same equality.
            if x[5] != 0 or u == x[4]:
                actual = rule(even(x, u), even(x[1:], v), even(x[2:], w))
                assert actual == odd(x[1:], w)
                eo += 1

            # O_k -> E_{k+1}: expand H_{k+1} once.
            actual = rule(odd(x, u), odd(x[1:], v), odd(x[2:], w))
            assert actual == even(x, scan(x[4], x[5], x[6], w))
            oe += 1
    print(f"Base: 32 stencils. Even-to-odd: {eo} assignments. Odd-to-even: {oe} assignments.")


if __name__ == "__main__":
    main()
