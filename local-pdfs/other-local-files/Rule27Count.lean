/-!
# Rule 27: exact ANF term counts and degree at every time

Lean 4.14.0, core only (no Mathlib, no `sorry`). Run `lean Rule27Count.lean`
in this folder; it takes about 10 s and ends with the axiom audit.

A cone of Rule 27 is indexed by its leftmost initial position, as in
`Rule27.lean`: `cone x t j` reads the initial bits `x j, …, x (j + 2t)`, so
`cone x t 0` is the centre cell after `t` steps, in the `2t+1` variables
`x 0, …, x (2t)`.

`cnt n f` is the number of monomials in the algebraic normal form (ANF) of `f`
in the variables `x 0, …, x (n-1)`. It is the fast Möbius transform: the ANF of
`f` is `A + x0·B`, where `A` is `f` at `x0 = 0` and `B` is `f` at `x0 = 1` XOR
`f` at `x0 = 0`; `cnt` adds the counts of `A` and `B`. `dg n f` uses the same
recursion with `max` and stores the degree plus one (`0` for the zero function).

Proved for every `m` and every `t ≥ 2`, with `N t = cnt (2t+1) (cone · t 0)`
and `D t = dg (2t+1) (cone · t 0)`:

* `rule27_counts`: `N (2m) = 2^(m+3) - 7` and `N (2m+1) = 2^(m+3) - 4`.
* `rule27_degree`: `D t = t + 3`, that is, ANF degree `t + 2`.
* `N0`–`N4`: the values 1, 4, 9, 12, 25 by direct evaluation.

The proof follows `rule27.md`. `delta_forms`: the cell one site right and two
steps later differs from the cell now by an explicit pattern of `10` pairs
(`Podd`, `Qeven`, built from `S`), using `S_step` and `Qeven_step`, the note's
identities `P_n(a)(Fx) = Q_n(a+1)(x)` and `Q_n(a)(Fx) = P_{n+1}(a-2)(x)`.
Every monomial of that pattern contains `x (2t+2)`, which the earlier cell
never reads, so counts add (`cnt_add`) and degrees take the maximum (`dg_add`).
`cnt_S` and `dg_S` count the pattern.
-/

namespace Rule27Count

def localRule (p q r : Bool) : Bool := (!q) ^^ (r && (p ^^ q))

def cone (x : Nat → Bool) : Nat → Nat → Bool
  | 0, j => x j
  | t + 1, j => localRule (cone x t j) (cone x t (j+1)) (cone x t (j+2))

/-- One update of a row. Output `j` is the new value of the cell whose left
neighbour is input `j`. -/
def stepRow (x : Nat → Bool) : Nat → Bool := fun j => localRule (x j) (x (j+1)) (x (j+2))

def cons (b : Bool) (x : Nat → Bool) : Nat → Bool
  | 0 => b
  | k + 1 => x k

def tail (x : Nat → Bool) : Nat → Bool := fun k => x (k+1)

/-- ANF term count in variables `0, …, n-1` (Möbius recursion on variable 0). -/
def cnt : Nat → ((Nat → Bool) → Bool) → Nat
  | 0, f => if f (fun _ => false) then 1 else 0
  | n + 1, f => cnt n (fun x => f (cons false x)) +
                cnt n (fun x => f (cons true x) ^^ f (cons false x))

/-! ## Sanity checks: 1, 4, 9, 12, 25 at t = 0..4 -/

theorem N0 : cnt 1 (fun x => cone x 0 0) = 1 := by decide
theorem N1 : cnt 3 (fun x => cone x 1 0) = 4 := by decide
theorem N2 : cnt 5 (fun x => cone x 2 0) = 9 := by decide
theorem N3 : cnt 7 (fun x => cone x 3 0) = 12 := by decide
theorem N4 : cnt 9 (fun x => cone x 4 0) = 25 := by decide

/-! ## General facts about `cnt` -/

theorem cnt_false : ∀ n, cnt n (fun _ => false) = 0
  | 0 => rfl
  | n + 1 => by
    show cnt n (fun _ => false) + cnt n (fun _ => false) = 0
    rw [cnt_false n]

/-- A variable the function does not read contributes nothing. -/
theorem cnt_free (n : Nat) (f g : (Nat → Bool) → Bool) (h : ∀ x, g x = f (tail x)) :
    cnt (n+1) g = cnt n f := by
  have h0 : (fun x => g (cons false x)) = f := funext fun x => h _
  have h1 : (fun x => g (cons true x) ^^ g (cons false x)) = fun _ => false :=
    funext fun x => by
      rw [h (cons true x), h (cons false x)]
      exact Bool.xor_self _
  show cnt n (fun x => g (cons false x)) + cnt n (fun x => g (cons true x) ^^ g (cons false x)) = _
  rw [h0, h1, cnt_false, Nat.add_zero]

/-- Multiplying by a fresh variable keeps the count. -/
theorem cnt_var (n : Nat) (f g : (Nat → Bool) → Bool) (h : ∀ x, g x = (x 0 && f (tail x))) :
    cnt (n+1) g = cnt n f := by
  have h0 : (fun x => g (cons false x)) = fun _ => false := funext fun x => h _
  have h1 : (fun x => g (cons true x) ^^ g (cons false x)) = f :=
    funext fun x => by
      rw [h (cons true x), h (cons false x)]
      show ((true && f x) ^^ (false && f x)) = f x
      cases f x <;> rfl
  show cnt n (fun x => g (cons false x)) + cnt n (fun x => g (cons true x) ^^ g (cons false x)) = _
  rw [h0, h1, cnt_false, Nat.zero_add]

