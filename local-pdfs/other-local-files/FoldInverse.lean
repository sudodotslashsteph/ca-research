import GilbreathCore

namespace Gilbreath.FoldInverse

/-- All naturals between the endpoints with the parity of the left endpoint. -/
def stepInterval (l u x : Nat) : Prop := l ≤ x ∧ x ≤ u ∧ x % 2 = l % 2

/-- A general inverse consists of a translated arm and a reflected arm
clipped at zero. Both have parity a+l. The reflected arm is empty if a<l. -/
theorem inverse_arms (l u a x : Nat) :
    stepInterval l u (gap x a) ↔
      x % 2 = (a + l) % 2 ∧
        ((a + l ≤ x ∧ x ≤ a + u) ∨ (x + l ≤ a ∧ a ≤ x + u)) := by
  unfold stepInterval gap
  omega

/-- For the two lowest possible left endpoints the arms meet on the parity lattice. -/
theorem inverse_low_interval (l u a x : Nat) (low : l ≤ 1)
    (parity : u % 2 = l % 2) :
    stepInterval l u (gap x a) ↔
    stepInterval (max (a-u) ((a+l)%2)) (a+u) x := by
  rw [inverse_arms]
  unfold stepInterval
  omega

/-- A list is read in forward folding order; its inverse is computed
from the final hinge back toward the first. -/
def admitted : List Nat → Prop
  | [] => True
  | a :: rest => a ≤ 2 + rest.sum ∧ admitted rest

def saturated (hinges : List Nat) : Prop := ∀ x,
  hinges.foldl gap x = 1 ↔ x ≤ 1 + hinges.sum ∧ x % 2 = (1 + hinges.sum) % 2

private theorem height_bound (hinges : List Nat) (x : Nat) :
    x ≤ hinges.foldl gap x + hinges.sum := by
  induction hinges generalizing x with
  | nil => simp
  | cons a rest ih =>
    have sub := ih (gap x a)
    simp only [List.foldl_cons, List.sum_cons]
    unfold gap at sub ⊢
    omega

/-- The preimage of 1 fills the entire admissible parity interval exactly
when no hinge exceeds the remaining sum plus two. -/
theorem saturation_iff (hinges : List Nat) : saturated hinges ↔ admitted hinges := by
  induction hinges with
  | nil =>
    constructor
    · intro _; trivial
    · intro _ x
      simp only [List.foldl_nil, List.sum_nil]
      omega
  | cons a rest ih =>
    let U := 1 + rest.sum
    constructor
    · intro whole
      constructor
      · let x := (a+U) % 2
        have low : x ≤ 1 := Nat.le_of_lt_succ (Nat.mod_lt _ (by decide : 0 < 2))
        have accepted : rest.foldl gap (gap x a) = 1 := by
          apply (whole x).mpr
          change x ≤ 1 + (a + rest.sum) ∧ x % 2 = (1 + (a + rest.sum)) % 2
          dsimp [x,U]
          omega
        have bound := height_bound rest (gap x a)
        rw [accepted] at bound
        unfold gap at bound
        omega
      · apply ih.mp
        intro y
        have lifted := whole (a + y)
        simp only [List.foldl_cons, List.sum_cons] at lifted
        have id : gap (a + y) a = y := by unfold gap; omega
        rw [id] at lifted
        constructor
        · intro hit
          have := lifted.mp hit
          omega
        · intro possible
          apply lifted.mpr
          omega
    · rintro ⟨bound, tail⟩ x
      have sub := (ih.mpr tail) (gap x a)
      change rest.foldl gap (gap x a) = 1 ↔ _
      rw [sub]
      simp only [List.sum_cons]
      unfold gap
      omega

/-- Stronger forward-order criterion for retaining the whole binary profile. -/
def complete : List Nat → Prop
  | [] => True
  | a :: rest => a ≤ 1 + rest.sum ∧ complete rest

/-- Fold result on a complete list of total sum S. -/
def profile (S x : Nat) : Nat :=
  if x ≤ S + 1 then (x + S) % 2 else x - S

private theorem append_input (a S y : Nat) :
    profile (a + S) (a + y) = profile S y := by
  unfold profile
  split <;> split <;> omega

private theorem close_step (a S x : Nat) (bound : a ≤ 1 + S) :
    profile S (gap x a) = profile (a + S) x := by
  unfold profile gap
  split <;> split <;> omega

/-- The full response is binary below the sum-plus-one cutoff and linear above
it if and only if every hinge is bounded by the sum of its successors plus one. -/
theorem full_profile_iff (hinges : List Nat) :
    (∀ x, hinges.foldl gap x = profile hinges.sum x) ↔ complete hinges := by
  induction hinges with
  | nil =>
    constructor
    · intro _; trivial
    · intro _ x
      simp only [List.foldl_nil, List.sum_nil, profile]
      split <;> omega
  | cons a rest ih =>
    constructor
    · intro whole
      constructor
      · have small := whole 0
        simp only [List.foldl_cons, List.sum_cons, gap, Nat.zero_sub, Nat.sub_zero,
          Nat.zero_add] at small
        have bound := height_bound rest a
        rw [small] at bound
        simp [profile] at bound
        omega
      · apply ih.mp
        intro y
        have lifted := whole (a + y)
        have first : gap (a + y) a = y := by unfold gap; omega
        simpa only [List.foldl_cons, List.sum_cons, first, append_input] using lifted
    · rintro ⟨bound, tail⟩ x
      change rest.foldl gap (gap x a) = profile (a + rest.sum) x
      rw [ih.mpr tail, close_step a rest.sum x bound]

private theorem tail_sum_le (pre tail : List Nat) : tail.sum ≤ (pre ++ tail).sum := by
  induction pre with
  | nil => exact Nat.le_refl _
  | cons v vs ih =>
    change tail.sum ≤ v + (vs ++ tail).sum
    omega

theorem complete_binary {tail : List Nat} (binary : ∀ v ∈ tail, v ≤ 1) : complete tail := by
  induction tail with
  | nil => trivial
  | cons v vs ih =>
    have head := binary v (by simp)
    exact ⟨by omega, ih (fun w hw => binary w (by simp [hw]))⟩

/-- A complete suffix can absorb a preceding list of hinges individually
bounded by one plus the sum of that suffix. -/
theorem complete_append {pre tail : List Nat} {H : Nat}
    (cap : ∀ v ∈ pre, v ≤ H) (paid : H ≤ tail.sum + 1) (good : complete tail) :
    complete (pre ++ tail) := by
  induction pre with
  | nil => exact good
  | cons v vs ih =>
    have head := cap v (by simp)
    constructor
    · have count := tail_sum_le vs tail
      change v ≤ 1 + (vs ++ tail).sum
      omega
    · exact ih (fun w hw => cap w (by simp [hw]))

/-- A binary suffix supplies a complete suffix without any extra check. -/
theorem complete_of_binary_tail {pre tail : List Nat} {H : Nat}
    (cap : ∀ v ∈ pre, v ≤ H) (binary : ∀ v ∈ tail, v ≤ 1) (paid : H ≤ tail.sum + 1) :
    complete (pre ++ tail) :=
  complete_append cap paid (complete_binary binary)

theorem profile_of_binary_tail {pre tail : List Nat} {H : Nat}
    (cap : ∀ v ∈ pre, v ≤ H) (binary : ∀ v ∈ tail, v ≤ 1) (paid : H ≤ tail.sum + 1)
    (x : Nat) : (pre ++ tail).foldl gap x = profile (pre ++ tail).sum x :=
  (full_profile_iff _).mpr (complete_of_binary_tail cap binary paid) x

end Gilbreath.FoldInverse
