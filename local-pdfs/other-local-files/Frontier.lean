import Std

/-! # Binary prefixes and the first excess

A binary prefix consists of consecutive heights at most one, starting at
column zero. The first excess is the first entry strictly greater than one.
All statements apply to every row of any natural-valued difference triangle.
-/

namespace GilbreathFrontier

def gap (a b : Nat) : Nat := (a - b) + (b - a)

def evolve (a : Nat → Nat) : Nat → Nat → Nat
  | 0, j => a j
  | t + 1, j => gap (evolve a t j) (evolve a t (j + 1))

def BinaryPrefix (row : Nat → Nat) (length : Nat) : Prop :=
  ∀ j, j < length → row j ≤ 1

def FirstExcess (row : Nat → Nat) (j : Nat) : Prop :=
  BinaryPrefix row j ∧ 1 < row j

/-- A cell is binary whenever its whole dependency window lies in the prefix. -/
theorem binary_inside_prefix {a : Nat → Nat} {t length : Nat}
    (binary : BinaryPrefix (evolve a t) length) (s j : Nat) (inside : j + s < length) :
    evolve a (t + s) j ≤ 1 := by
  induction s generalizing j with
  | zero => exact binary j inside
  | succ s ih =>
    have left := ih j (by omega)
    have right := ih (j + 1) (by omega)
    change gap (evolve a (t + s) j) (evolve a (t + s) (j + 1)) ≤ 1
    unfold gap
    omega

/-- A prefix of length L at time t covers wall offsets 0 through L − 1. -/
theorem binary_wall_of_prefix {a : Nat → Nat} {t length : Nat}
    (binary : BinaryPrefix (evolve a t) length) (s : Nat) (inside : s < length) :
    evolve a (t + s) 0 ≤ 1 :=
  binary_inside_prefix binary s 0 (by omega)

/-- The first excess at k+1 advances to k exactly when its edge is not (1,2).
All columns strictly to the left of k stay binary in this update. -/
theorem first_excess_moves {a : Nat → Nat} {t k : Nat}
    (first : FirstExcess (evolve a t) (k + 1)) :
    FirstExcess (evolve a (t + 1)) k ↔
      ¬ (evolve a t k = 1 ∧ evolve a t (k + 1) = 2) := by
  obtain ⟨binary, hot⟩ := first
  have left := binary k (by omega)
  have before : BinaryPrefix (evolve a (t + 1)) k := by
    intro j hj
    exact binary_inside_prefix binary 1 j (by omega)
  change (BinaryPrefix (evolve a (t + 1)) k ∧
    1 < gap (evolve a t k) (evolve a t (k + 1))) ↔ _
  rw [and_iff_right before]
  unfold gap
  omega

/-- In the exceptional (1,2) case the entire old binary prefix remains binary. -/
theorem prefix_preserved_at_one_two {a : Nat → Nat} {t k : Nat}
    (first : FirstExcess (evolve a t) (k + 1))
    (left : evolve a t k = 1) (right : evolve a t (k + 1) = 2) :
    BinaryPrefix (evolve a (t + 1)) (k + 1) := by
  intro j hj
  by_cases he : j = k
  · subst j
    simp [evolve, gap, left, right]
  · exact binary_inside_prefix first.1 1 j (by omega)

/-- Fold a height along a diagonal of binary siblings in their order.
Each sibling of height one lowers an excess by one. Once the current height
is binary, every remaining fold keeps it binary. -/
theorem binary_fold_iff (siblings : List Nat) (h : Nat)
    (binary : ∀ b ∈ siblings, b ≤ 1) :
    siblings.foldl gap h ≤ 1 ↔ h ≤ 1 + siblings.sum := by
  induction siblings generalizing h with
  | nil => simp
  | cons b rest ih =>
    have hb := binary b (by simp)
    have tailBinary : ∀ c ∈ rest, c ≤ 1 := fun c hc => binary c (by simp [hc])
    simp only [List.foldl_cons, List.sum_cons]
    rw [ih (gap h b) tailBinary]
    unfold gap
    omega

end GilbreathFrontier