/-- Multiplying by `1 + x` for a fresh variable doubles the count. -/
theorem cnt_negvar (n : Nat) (f g : (Nat → Bool) → Bool) (h : ∀ x, g x = (!x 0 && f (tail x))) :
    cnt (n+1) g = 2 * cnt n f := by
  have h0 : (fun x => g (cons false x)) = f := funext fun x => h _
  have h1 : (fun x => g (cons true x) ^^ g (cons false x)) = f :=
    funext fun x => by
      rw [h (cons true x), h (cons false x)]
      show ((false && f x) ^^ (true && f x)) = f x
      cases f x <;> rfl
  show cnt n (fun x => g (cons false x)) + cnt n (fun x => g (cons true x) ^^ g (cons false x)) = _
  rw [h0, h1]
  omega

/-- Shifting the input by `m` sites. -/
theorem cnt_shift (n : Nat) (f : (Nat → Bool) → Bool) :
    ∀ m, cnt (n+m) (fun x => f (fun k => x (m + k))) = cnt n f
  | 0 => by
    have : (fun x : Nat → Bool => f (fun k => x (0 + k))) = f :=
      funext fun x => congrArg f (funext fun k => by rw [Nat.zero_add])
    rw [this]
    rfl
  | m + 1 => by
    show cnt ((n+m)+1) _ = _
    rw [cnt_free (n+m) (fun y => f (fun k => y (m + k)))]
    · exact cnt_shift n f m
    · intro x
      show f _ = f _
      congr 1
      funext k
      show x (m + 1 + k) = x (m + k + 1)
      rw [Nat.add_right_comm]

theorem cnt_const : ∀ (k : Nat) (f : (Nat → Bool) → Bool),
    (∀ x, f x = f (fun _ => false)) → cnt k f = cnt 0 f
  | 0, _, _ => rfl
  | k + 1, f, hf => by
    have h1 : (fun x => f (cons true x) ^^ f (cons false x)) = fun _ => false :=
      funext fun x => by rw [hf (cons true x), hf (cons false x)]; exact Bool.xor_self _
    show cnt k (fun x => f (cons false x)) + cnt k (fun x => f (cons true x) ^^ f (cons false x)) = _
    rw [h1, cnt_false, Nat.add_zero]
    rw [cnt_const k (fun x => f (cons false x)) (fun x => by
      show f _ = f _
      rw [hf (cons false x), hf (cons false (fun _ => false))])]
    show (if f (cons false (fun _ => false)) then 1 else 0) = (if f (fun _ => false) then 1 else 0)
    rw [hf (cons false (fun _ => false))]

/-- Extra variables beyond those the function reads change nothing. -/
theorem cnt_ext : ∀ (n k : Nat) (f : (Nat → Bool) → Bool),
    (∀ x y : Nat → Bool, (∀ i, i < n → x i = y i) → f x = f y) → cnt (n+k) f = cnt n f
  | 0, k, f, hf => by
    rw [Nat.zero_add]
    exact cnt_const k f (fun x => hf _ _ (fun i hi => absurd hi (Nat.not_lt_zero i)))
  | n + 1, k, f, hf => by
    rw [show n + 1 + k = (n + k) + 1 by omega]
    have r : ∀ b, ∀ x y : Nat → Bool, (∀ i, i < n → x i = y i) →
        f (cons b x) = f (cons b y) := fun b x y h =>
      hf _ _ (fun i hi => by
        cases i with
        | zero => rfl
        | succ i => exact h i (by omega))
    show cnt (n+k) (fun x => f (cons false x)) + cnt (n+k) (fun x => f (cons true x) ^^ f (cons false x)) =
      cnt n (fun x => f (cons false x)) + cnt n (fun x => f (cons true x) ^^ f (cons false x))
    rw [cnt_ext n k _ (r false), cnt_ext n k (fun x => f (cons true x) ^^ f (cons false x))
      (fun x y h => by show (f _ ^^ f _) = (f _ ^^ f _); rw [r true x y h, r false x y h])]

def Ignores (f : (Nat → Bool) → Bool) (v : Nat) : Prop :=
  ∀ x y : Nat → Bool, (∀ i, i ≠ v → x i = y i) → f x = f y

def VanishesAt (G : (Nat → Bool) → Bool) (v : Nat) : Prop :=
  ∀ x : Nat → Bool, x v = false → G x = false

theorem ignores_cons {f : (Nat → Bool) → Bool} {v : Nat} (hf : Ignores f (v+1)) (b : Bool) :
    Ignores (fun x => f (cons b x)) v := fun x y h =>
  hf _ _ (fun i hi => by
    cases i with
    | zero => rfl
    | succ i => exact h i (fun e => hi (by rw [e])))

