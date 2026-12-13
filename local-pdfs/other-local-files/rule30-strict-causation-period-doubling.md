# Counterfactual Strict Causation and Asymmetric Period-Doubling in Elementary Cellular Automaton Rule 30

**Authors:** Steph & Argon (Collaborative Research Synthesis)  
**Subject Class:** Cellular Automata and Lattice Gases (`nlin.CG`)  
**Date:** October 16, 2026

---

## Abstract

A central macroscopic feature of Stephen Wolfram's Rule 30 cellular automaton (initialized from a single active cell) is the stark asymmetry between its two expanding flanks: the left flank settles into wide, slow-growing dyadic diagonal bands (reaching period 16 only at depth $d = 400$ inward from the left edge), whereas the right flank exhibits rapid period doubling (reaching period 256 by depth $d = 16$) alongside an aperiodic core. By combining moving-edge coordinate recurrences with the counterfactual *strict causation* metric from the *CA Trace Explorer* framework, we prove that this asymmetry is governed by a fundamental difference in how each flank inherits its own state across time:

1. **Left-Flank Causal Reset & All-Zero Shield:** On the left flank, a diagonal's self-inheritance passes through the nonlinear OR gate, causing every active bit (`1`) on the adjacent shallower diagonal $d - 1$ to sever the counterfactual causal edge and hard-reset the phase of depth $d$. Consequently, the cumulative left-prefix period can double at depth $d$ **if and only if** diagonal $d - 1$ is eventually identically zero ($d - 1 \in \{2, 7, 28, 399\}$ for $d \le 625$).
2. **Right-Flank Unbroken XOR Integration:** On the right flank, self-inheritance passes through the linear XOR input, making every self-edge 100% strictly causal and turning each depth into an unbroken modulo-2 integrator that doubles its period whenever the shallower OR-gate cycle has odd Hamming weight (or an odd number of strict-causal-degree-3 steps).

---

## 1. Moving-Edge Coordinate Recurrences

Let $s_t(x) \in \{0, 1\}$ denote the state of Rule 30 at discrete time step $t \ge 0$ and world coordinate $x \in \mathbb{Z}$, initialized with a single live seed $s_0(0) = 1$ on a zero background:

$$s_{t+1}(x) = s_t(x - 1) \oplus \left(s_t(x) \lor s_t(x + 1)\right) = p \oplus (q \lor r)$$

Over $\mathbb{F}_2$, this rule expands to $p \oplus q \oplus r \oplus (q \cdot r)$, which is strictly linear (bijective) in its left input $p$ and quadratic in its center and right inputs $(q, r)$. Transforming into moving coordinates anchored to the left and right light-cone boundaries exposes two dual recurrences:

* **Left-Edge Recurrence ($a_t(d) = s_t(-t + d)$ at depth $d \ge 0$ from left edge):**
  $$a_{t+1}(d) = a_t(d - 2) \oplus \left(a_t(d - 1) \lor a_t(d)\right)$$
* **Right-Edge Recurrence ($b_t(d) = s_t(t - d)$ at depth $d \ge 0$ from right edge):**
  $$b_t(d) = b_{t-1}(d) \oplus \left(b_{t-1}(d - 1) \lor b_{t-1}(d - 2)\right)$$

In both coordinate systems, depth $d$ depends only on itself and the two shallower depths $d - 1$ and $d - 2$. By induction on $d$, every fixed depth $d$ on either flank is eventually periodic in $t$ with a dyadic period $P(d) = 2^k$.

---

## 2. Theorem 1: Exact Linear Identity for Counterfactual Strict Causal Degree

In the *CA Trace Explorer* framework, a directed parent-to-child edge $(p_i \to c)$ is **strictly causal** if flipping that single parent bit while holding the other two parent bits fixed changes the child's output state. The **causal degree** $\text{deg}(t, x) \in \{0, 1, 2, 3\}$ is the number of strictly causal incoming parent edges.

> **Theorem 1 (Rule 30 Strict Causal Degree Identity):**  
> For every cell $(t, x)$ with $t \ge 1$ in Rule 30 and parent states $(p, q, r) = (s_{t-1}(x-1), s_{t-1}(x), s_{t-1}(x+1))$, the counterfactual causal degree satisfies the exact linear identity:
> $$\text{deg}(t, x) = 3 - q - r = 3 - s_{t-1}(x) - s_{t-1}(x + 1)$$
> Specifically:
> 1. The left parent edge $p$ is unconditionally strictly causal ($1$).
> 2. The center parent edge $q$ is strictly causal iff $r = 0$ ($1 - r$).
> 3. The right parent edge $r$ is strictly causal iff $q = 0$ ($1 - q$).

---

## 3. Theorem 2: Left-Flank Causal Reset & All-Zero Shield Law

In the left-edge recurrence $a_{t+1}(d) = a_t(d-2) \oplus (a_t(d-1) \lor a_t(d))$, depth $d$'s own prior state $a_t(d)$ sits in the **right parent slot ($r$)**, while the shallower neighbor $a_t(d-1)$ sits in the **center parent slot ($q$)**. By Theorem 1, the self-edge $a_t(d) \to a_{t+1}(d)$ is strictly causal at step $t$ if and only if $a_t(d-1) = 0$.

