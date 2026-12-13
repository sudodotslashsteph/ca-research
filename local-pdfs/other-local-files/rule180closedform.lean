/-
  Rule180ClosedForm.lean
  Zero-dependency Lean 4 formalization of the exact general-t closed form
  for Elementary Cellular Automaton Rule 180 (and its complement Rule 210 / Keccak's chi):

      u_i^(t) = x_{i - t} ⊕ ⨁_{s=1..t} (C(t, s) mod 2) · (∏_{j=0..s-1} x_{i - t + 1 + 2j}) · ¬x_{i - t + 2s}

  Pure Lean 4 (Init only, no Mathlib required). Paste into https://live.lean-lang.org/
  or run `lean Rule180ClosedForm.lean`.
  Steph Prime & Gemini, December 2026. MIT licence.
-/

namespace Rule180

/-- Binomial coefficient C(t, s) mod 2, defined directly by Pascal's recurrence. -/
def binomMod2 : Nat → Nat → Bool
  | 0, 0         => true
  | 0, _ + 1     => false
  | _ + 1, 0     => true
  | t + 1, s + 1 => xor (binomMod2 t s) (binomMod2 t (s + 1))

/-- One step of Elementary Cellular Automaton Rule 180: f(p, q, r) = p ⊕ (q ∧ ¬r). -/
def step180 (u : Int → Bool) (i : Int) : Bool :=
  xor (u (i - 1)) (u i && !(u (i + 1)))

/-- t steps of Rule 180 starting from initial configuration x : Int → Bool. -/
def evolve180 : Nat → (Int → Bool) → (Int → Bool)
  | 0, x     => x
  | t + 1, x => step180 (evolve180 t x)

/-- Alternating product A_s(start) = ∏_{j=0..s-1} x(start + 2j). -/
def altProd (x : Int → Bool) (start : Int) : Nat → Bool
  | 0     => true
  | s + 1 => altProd x start s && x (start + 2 * (s : Int))

/-- Single nonlinear summand T(i, t, s) = A_s(i - t + 1) ∧ ¬x(i - t + 2s). -/
def termS (x : Int → Bool) (i : Int) (t s : Nat) : Bool :=
  altProd x (i - (t : Int) + 1) s && !(x (i - (t : Int) + 2 * (s : Int)))

/-- XOR of the nonlinear terms for s = 1 .. n. -/
def nonlinSum (x : Int → Bool) (i : Int) (t : Nat) : Nat → Bool
  | 0     => false
  | s + 1 =>
    xor (nonlinSum x i t s)
        (binomMod2 t (s + 1) && termS x i t (s + 1))

/-- Full closed-form prediction for cell i after t steps of Rule 180. -/
def closedForm180 (x : Int → Bool) (t : Nat) (i : Int) : Bool :=
  xor (x (i - (t : Int))) (nonlinSum x i t t)

/-! ### Helper lemmas on `altProd` and `Bool` -/

theorem bool_and_xor_left (a b c : Bool) :
    (xor a b && c) = xor (a && c) (b && c) := by
  cases a <;> cases b <;> cases c <;> rfl

theorem bool_and_xor_right (a b c : Bool) :
    (a && xor b c) = xor (a && b) (a && c) := by
  cases a <;> cases b <;> cases c <;> rfl

theorem not_xor_eq (a b : Bool) :
    !(xor a b) = xor (!a) b := by
  cases a <;> cases b <;> rfl

/-- If j < s, then x(start + 2j) is a factor of altProd x start s,
    so altProd x start s ∧ ¬x(start + 2j) = false. -/
theorem altProd_and_not_mem (x : Int → Bool) (start : Int) :
    ∀ (s j : Nat), j < s → (altProd x start s && !(x (start + 2 * (j : Int)))) = false
  | 0, _, h => by omega
  | s + 1, j, h => by
    unfold altProd
    by_cases hj : j = s
    · subst hj
      cases h1 : altProd x start j <;> cases h2 : x (start + 2 * (j : Int)) <;> simp
    · have hjlt : j < s := by omega
      have ih := altProd_and_not_mem x start s j hjlt
      cases h1 : altProd x start s <;> cases h2 : x (start + 2 * (j : Int)) <;>
        cases h3 : x (start + 2 * (s : Int)) <;> simp_all

/-- Prepending x(start) to altProd x (start + 2) r gives altProd x start (r + 1). -/
theorem head_and_altProd (x : Int → Bool) (start : Int) :
    ∀ r : Nat, (x start && altProd x (start + 2) r) = altProd x start (r + 1)
  | 0 => by simp [altProd]
  | r + 1 => by
    unfold altProd
    have ih := head_and_altProd x start r
    have hidx : start + 2 + 2 * (r : Int) = start + 2 * ((r + 1 : Nat) : Int) := by omega
    rw [hidx, ← Bool.and_assoc, ih]

/-! ### The core annihilation lemmas -/

/-- For s ≥ 1, termS x i t s starts with x(i - t + 1), so it annihilates ¬x(i - t + 1). -/
theorem termS_and_not_head (x : Int → Bool) (i : Int) (t s : Nat) (hs : 0 < s) :
    (termS x i t s && !(x (i - (t : Int) + 1))) = false := by
  unfold termS
  have h0 := altProd_and_not_mem x (i - (t : Int) + 1) s 0 hs
  simp only [Int.ofNat_zero, Int.mul_zero, Int.add_zero] at h0
  cases ha : altProd x (i - (t : Int) + 1) s <;>
    cases hb : x (i - (t : Int) + 2 * (s : Int)) <;>
    cases hc : x (i - (t : Int) + 1) <;> simp_all

/-- Trichotomy annihilation: for any s ≥ 1 and r ≥ 1,
    termS x i t s ∧ termS x (i + 1) t r = false. -/
theorem termS_and_termS_shift (x : Int → Bool) (i : Int) (t s r : Nat)
    (hs : 0 < s) (hr : 0 < r) :
    (termS x i t s && termS x (i + 1) t r) = false := by
  unfold termS
  by_cases hle : s ≤ r
  · -- Case 1: s ≤ r, so x(i - t + 2s) is factor (s - 1) of altProd at (i + 1 - t + 1)
    have hlt : s - 1 < r := by omega
    have hkill := altProd_and_not_mem x (i + 1 - (t : Int) + 1) r (s - 1) hlt
    have hidx : i + 1 - (t : Int) + 1 + 2 * ((s - 1 : Nat) : Int) = i - (t : Int) + 2 * (s : Int) := by
      omega
    rw [hidx] at hkill
    cases h1 : altProd x (i - (t : Int) + 1) s <;>
      cases h2 : x (i - (t : Int) + 2 * (s : Int)) <;>
      cases h3 : altProd x (i + 1 - (t : Int) + 1) r <;>
      cases h4 : x (i + 1 - (t : Int) + 2 * (r : Int)) <;> simp_all
  · -- Case 2: r < s, so x(i + 1 - t + 2r) is factor r of altProd at (i - t + 1)
    have hlt : r < s := by omega
    have hkill := altProd_and_not_mem x (i - (t : Int) + 1) s r hlt
    have hidx : i - (t : Int) + 1 + 2 * (r : Int) = i + 1 - (t : Int) + 2 * (r : Int) := by omega
    rw [hidx] at hkill
    cases h1 : altProd x (i - (t : Int) + 1) s <;>
      cases h2 : x (i - (t : Int) + 2 * (s : Int)) <;>
      cases h3 : altProd x (i + 1 - (t : Int) + 1) r <;>
      cases h4 : x (i + 1 - (t : Int) + 2 * (r : Int)) <;> simp_all

/-- Every termS x i t s (s ≥ 1) annihilates nonlinSum x (i + 1) t m. -/
theorem termS_and_nonlinSum (x : Int → Bool) (i : Int) (t s : Nat) (hs : 0 < s) :
    ∀ m : Nat, (termS x i t s && nonlinSum x (i + 1) t m) = false
  | 0 => by simp [nonlinSum]
  | m + 1 => by
    unfold nonlinSum
    rw [bool_and_xor_right, termS_and_nonlinSum x i t s hs m]
    have hkill := termS_and_termS_shift x i t s (m + 1) hs (Nat.succ_pos m)
    cases hb : binomMod2 t (m + 1) <;> cases ht : termS x i t s <;>
      cases hr : termS x (i + 1) t (m + 1) <;> simp_all

/-- The entire nonlinear sum of closedForm180 at i annihilates !(closedForm180 at i+1). -/
theorem nonlinSum_annihilates (x : Int → Bool) (i : Int) (t : Nat) :
    ∀ m : Nat, (nonlinSum x i t m && !(closedForm180 x t (i + 1))) = false
  | 0 => by simp [nonlinSum]
  | m + 1 => by
    unfold nonlinSum
    rw [bool_and_xor_left, nonlinSum_annihilates x i t m]
    unfold closedForm180
    rw [not_xor_eq]
    have h1 : i + 1 - (t : Int) = i - (t : Int) + 1 := by omega
    rw [h1]
    have hhead := termS_and_not_head x i t (m + 1) (Nat.succ_pos m)
    have hsum := termS_and_nonlinSum x i t (m + 1) (Nat.succ_pos m) t
    cases hb : binomMod2 t (m + 1) <;> cases ht : termS x i t (m + 1) <;>
      cases hx : x (i - (t : Int) + 1) <;> cases hn : nonlinSum x (i + 1) t t <;> simp_all

/-! ### Shifting and Pascal's identity -/

theorem x_and_termS_shift (x : Int → Bool) (i : Int) (t r : Nat) :
    (x (i - (t : Int)) && termS x (i + 1) t r) = termS x i (t + 1) (r + 1) := by
  unfold termS
  have h1 : i + 1 - (t : Int) + 1 = (i - ((t + 1 : Nat) : Int) + 1) + 2 := by omega
  have h2 : i - (t : Int) = i - ((t + 1 : Nat) : Int) + 1 := by omega
  have h3 : i + 1 - (t : Int) + 2 * (r : Int) = i - ((t + 1 : Nat) : Int) + 2 * ((r + 1 : Nat) : Int) := by
    omega
  rw [h1, h2, h3, ← Bool.and_assoc, head_and_altProd]

theorem termS_left_shift (x : Int → Bool) (i : Int) (t s : Nat) :
    termS x (i - 1) t s = termS x i (t + 1) s := by
  unfold termS
  have h1 : i - 1 - (t : Int) + 1 = i - ((t + 1 : Nat) : Int) + 1 := by omega
  have h2 : i - 1 - (t : Int) + 2 * (s : Int) = i - ((t + 1 : Nat) : Int) + 2 * (s : Int) := by omega
  rw [h1, h2]

theorem pascal_combine (x : Int → Bool) (i : Int) (t : Nat) :
    ∀ m : Nat,
      xor (nonlinSum x (i - 1) t m)
          (xor (termS x i (t + 1) 1) (x (i - (t : Int)) && nonlinSum x (i + 1) t m))
      = xor (nonlinSum x i (t + 1) m)
            (binomMod2 t m && termS x i (t + 1) (m + 1))
  | 0 => by
    simp [nonlinSum, binomMod2]
  | m + 1 => by
    unfold nonlinSum
    rw [bool_and_xor_right, termS_left_shift, x_and_termS_shift]
    have ih := pascal_combine x i t m
    -- Rearrange XOR (commutative & associative) and apply Pascal's identity:
    -- binomMod2 (t + 1) (m + 1) = xor (binomMod2 t m) (binomMod2 t (m + 1))
    unfold binomMod2
    cases hA : nonlinSum x (i - 1) t m <;>
      cases hB : nonlinSum x (i + 1) t m <;>
      cases hC : nonlinSum x i (t + 1) m <;>
      cases hx : x (i - (t : Int)) <;>
      cases hT1 : termS x i (t + 1) 1 <;>
      cases hTm : termS x i (t + 1) (m + 1) <;>
      cases hTm1 : termS x i (t + 1) (m + 2) <;>
      cases hb1 : binomMod2 t m <;>
      cases hb2 : binomMod2 t (m + 1) <;> simp_all

theorem binomMod2_self : ∀ t : Nat, binomMod2 t t = true
  | 0     => rfl
  | t + 1 => by
    have hgt : ∀ n k, n < k → binomMod2 n k = false := by
      intro n
      induction n with
      | zero => intro k hk; cases k with | zero => omega | succ k => rfl
      | succ n ih =>
        intro k hk
        cases k with
        | zero => omega
        | succ k =>
          unfold binomMod2
          rw [ih k (by omega), ih (k + 1) (by omega)]
          rfl
    unfold binomMod2
    rw [binomMod2_self t, hgt t (t + 1) (by omega)]
    rfl

/-! ### Main Theorem -/

/-- Exact closed form for Rule 180 at every step t ≥ 0 and every site i ∈ ℤ. -/
theorem rule180_closed_form (x : Int → Bool) :
    ∀ (t : Nat) (i : Int), evolve180 t x i = closedForm180 x t i
  | 0, i => by
    simp [evolve180, closedForm180, nonlinSum]
  | t + 1, i => by
    unfold evolve180 step180
    rw [rule180_closed_form x t (i - 1),
        rule180_closed_form x t i,
        rule180_closed_form x t (i + 1)]
    -- Drop the annihilated nonlinear part of u_i^(t)
    have hann := nonlinSum_annihilates x i t t
    conv_lhs =>
      arg 2
      unfold closedForm180
      rw [bool_and_xor_left, hann]
    -- Expand !(closedForm180 x t (i + 1))
    unfold closedForm180
    rw [not_xor_eq, bool_and_xor_right]
    have hhead : (x (i - (t : Int)) && !(x (i + 1 - (t : Int)))) = termS x i (t + 1) 1 := by
      unfold termS altProd
      have h1 : i - ((t + 1 : Nat) : Int) + 1 + 2 * (0 : Int) = i - (t : Int) := by omega
      have h2 : i - ((t + 1 : Nat) : Int) + 2 * ((1 : Nat) : Int) = i + 1 - (t : Int) := by omega
      rw [h1, h2]; simp
    rw [hhead]
    have hshift : i - 1 - (t : Int) = i - ((t + 1 : Nat) : Int) := by omega
    rw [hshift]
    have hcomb := pascal_combine x i t t
    have hself := binomMod2_self t
    have hself1 := binomMod2_self (t + 1)
    unfold nonlinSum
    rw [hself1]
    -- Combine the XOR terms using hcomb and hself
    cases hx : x (i - ((t + 1 : Nat) : Int)) <;>
      cases hL : nonlinSum x (i - 1) t t <;>
      cases hR : x (i - (t : Int)) && nonlinSum x (i + 1) t t <;>
      cases hT1 : termS x i (t + 1) 1 <;>
      cases hM : nonlinSum x i (t + 1) t <;>
      cases hTop : termS x i (t + 1) (t + 1) <;> simp_all

end Rule180