/-- If every monomial of `G` contains `x v` and `f` never reads `x v`, the ANFs
of `f` and `G` share no monomial, so the counts add. -/
theorem cnt_add : ∀ (n v : Nat) (f G : (Nat → Bool) → Bool), Ignores f v → VanishesAt G v →
    cnt n (fun x => f x ^^ G x) = cnt n f + cnt n G
  | 0, v, f, G, _, hG => by
    have h : G (fun _ => false) = false := hG _ rfl
    show (if (f (fun _ => false) ^^ G (fun _ => false)) then 1 else 0) =
      (if f (fun _ => false) then 1 else 0) + (if G (fun _ => false) then 1 else 0)
    rw [h]
    cases f (fun _ => false) <;> rfl
  | n + 1, 0, f, G, hf, hG => by
    have hf' : ∀ x, f (cons true x) = f (cons false x) := fun x =>
      hf _ _ (fun i hi => by
        cases i with
        | zero => exact absurd rfl hi
        | succ i => rfl)
    have hG' : ∀ x, G (cons false x) = false := fun x => hG _ rfl
    show cnt n (fun x => f (cons false x) ^^ G (cons false x)) +
        cnt n (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))) =
      (cnt n (fun x => f (cons false x)) + cnt n (fun x => f (cons true x) ^^ f (cons false x))) +
      (cnt n (fun x => G (cons false x)) + cnt n (fun x => G (cons true x) ^^ G (cons false x)))
    have e1 : (fun x => f (cons false x) ^^ G (cons false x)) = (fun x => f (cons false x)) :=
      funext fun x => by rw [hG']; exact Bool.xor_false _
    have e2 : (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))) =
        (fun x => G (cons true x)) :=
      funext fun x => by
        rw [hf', hG']
        cases f (cons false x) <;> cases G (cons true x) <;> rfl
    have e3 : (fun x => f (cons true x) ^^ f (cons false x)) = (fun _ => false) :=
      funext fun x => by rw [hf']; exact Bool.xor_self _
    have e4 : (fun x => G (cons false x)) = (fun _ => false) := funext fun x => hG' x
    have e5 : (fun x => G (cons true x) ^^ G (cons false x)) = (fun x => G (cons true x)) :=
      funext fun x => by rw [hG']; exact Bool.xor_false _
    rw [e1, e2, e3, e4, e5, cnt_false]
    omega
  | n + 1, v + 1, f, G, hf, hG => by
    have i1 : Ignores (fun x => f (cons true x) ^^ f (cons false x)) v := fun x y h => by
      show (f (cons true x) ^^ f (cons false x)) = (f (cons true y) ^^ f (cons false y))
      rw [show f (cons true x) = f (cons true y) from ignores_cons hf true x y h,
        show f (cons false x) = f (cons false y) from ignores_cons hf false x y h]
    have g0 : VanishesAt (fun x => G (cons false x)) v := fun x hx => hG _ hx
    have g1 : VanishesAt (fun x => G (cons true x) ^^ G (cons false x)) v := fun x hx => by
      show (G _ ^^ G _) = false
      rw [hG (cons true x) hx, hG (cons false x) hx]
      rfl
    have e : (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))) =
        fun x => (f (cons true x) ^^ f (cons false x)) ^^ (G (cons true x) ^^ G (cons false x)) :=
      funext fun x => by
        cases f (cons true x) <;> cases f (cons false x) <;>
          cases G (cons true x) <;> cases G (cons false x) <;> rfl
    show cnt n (fun x => f (cons false x) ^^ G (cons false x)) +
        cnt n (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))) =
      (cnt n (fun x => f (cons false x)) + cnt n (fun x => f (cons true x) ^^ f (cons false x))) +
      (cnt n (fun x => G (cons false x)) + cnt n (fun x => G (cons true x) ^^ G (cons false x)))
    rw [e, cnt_add n v (fun x => f (cons false x)) (fun x => G (cons false x)) (ignores_cons hf false) g0,
      cnt_add n v _ _ i1 g1]
    omega

/-! ## Cones -/

theorem cone_local : ∀ (t j : Nat) (x y : Nat → Bool),
    (∀ i, j ≤ i → i ≤ j + 2*t → x i = y i) → cone x t j = cone y t j
  | 0, j, x, y, h => h j (Nat.le_refl j) (by omega)
  | t + 1, j, x, y, h => by
    show localRule _ _ _ = localRule _ _ _
    rw [cone_local t j x y (fun i h1 h2 => h i h1 (by omega)),
      cone_local t (j+1) x y (fun i h1 h2 => h i (by omega) (by omega)),
      cone_local t (j+2) x y (fun i h1 h2 => h i (by omega) (by omega))]

theorem cone_tail : ∀ (t j : Nat) (x : Nat → Bool), cone x t (j+1) = cone (tail x) t j
  | 0, _, _ => rfl
  | t + 1, j, x => by
    show localRule (cone x t (j+1)) (cone x t (j+1+1)) (cone x t (j+1+2)) =
      localRule (cone (tail x) t j) (cone (tail x) t (j+1)) (cone (tail x) t (j+2))
    exact congr (congr (congrArg localRule (cone_tail t j x)) (cone_tail t (j+1) x)) (cone_tail t (j+2) x)

theorem cone_step : ∀ (t j : Nat) (x : Nat → Bool), cone x (t+1) j = cone (stepRow x) t j
  | 0, _, _ => rfl
  | t + 1, j, x => by
    show localRule (cone x (t+1) j) (cone x (t+1) (j+1)) (cone x (t+1) (j+2)) =
      localRule (cone (stepRow x) t j) (cone (stepRow x) t (j+1)) (cone (stepRow x) t (j+2))
    exact congr (congr (congrArg localRule (cone_step t j x)) (cone_step t (j+1) x)) (cone_step t (j+2) x)

/-! ## The comparison two steps later -/

/-- The cell one site right and two steps later, XOR the cell now. -/
def delta (t : Nat) (x : Nat → Bool) : Bool := cone x (t+2) 0 ^^ cone x t 1

theorem delta_step (t : Nat) (x : Nat → Bool) : delta (t+1) x = delta t (stepRow x) := by
  show (cone x (t+2+1) 0 ^^ cone x (t+1) 1) = _
  rw [cone_step (t+2) 0 x, cone_step t 1 x]
  rfl

/-- `S n y`: `n+1` pairs `10` starting at sites `1, 4, …, 3n+1`, and the bits at
`3n` and `3n+3`, either side of the last pair, differ. -/
def S : Nat → (Nat → Bool) → Bool
  | 0, y => y 1 && (!y 2 && (y 0 ^^ y 3))
  | n + 1, y => y 1 && (!y 2 && S n (fun k => y (k + 3)))

/-- `P_{m+2}(-m-1)` of the note, in cone coordinates at time `2m+1`. -/
def Podd (m : Nat) (x : Nat → Bool) : Bool := S (m+1) (fun k => x (m + k))