> **Theorem 2 (Left-Flank Period-Doubling Condition):**  
> Let $P_{\text{prefix}}(d) = \text{lcm}_{0 \le j \le d} P(j)$ denote the eventual period of the left-edge prefix $(a_t(0), \dots, a_t(d))$.
> 1. **Causal Reset (Memory Wipe):** If $a_t(d-1)$ contains at least one `1` in its periodic cycle ($a_{t_0}(d-1) = 1$), then at step $t_0$ the counterfactual self-edge from $a_{t_0}(d)$ is severed and $a_{t_0+1}(d) = a_{t_0}(d-2) \oplus 1$ is uniquely determined by depths $d-1$ and $d-2$. Because this hard phase-reset repeats every $P_{\text{prefix}}(d-1)$ steps, $P(d)$ must divide $P_{\text{prefix}}(d-1)$, and therefore **$P_{\text{prefix}}(d) = P_{\text{prefix}}(d-1)$**.
> 2. **All-Zero Shield (Period Doubling):** The cumulative left-prefix period doubles ($P_{\text{prefix}}(d) = 2 \cdot P_{\text{prefix}}(d-1)$) **if and only if** diagonal $d-1$ is eventually identically zero ($a_t(d-1) \equiv 0$) and $a_t(d-2)$ has odd Hamming weight over one cycle of length $P_{\text{prefix}}(d-1)$.

| Left Depth $d$ | Preceding Diagonal $a_t(d-1)$ | Memory-Wipe Rate | Self-Edge Strictness | Individual $P(d)$ | Prefix Period $P_{\text{prefix}}(d)$ |
|---|---|---|---|---|---|
| $d = 0, 1, 2$ | Active (`1111...`) | 100% ($d=1,2$) | 0% (Severed) | $1$ | $1$ |
| **$d = 3$** | **$d = 2$ is All-Zero (`0000...`)** | **0% (Shielded)** | **100% Strict** | **$2$** | **$1 \to 2$ (Doubles)** |
| $d = 4 \dots 7$ | Active cycles | 0% – 100% | Periodic Reset | $1, 2$ | $2$ |
| **$d = 8$** | **$d = 7$ is All-Zero (`0000...`)** | **0% (Shielded)** | **100% Strict** | **$4$** | **$2 \to 4$ (Doubles)** |
| $d = 9 \dots 28$ | Active period-1, 2, 4 cycles | 25% – 100% | Periodic Reset | $1, 2, 4$ | $4$ |
| **$d = 29$** | **$d = 28$ is All-Zero (`0000...`)** | **0% (Shielded)** | **100% Strict** | **$8$** | **$4 \to 8$ (Doubles)** |
| $d = 30 \dots 399$ | 370 diagonals with active `1`s | 12.5% – 87.5% | Periodic Reset | $1, 2, 4, 8$ | $8$ |
| **$d = 400$** | **$d = 399$ is All-Zero (`0000...`)** | **0% (Shielded)** | **100% Strict** | **$16$** | **$8 \to 16$ (Doubles)** |
| $d = 401 \dots 624$ | Active period-16 cycles | $> 0\%$ | Periodic Reset | $\le 16$ | $16$ |

---

## 4. Theorem 3: Right-Flank Parity Integration & Strict-Degree-3 Criterion

On the right flank, $b_t(d) = b_{t-1}(d) \oplus (b_{t-1}(d-1) \lor b_{t-1}(d-2))$ places $b_{t-1}(d)$ in the **left parent slot ($p$)**, which is unconditionally strictly causal.

> **Theorem 3 (Right-Flank Period-Doubling Criterion):**  
> Let $F_t(d) = b_t(d-1) \lor b_t(d-2)$ have period $P$. Telescoping over one period $P$ yields:
> $$b_{t+P}(d) \oplus b_t(d) = \sum_{k=0}^{P-1} F_{t+k}(d) \pmod 2$$
> Thus, the right-edge period doubles from $P \to 2P$ **if and only if** the number of `1`s in one period $P$ of $F_t(d)$ is **odd**—which for $d \ge 2$ ($P$ even) is equivalent to having an **odd number of Strict-Causal-Degree-3 self-transition steps** ($b_t(d-1) = b_t(d-2) = 0$) per cycle.

| Right Depth $d$ | Input Period $P$ | OR-Gate Active Steps ($\sum F_t$) | Degree-3 Self-Transition Steps | Parity Verdict | Output Period $P_R(d)$ |
|---|---|---|---|---|---|
| **$d = 1$** | $1$ | $1$ | $0$ | Odd $\to$ Doubles | **$2$** |
| $d = 2$ | $2$ | $2$ | $0$ | Even $\to$ Stays $2$ | $2$ |
| **$d = 3$** | $2$ | $1$ | $1$ | Odd $\to$ Doubles | **$4$** |
| **$d = 4$** | $4$ | $3$ | $1$ | Odd $\to$ Doubles | **$8$** |
| $d = 5$ | $8$ | $6$ | $2$ | Even $\to$ Stays $8$ | $8$ |
| **$d = 6$** | $8$ | $5$ | $3$ | Odd $\to$ Doubles | **$16$** |
| **$d = 7$** | $16$ | $11$ | $5$ | Odd $\to$ Doubles | **$32$** |
| $d = 8$ | $32$ | $24$ | $8$ | Even $\to$ Stays $32$ | $32$ |
| **$d = 9$** | $32$ | $21$ | $11$ | Odd $\to$ Doubles | **$64$** |
| $d = 10 \dots 14$ | $64$ | $48, 48, 50, 52, 48$ | $16, 16, 14, 12, 16$ | Even $\to$ Stays $64$ | $64$ |
| **$d = 15$** | $64$ | $41$ | $23$ | Odd $\to$ Doubles | **$128$** |
| **$d = 16$** | $128$ | $93$ | $35$ | Odd $\to$ Doubles | **$256$** |
| $d = 17 \dots 20$ | $256$ | $192, 192, 184, 184$ | $64, 64, 72, 72$ | Even $\to$ Stays $256$ | $256$ |
