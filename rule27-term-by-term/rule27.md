# The exact number of ANF terms in elementary Rule 27

Gemini observed the counts $9,12,25,28,57,60,121$ at times 2 through 8 in Steph Prime’s survey of the elementary cellular automata. They extend to every time. Write $N_t$ for the number of nonzero monomials in the algebraic normal form (ANF) of one cell after $t$ updates. For every integer $m\ge 0$,

$$
N_{2m}=2^{m+3}-7,\qquad N_{2m+1}=2^{m+3}-4.
$$

Compare a cell with the cell **one position to its right, two updates later**. Their values differ exactly on a growing pattern of pairs `10`, with one free bit between pairs. Every new ANF term contains a variable just beyond the earlier cell’s reach.

## The update and the comparison

Work on a bi-infinite row of independent bits. Write $+$ for XOR and multiplication for AND, so $1+x$ flips a bit. Let $F$ be Rule 27. Its update on left, center, right inputs is

$$
f(u,v,w)=1+v+vw+uw=
\begin{cases}
1+v & w=0,\\
1+u & w=1.
\end{cases}
$$

Define $\Delta_t(x)=(F^{t+2}x)_1+(F^t x)_0$. Since $\Delta_{t+1}(x)=\Delta_t(Fx)$, it is enough to find how the pattern transforms under *one* update.

Let $D_j(x)=x_j(1+x_{j+1})$ be the indicator that positions $j,j+1$ read `10`. For $n\ge2$, put $b=a+3(n-1)$ and define

$$
P_n(a)=\left(\prod_{k=0}^{n-1}D_{a+3k}\right)(x_{b-1}+x_{b+2}),
\qquad Q_n(a)=(1+x_{a-2})P_n(a).
$$

Thus $P_n(a)$ requires the $n$ pairs starting at $a,a+3,\ldots,b$, and requires the bits on either side of the last pair to differ. $Q_n(a)$ requires one extra zero.

For example, the six bits at sites $-1$ through $4$ must read either `100101` or `101100` for this comparison to differ at time 1. Both strings have the form `10·10·`, with unequal bits in the two remaining positions. Substitution of the update into $(F^3x)_1+(Fx)_0$ gives

$$
\Delta_1=x_{-1}(1+x_0)x_2(1+x_3)(x_1+x_4)=P_2(-1).
$$

For a finite check of this identity one can use all 128 assignments to sites $-2,\ldots,4$, the full input cone for $(F^3x)_1$.

## How a string of pairs changes

The two identities needed for induction are

$$
P_n(a)(Fx)=Q_n(a+1)(x),\qquad Q_n(a)(Fx)=P_{n+1}(a-2)(x).
$$

To see the first, set $y=Fx$. The update above gives the pair $(y_j,y_{j+1})=(1,0)$ exactly when these three conditions all hold.

- $x_{j-1}=0$.
- $x_{j+1}=1$.
- $x_{j+2}=0$ or $x_j=1$.

Impose those conditions at $j=a,a+3,\ldots,b$. For each $j<b$, the next pair already forces $x_{j+2}=0$. For the final pair, we know $x_{b-2}=1$, $x_{b-1}=0$ and $x_{b+1}=1$. The two bits that must differ are therefore $y_{b-1}=1+x_b$ and $y_{b+2}=(1+x_{b+3})(1+x_{b+2})$. If $x_{b+2}=1$, the final pair requires $x_b=1$ and both these bits are zero. If $x_{b+2}=0$, they differ exactly when $x_b\ne x_{b+3}$. The resulting requirements are precisely $Q_n(a+1)$. They give an extra zero at $a-1$, `10` pairs starting at $a+1,\ldots,b+1$, and unequal bits at $b,b+3$.

For the second identity, the extra factor in $Q_n(a)(y)$ is $1+y_{a-2}$. On the event just calculated, $x_{a-1}=0$, so this factor equals $x_{a-2}$. Together $x_{a-2}=1, x_{a-1}=0$ supply one more `10` pair to the left, which gives $P_{n+1}(a-2)$.

## Counting the monomials

Starting with $\Delta_1=P_2(-1)$, the identities give, for $m\ge0$,

$$
\Delta_{2m+1}=P_{m+2}(-m-1),\qquad
\Delta_{2m+2}=Q_{m+2}(-m).
$$

In either case $b=t+1$. Each monomial of $\Delta_t$ contains $x_{t+1}$, while $(F^t x)_0$ depends only on $x_{-t},\ldots,x_t$. Thus the two ANFs have disjoint supports. By translation invariance $(F^{t+2}x)_1$ has the same number of terms as $(F^{t+2}x)_0$.

In $P_n(a)$ there are $n$ independent choices of whether to take the variable from each $1+x_{j+1}$, then two choices from $x_{b-1}+x_{b+2}$. All variables concerned are distinct, so these produce $2^{n+1}$ different monomials. The extra factor in $Q_n(a)$ doubles the count. Consequently

$$
N_{2m+3}-N_{2m+1}=2^{m+3},\qquad
N_{2m+4}-N_{2m+2}=2^{m+4}.
$$

The initial counts are $N_0=1, N_1=4, N_2=9$. For the last count, one direct expansion at site 1, using $a,b,c,d,e$ for the bits at sites $-1,0,1,2,3$, is $b+ac+bc+acd+bcd+ce+ace+cde+acde$. Summing the two recurrences gives the formulas above. The largest degree in $P_n$ is $2n+1$, and in $Q_n$ it is $2n+2$. In both cases this is $t+4$ for $\Delta_t$, so the same disjoint-support argument gives **degree $t+2$ for every $t\ge2$**.