/-- `Q_{m+2}(-m)` of the note, in cone coordinates at time `2m+2`. -/
def Qeven (m : Nat) (x : Nat → Bool) : Bool := !x (m+1) && S (m+1) (fun k => x (m + 2 + k))

theorem S_congr (n : Nat) {y z : Nat → Bool} (h : ∀ k, y k = z k) : S n y = S n z := by
  rw [funext h]

private theorem step_base (a1 a2 a3 a4 a5 a6 a7 a8 : Bool) :
    (localRule a1 a2 a3 && (!localRule a2 a3 a4 &&
      (localRule a4 a5 a6 && (!localRule a5 a6 a7 && (localRule a3 a4 a5 ^^ localRule a6 a7 a8))))) =
    (!a1 && (a3 && (!a4 && (a6 && (!a7 && (a5 ^^ a8)))))) := by
  revert a1 a2 a3 a4 a5 a6 a7 a8; decide

private theorem step_succ (a1 a2 a3 a4 s : Bool) :
    (localRule a1 a2 a3 && (!localRule a2 a3 a4 && (!a4 && s))) = (!a1 && (a3 && (!a4 && s))) := by
  revert a1 a2 a3 a4 s; decide

/-- One update moves a string of at least two pairs one site right and adds
a zero in front: `P_n(a)(Fx) = Q_n(a+1)(x)` of the note, for `n ≥ 2`. -/
theorem S_step : ∀ (n c : Nat) (x : Nat → Bool),
    S (n+1) (fun k => stepRow x (c + k)) = (!x (c+1) && S (n+1) (fun k => x (c + 2 + k)))
  | 0, c, x => step_base (x (c+1)) (x (c+2)) (x (c+3)) (x (c+4)) (x (c+5)) (x (c+6)) (x (c+7)) (x (c+8))
  | n + 1, c, x => by
    show (stepRow x (c+1) && (!stepRow x (c+2) && S (n+1) (fun k => stepRow x (c + (k + 3))))) =
      (!x (c+1) && (x (c+3) && (!x (c+4) && S (n+1) (fun k => x (c + 2 + (k + 3))))))
    rw [S_congr (n+1) (fun k => show stepRow x (c + (k+3)) = stepRow x ((c+3) + k) by
      rw [show c + (k+3) = (c+3) + k by omega]), S_step n (c+3) x,
      S_congr (n+1) (fun k => show x (c + 3 + 2 + k) = x (c + 2 + (k + 3)) by
        rw [show c + 3 + 2 + k = c + 2 + (k + 3) by omega])]
    exact step_succ _ _ _ _ _

private theorem q_to_p (a1 a2 a3 s : Bool) :
    (!localRule a1 a2 a3 && (!a3 && s)) = (a2 && (!a3 && s)) := by
  revert a1 a2 a3 s; decide

/-- `Q_n(a)(Fx) = P_{n+1}(a-2)(x)` of the note. -/
theorem Qeven_step (m : Nat) (x : Nat → Bool) : Qeven m (stepRow x) = Podd (m+1) x := by
  show (!stepRow x (m+1) && S (m+1) (fun k => stepRow x (m + 2 + k))) =
    (x (m+2) && (!x (m+3) && S (m+1) (fun k => x (m + 1 + (k + 3)))))
  rw [S_step]
  rw [S_congr (m+1) (fun k => show x (m + 2 + 2 + k) = x (m + 1 + (k + 3)) by
    rw [show m + 2 + 2 + k = m + 1 + (k + 3) by omega])]
  exact q_to_p _ _ _ _

theorem delta_one (x : Nat → Bool) : delta 1 x = Podd 0 x := by
  simp only [delta, cone, Podd, S, Nat.zero_add]
  generalize x 0 = a0
  generalize x 1 = a1
  generalize x 2 = a2
  generalize x 3 = a3
  generalize x 4 = a4
  generalize x 5 = a5
  generalize x 6 = a6
  revert a0 a1 a2 a3 a4 a5 a6
  decide

/-- `Δ_{2m+1} = P_{m+2}(-m-1)` and `Δ_{2m+2} = Q_{m+2}(-m)`. -/
theorem delta_forms : ∀ m : Nat,
    (∀ x, delta (2*m+1) x = Podd m x) ∧ (∀ x, delta (2*m+2) x = Qeven m x) := by
  have hq : ∀ m, (∀ x, delta (2*m+1) x = Podd m x) → ∀ x, delta (2*m+2) x = Qeven m x :=
    fun m h x => by
      rw [show 2*m+2 = (2*m+1)+1 from rfl, delta_step, h]
      exact S_step m m x
  intro m
  induction m with
  | zero => exact ⟨delta_one, hq 0 delta_one⟩
  | succ m ih =>
    have h1 : ∀ x, delta (2*(m+1)+1) x = Podd (m+1) x := fun x => by
      rw [show 2*(m+1)+1 = (2*m+2)+1 by omega, delta_step, ih.2]
      exact Qeven_step m x
    exact ⟨h1, hq (m+1) h1⟩

/-! ## Counting the pattern -/

theorem S_vanish : ∀ (n : Nat) (y : Nat → Bool), y (3*n+1) = false → S n y = false
  | 0, y, h => by
    show (y 1 && _) = false
    rw [show y 1 = false from h]
    rfl
  | n + 1, y, h => by
    show (y 1 && (!y 2 && S n (fun k => y (k + 3)))) = false
    rw [S_vanish n _ h]
    cases y 1 <;> cases y 2 <;> rfl

theorem cnt_S : ∀ n, cnt (3*n+4) (S n) = 2^(n+2)
  | 0 => by decide
  | n + 1 => by
    rw [show 3*(n+1)+4 = ((3*n+4)+1+1)+1 by omega,
      cnt_free _ (fun z => z 0 && (!z 1 && S n (fun k => z (k+2)))) (S (n+1)) (fun y => rfl),
      cnt_var _ (fun w => !w 0 && S n (fun k => w (k+1)))
        (fun z => z 0 && (!z 1 && S n (fun k => z (k+2)))) (fun z => rfl),
      cnt_negvar _ (S n) (fun w => !w 0 && S n (fun k => w (k+1))) (fun w => rfl), cnt_S n,
      show n + 1 + 2 = (n + 2) + 1 from rfl, Nat.pow_succ (n := 2) (m := n + 2), Nat.mul_comm]

theorem cnt_Podd (m : Nat) : cnt (2*(2*m+1)+5) (Podd m) = 2^(m+3) := by
  rw [show 2*(2*m+1)+5 = (3*(m+1)+4) + m by omega]
  exact (cnt_shift _ (S (m+1)) m).trans (cnt_S (m+1))

theorem cnt_Qeven (m : Nat) : cnt (2*(2*m+2)+5) (Qeven m) = 2^(m+4) := by
  have e : Qeven m = fun x => (fun z => !z 0 && S (m+1) (tail z)) (fun k => x ((m+1) + k)) :=
    funext fun x => congrArg (fun s => !x (m+1) && s) (S_congr (m+1) (fun k =>
      show x (m+2+k) = x (m+1+(k+1)) by rw [show m+2+k = m+1+(k+1) by omega]))
  rw [e, show 2*(2*m+2)+5 = ((3*(m+1)+4)+1) + (m+1) by omega,
    cnt_shift _ (fun z => !z 0 && S (m+1) (tail z)) (m+1),
    cnt_negvar _ (S (m+1)) (fun z => !z 0 && S (m+1) (tail z)) (fun w => rfl), cnt_S (m+1),
    show m + 4 = (m + 1 + 2) + 1 from rfl, Nat.pow_succ (n := 2) (m := m + 1 + 2), Nat.mul_comm]

/-! ## The counts add -/

def N (t : Nat) : Nat := cnt (2*t+1) (fun x => cone x t 0)

theorem N_rec (t : Nat) (hv : VanishesAt (delta t) (2*t+2)) :
    N (t+2) = N t + cnt (2*t+5) (delta t) := by
  have e : (fun x => cone x (t+2) 0) = fun x => cone x t 1 ^^ delta t x :=
    funext fun x => by
      show cone x (t+2) 0 = (cone x t 1 ^^ (cone x (t+2) 0 ^^ cone x t 1))
      cases cone x (t+2) 0 <;> cases cone x t 1 <;> rfl
  have hi : Ignores (fun x => cone x t 1) (2*t+2) := fun x y h =>
    cone_local t 1 x y (fun i _ h2 => h i (by omega))
  show cnt (2*(t+2)+1) _ = cnt (2*t+1) _ + _
  rw [show 2*(t+2)+1 = 2*t+5 by omega, e, cnt_add (2*t+5) (2*t+2) _ _ hi hv]
  congr 1
  rw [show 2*t+5 = (2*t+4)+1 from rfl,
    cnt_free (2*t+4) (fun x => cone x t 0) _ (fun x => cone_tail t 0 x),
    show 2*t+4 = (2*t+1)+3 from rfl,
    cnt_ext (2*t+1) 3 _ (fun x y h => cone_local t 0 x y (fun i _ h2 => h i (by omega)))]

theorem N_odd_rec (m : Nat) : N (2*m+3) = N (2*m+1) + 2^(m+3) := by
  have hd : delta (2*m+1) = Podd m := funext ((delta_forms m).1)
  have hv : VanishesAt (delta (2*m+1)) (2*(2*m+1)+2) := fun x hx => by
    rw [hd]
    exact S_vanish (m+1) _ (by rw [show m + (3*(m+1)+1) = 2*(2*m+1)+2 by omega]; exact hx)
  rw [show 2*m+3 = (2*m+1)+2 from rfl, N_rec (2*m+1) hv, hd, cnt_Podd]

theorem N_even_rec (m : Nat) : N (2*m+4) = N (2*m+2) + 2^(m+4) := by
  have hd : delta (2*m+2) = Qeven m := funext ((delta_forms m).2)
  have hv : VanishesAt (delta (2*m+2)) (2*(2*m+2)+2) := fun x hx => by
    rw [hd]
    show (!x (m+1) && S (m+1) (fun k => x (m + 2 + k))) = false
    rw [S_vanish (m+1) _ (by rw [show m + 2 + (3*(m+1)+1) = 2*(2*m+2)+2 by omega]; exact hx)]
    cases x (m+1) <;> rfl
  rw [show 2*m+4 = (2*m+2)+2 from rfl, N_rec (2*m+2) hv, hd, cnt_Qeven]

theorem counts_odd : ∀ m, N (2*m+1) + 4 = 2^(m+3)
  | 0 => by
    show cnt 3 (fun x => cone x 1 0) + 4 = 8
    rw [N1]
  | m + 1 => by
    rw [show 2*(m+1)+1 = 2*m+3 by omega, N_odd_rec, Nat.add_right_comm, counts_odd m,
      show m + 1 + 3 = (m + 3) + 1 from rfl, Nat.pow_succ (n := 2) (m := m + 3)]
    omega

theorem counts_even : ∀ m, N (2*m+2) + 7 = 2^(m+4)
  | 0 => by
    show cnt 5 (fun x => cone x 2 0) + 7 = 16
    rw [N2]
  | m + 1 => by
    rw [show 2*(m+1)+2 = 2*m+4 by omega, N_even_rec, Nat.add_right_comm, counts_even m,
      show m + 1 + 4 = (m + 4) + 1 from rfl, Nat.pow_succ (n := 2) (m := m + 4)]
    omega

/-- **Main theorem.** The centre cell of Rule 27 after `t` steps on independent
bits has `2^(m+3) - 7` ANF terms at `t = 2m` and `2^(m+3) - 4` at `t = 2m+1`. -/
theorem rule27_counts (m : Nat) :
    N (2*m) = 2^(m+3) - 7 ∧ N (2*m+1) = 2^(m+3) - 4 := by
  constructor
  · cases m with
    | zero => exact N0
    | succ m =>
      have h := counts_even m
      rw [show 2*(m+1) = 2*m+2 by omega, show m + 1 + 3 = m + 4 from rfl]
      omega
  · have h := counts_odd m
    omega

/-! ## Degree

`dg n f` is one more than the ANF degree of `f` in variables `0, …, n-1`, and
`0` for the zero function (same Möbius recursion, with `max` in place of `+`). -/

def bump (d : Nat) : Nat := if d = 0 then 0 else d + 1

def dg : Nat → ((Nat → Bool) → Bool) → Nat
  | 0, f => if f (fun _ => false) then 1 else 0
  | n + 1, f => max (dg n (fun x => f (cons false x)))
                    (bump (dg n (fun x => f (cons true x) ^^ f (cons false x))))

theorem dg_false : ∀ n, dg n (fun _ => false) = 0
  | 0 => rfl
  | n + 1 => by
    show max (dg n (fun _ => false)) (bump (dg n (fun _ => false))) = 0
    rw [dg_false n]
    rfl

theorem le_bump (d : Nat) : d ≤ bump d := by unfold bump; split <;> omega

theorem bump_max (a b : Nat) : bump (max a b) = max (bump a) (bump b) := by
  unfold bump; split <;> split <;> split <;> omega

theorem dg_free (n : Nat) (f g : (Nat → Bool) → Bool) (h : ∀ x, g x = f (tail x)) :
    dg (n+1) g = dg n f := by
  have h0 : (fun x => g (cons false x)) = f := funext fun x => h _
  have h1 : (fun x => g (cons true x) ^^ g (cons false x)) = fun _ => false :=
    funext fun x => by
      rw [h (cons true x), h (cons false x)]
      exact Bool.xor_self _
  show max (dg n (fun x => g (cons false x))) (bump (dg n (fun x => g (cons true x) ^^ g (cons false x)))) = _
  rw [h0, h1, dg_false]
  show max (dg n f) 0 = dg n f
  omega

theorem dg_var (n : Nat) (f g : (Nat → Bool) → Bool) (h : ∀ x, g x = (x 0 && f (tail x))) :
    dg (n+1) g = bump (dg n f) := by
  have h0 : (fun x => g (cons false x)) = fun _ => false := funext fun x => h _
  have h1 : (fun x => g (cons true x) ^^ g (cons false x)) = f :=
    funext fun x => by
      rw [h (cons true x), h (cons false x)]
      show ((true && f x) ^^ (false && f x)) = f x
      cases f x <;> rfl
  show max (dg n (fun x => g (cons false x))) (bump (dg n (fun x => g (cons true x) ^^ g (cons false x)))) = _
  rw [h0, h1, dg_false]
  omega

theorem dg_negvar (n : Nat) (f g : (Nat → Bool) → Bool) (h : ∀ x, g x = (!x 0 && f (tail x))) :
    dg (n+1) g = bump (dg n f) := by
  have h0 : (fun x => g (cons false x)) = f := funext fun x => h _
  have h1 : (fun x => g (cons true x) ^^ g (cons false x)) = f :=
    funext fun x => by
      rw [h (cons true x), h (cons false x)]
      show ((false && f x) ^^ (true && f x)) = f x
      cases f x <;> rfl
  show max (dg n (fun x => g (cons false x))) (bump (dg n (fun x => g (cons true x) ^^ g (cons false x)))) = _
  rw [h0, h1]
  have := le_bump (dg n f)
  omega

theorem dg_shift (n : Nat) (f : (Nat → Bool) → Bool) :
    ∀ m, dg (n+m) (fun x => f (fun k => x (m + k))) = dg n f
  | 0 => by
    have : (fun x : Nat → Bool => f (fun k => x (0 + k))) = f :=
      funext fun x => congrArg f (funext fun k => by rw [Nat.zero_add])
    rw [this]
    rfl
  | m + 1 => by
    show dg ((n+m)+1) _ = _
    rw [dg_free (n+m) (fun y => f (fun k => y (m + k)))]
    · exact dg_shift n f m
    · intro x
      show f _ = f _
      congr 1
      funext k
      show x (m + 1 + k) = x (m + k + 1)
      rw [Nat.add_right_comm]

theorem dg_const : ∀ (k : Nat) (f : (Nat → Bool) → Bool),
    (∀ x, f x = f (fun _ => false)) → dg k f = dg 0 f
  | 0, _, _ => rfl
  | k + 1, f, hf => by
    have h1 : (fun x => f (cons true x) ^^ f (cons false x)) = fun _ => false :=
      funext fun x => by rw [hf (cons true x), hf (cons false x)]; exact Bool.xor_self _
    show max (dg k (fun x => f (cons false x))) (bump (dg k (fun x => f (cons true x) ^^ f (cons false x)))) = _
    rw [h1, dg_false]
    rw [dg_const k (fun x => f (cons false x)) (fun x => by
      show f _ = f _
      rw [hf (cons false x), hf (cons false (fun _ => false))])]
    show max (if f (cons false (fun _ => false)) then 1 else 0) 0 = (if f (fun _ => false) then 1 else 0)
    rw [hf (cons false (fun _ => false))]
    cases f (fun _ => false) <;> rfl

theorem dg_ext : ∀ (n k : Nat) (f : (Nat → Bool) → Bool),
    (∀ x y : Nat → Bool, (∀ i, i < n → x i = y i) → f x = f y) → dg (n+k) f = dg n f
  | 0, k, f, hf => by
    rw [Nat.zero_add]
    exact dg_const k f (fun x => hf _ _ (fun i hi => absurd hi (Nat.not_lt_zero i)))
  | n + 1, k, f, hf => by
    rw [show n + 1 + k = (n + k) + 1 by omega]
    have r : ∀ b, ∀ x y : Nat → Bool, (∀ i, i < n → x i = y i) →
        f (cons b x) = f (cons b y) := fun b x y h =>
      hf _ _ (fun i hi => by
        cases i with
        | zero => rfl
        | succ i => exact h i (by omega))
    show max (dg (n+k) (fun x => f (cons false x))) (bump (dg (n+k) (fun x => f (cons true x) ^^ f (cons false x)))) =
      max (dg n (fun x => f (cons false x))) (bump (dg n (fun x => f (cons true x) ^^ f (cons false x))))
    rw [dg_ext n k _ (r false), dg_ext n k (fun x => f (cons true x) ^^ f (cons false x))
      (fun x y h => by show (f _ ^^ f _) = (f _ ^^ f _); rw [r true x y h, r false x y h])]

/-- Disjoint supports: the degree of the sum is the larger degree. -/
theorem dg_add : ∀ (n v : Nat) (f G : (Nat → Bool) → Bool), Ignores f v → VanishesAt G v →
    dg n (fun x => f x ^^ G x) = max (dg n f) (dg n G)
  | 0, v, f, G, _, hG => by
    have h : G (fun _ => false) = false := hG _ rfl
    show (if (f (fun _ => false) ^^ G (fun _ => false)) then 1 else 0) =
      max (if f (fun _ => false) then 1 else 0) (if G (fun _ => false) then 1 else 0)
    rw [h]
    cases f (fun _ => false) <;> rfl
  | n + 1, 0, f, G, hf, hG => by
    have hf' : ∀ x, f (cons true x) = f (cons false x) := fun x =>
      hf _ _ (fun i hi => by
        cases i with
        | zero => exact absurd rfl hi
        | succ i => rfl)
    have hG' : ∀ x, G (cons false x) = false := fun x => hG _ rfl
    show max (dg n (fun x => f (cons false x) ^^ G (cons false x)))
        (bump (dg n (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))))) =
      max (max (dg n (fun x => f (cons false x))) (bump (dg n (fun x => f (cons true x) ^^ f (cons false x)))))
        (max (dg n (fun x => G (cons false x))) (bump (dg n (fun x => G (cons true x) ^^ G (cons false x)))))
    have e1 : (fun x => f (cons false x) ^^ G (cons false x)) = (fun x => f (cons false x)) :=
      funext fun x => by rw [hG']; exact Bool.xor_false _
    have e2 : (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))) =
        (fun x => G (cons true x)) :=
      funext fun x => by
        rw [hf', hG']
        cases f (cons false x) <;> cases G (cons true x) <;> rfl
    have e3 : (fun x => f (cons true x) ^^ f (cons false x)) = (fun _ => false) :=
      funext fun x => by rw [hf']; exact Bool.xor_self _
    have e4 : (fun x => G (cons false x)) = (fun _ => false) := funext fun x => hG' x
    have e5 : (fun x => G (cons true x) ^^ G (cons false x)) = (fun x => G (cons true x)) :=
      funext fun x => by rw [hG']; exact Bool.xor_false _
    rw [e1, e2, e3, e4, e5, dg_false]
    show _ = max (max _ 0) (max 0 _)
    omega
  | n + 1, v + 1, f, G, hf, hG => by
    have i1 : Ignores (fun x => f (cons true x) ^^ f (cons false x)) v := fun x y h => by
      show (f (cons true x) ^^ f (cons false x)) = (f (cons true y) ^^ f (cons false y))
      rw [show f (cons true x) = f (cons true y) from ignores_cons hf true x y h,
        show f (cons false x) = f (cons false y) from ignores_cons hf false x y h]
    have g0 : VanishesAt (fun x => G (cons false x)) v := fun x hx => hG _ hx
    have g1 : VanishesAt (fun x => G (cons true x) ^^ G (cons false x)) v := fun x hx => by
      show (G _ ^^ G _) = false
      rw [hG (cons true x) hx, hG (cons false x) hx]
      rfl
    have e : (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))) =
        fun x => (f (cons true x) ^^ f (cons false x)) ^^ (G (cons true x) ^^ G (cons false x)) :=
      funext fun x => by
        cases f (cons true x) <;> cases f (cons false x) <;>
          cases G (cons true x) <;> cases G (cons false x) <;> rfl
    show max (dg n (fun x => f (cons false x) ^^ G (cons false x)))
        (bump (dg n (fun x => (f (cons true x) ^^ G (cons true x)) ^^ (f (cons false x) ^^ G (cons false x))))) =
      max (max (dg n (fun x => f (cons false x))) (bump (dg n (fun x => f (cons true x) ^^ f (cons false x)))))
        (max (dg n (fun x => G (cons false x))) (bump (dg n (fun x => G (cons true x) ^^ G (cons false x)))))
    rw [e, dg_add n v (fun x => f (cons false x)) (fun x => G (cons false x)) (ignores_cons hf false) g0,
      dg_add n v _ _ i1 g1, bump_max]
    omega

theorem dg_S : ∀ n, dg (3*n+4) (S n) = 2*n+4
  | 0 => by decide
  | n + 1 => by
    rw [show 3*(n+1)+4 = ((3*n+4)+1+1)+1 by omega,
      dg_free _ (fun z => z 0 && (!z 1 && S n (fun k => z (k+2)))) (S (n+1)) (fun y => rfl),
      dg_var _ (fun w => !w 0 && S n (fun k => w (k+1)))
        (fun z => z 0 && (!z 1 && S n (fun k => z (k+2)))) (fun z => rfl),
      dg_negvar _ (S n) (fun w => !w 0 && S n (fun k => w (k+1))) (fun w => rfl), dg_S n]
    unfold bump
    split <;> split <;> omega

theorem dg_Podd (m : Nat) : dg (2*(2*m+1)+5) (Podd m) = 2*m+6 := by
  rw [show 2*(2*m+1)+5 = (3*(m+1)+4) + m by omega]
  exact (dg_shift _ (S (m+1)) m).trans (dg_S (m+1))

theorem dg_Qeven (m : Nat) : dg (2*(2*m+2)+5) (Qeven m) = 2*m+7 := by
  have e : Qeven m = fun x => (fun z => !z 0 && S (m+1) (tail z)) (fun k => x ((m+1) + k)) :=
    funext fun x => congrArg (fun s => !x (m+1) && s) (S_congr (m+1) (fun k =>
      show x (m+2+k) = x (m+1+(k+1)) by rw [show m+2+k = m+1+(k+1) by omega]))
  rw [e, show 2*(2*m+2)+5 = ((3*(m+1)+4)+1) + (m+1) by omega,
    dg_shift _ (fun z => !z 0 && S (m+1) (tail z)) (m+1),
    dg_negvar _ (S (m+1)) (fun z => !z 0 && S (m+1) (tail z)) (fun w => rfl), dg_S (m+1)]
  unfold bump
  split <;> omega

/-- One more than the degree of the centre cell at time `t`. -/
def D (t : Nat) : Nat := dg (2*t+1) (fun x => cone x t 0)

theorem D2 : dg 5 (fun x => cone x 2 0) = 5 := by decide
theorem D3 : dg 7 (fun x => cone x 3 0) = 6 := by decide

theorem D_rec (t : Nat) (hv : VanishesAt (delta t) (2*t+2)) :
    D (t+2) = max (D t) (dg (2*t+5) (delta t)) := by
  have e : (fun x => cone x (t+2) 0) = fun x => cone x t 1 ^^ delta t x :=
    funext fun x => by
      show cone x (t+2) 0 = (cone x t 1 ^^ (cone x (t+2) 0 ^^ cone x t 1))
      cases cone x (t+2) 0 <;> cases cone x t 1 <;> rfl
  have hi : Ignores (fun x => cone x t 1) (2*t+2) := fun x y h =>
    cone_local t 1 x y (fun i _ h2 => h i (by omega))
  show dg (2*(t+2)+1) _ = max (dg (2*t+1) _) _
  rw [show 2*(t+2)+1 = 2*t+5 by omega, e, dg_add (2*t+5) (2*t+2) _ _ hi hv]
  congr 1
  rw [show 2*t+5 = (2*t+4)+1 from rfl,
    dg_free (2*t+4) (fun x => cone x t 0) _ (fun x => cone_tail t 0 x),
    show 2*t+4 = (2*t+1)+3 from rfl,
    dg_ext (2*t+1) 3 _ (fun x y h => cone_local t 0 x y (fun i _ h2 => h i (by omega)))]

theorem vanish_odd (m : Nat) : VanishesAt (delta (2*m+1)) (2*(2*m+1)+2) := fun x hx => by
  rw [(delta_forms m).1 x]
  exact S_vanish (m+1) _ (by rw [show m + (3*(m+1)+1) = 2*(2*m+1)+2 by omega]; exact hx)

theorem vanish_even (m : Nat) : VanishesAt (delta (2*m+2)) (2*(2*m+2)+2) := fun x hx => by
  rw [(delta_forms m).2 x]
  show (!x (m+1) && S (m+1) (fun k => x (m + 2 + k))) = false
  rw [S_vanish (m+1) _ (by rw [show m + 2 + (3*(m+1)+1) = 2*(2*m+2)+2 by omega]; exact hx)]
  cases x (m+1) <;> rfl

/-- `D t = t + 3`, that is, ANF degree `t + 2`, for every `t ≥ 2`. -/
theorem degree_eq : ∀ m, D (2*m+2) = 2*m+5 ∧ D (2*m+3) = 2*m+6
  | 0 => ⟨D2, D3⟩
  | m + 1 => by
    obtain ⟨h0, h1⟩ := degree_eq m
    have hd0 : delta (2*m+2) = Qeven m := funext ((delta_forms m).2)
    have hd1 : delta (2*m+3) = Podd (m+1) := funext ((delta_forms (m+1)).1)
    constructor
    · rw [show 2*(m+1)+2 = (2*m+2)+2 from rfl, D_rec (2*m+2) (vanish_even m), h0, hd0, dg_Qeven]
      omega
    · rw [show 2*(m+1)+3 = (2*m+3)+2 from rfl, D_rec (2*m+3) (vanish_odd (m+1)), h1, hd1,
        show 2*(2*m+3)+5 = 2*(2*(m+1)+1)+5 by omega, dg_Podd]
      omega

/-- **Degree theorem.** For `t ≥ 2` the centre cell has ANF degree `t + 2`
(`dg` stores degree + 1). -/
theorem rule27_degree (t : Nat) (ht : 2 ≤ t) : D t = t + 3 := by
  obtain ⟨m, rfl | rfl⟩ : ∃ m, t = 2*m+2 ∨ t = 2*m+3 :=
    ⟨(t-2)/2, by omega⟩
  · exact (degree_eq m).1
  · exact (degree_eq m).2

end Rule27Count

#print axioms Rule27Count.rule27_counts
#print axioms Rule27Count.rule27_degree
