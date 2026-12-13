import Frontier

/-! # Handoff of an incoming 2

From this directory, with Lean 4.14.0:
`lean -o Frontier.olean Frontier.lean`, then `LEAN_PATH=. lean Handoff.lean`.
-/

namespace GilbreathFrontier

private theorem time_shift (a : Nat → Nat) (t j : Nat) :
    evolve (fun i => gap (a i) (a (i + 1))) t j = evolve a (t + 1) j := by
  induction t generalizing j with
  | zero => rfl
  | succ t ih => simp only [evolve, ih]

/-- When the prefix is binary and its next entry is at most two, an
excess reaches the tip exactly if that entry is two and the prefix is all zero. -/
theorem handoff_exact (a : Nat → Nat) (length : Nat)
    (binary : BinaryPrefix a length) (terminal : a length ≤ 2) :
    1 < evolve a length 0 ↔ a length = 2 ∧ ∀ i, i < length → a i = 0 := by
  induction length generalizing a with
  | zero => simp only [evolve, Nat.not_lt_zero, false_implies, implies_true, and_true]; omega
  | succ n ih =>
    let b := fun i => gap (a i) (a (i + 1))
    have nextBinary : BinaryPrefix b n := by
      intro i hi
      have left := binary i (by omega)
      have right := binary (i + 1) (by omega)
      dsimp [b, gap]
      omega
    have lastBit := binary n (by omega)
    have nextBound : b n ≤ 2 := by dsimp [b, gap]; omega
    rw [← time_shift]
    change (1 < evolve b n 0) ↔ _
    rw [ih b nextBinary nextBound]
    constructor
    · rintro ⟨last, zeros⟩
      have lastZero : a n = 0 := by dsimp [b, gap] at last; omega
      have equal (i : Nat) (hi : i ≤ n) : a 0 = a i := by
        induction i with
        | zero => rfl
        | succ i prev =>
          have e := zeros i (by omega)
          dsimp [b, gap] at e
          exact (prev (by omega)).trans (by omega)
      refine ⟨?_, fun i hi => (equal i (by omega)).symm.trans ((equal n (by omega)).trans lastZero)⟩
      dsimp [b, gap] at last
      omega
    · rintro ⟨last, zeros⟩
      constructor
      · simp [b, gap, last, zeros n (by omega)]
      · intro i hi
        simp [b, gap, zeros i (by omega), zeros (i + 1) (by omega)]

/-- A known one followed by D binary entries blocks an incoming two by
depth D+1. All later starting columns are unrestricted. -/
theorem handoff_by_wait (a : Nat → Nat) (D : Nat)
    (one : a 0 = 1) (binary : BinaryPrefix a (D + 1)) (two : a (D + 1) = 2) :
    evolve a (D + 1) 0 ≤ 1 := by
  apply Nat.le_of_not_gt
  intro hot
  obtain ⟨_, zeros⟩ := (handoff_exact a (D + 1) binary (by omega)).mp hot
  have := zeros 0 (by omega)
  omega

/-- Apply the exact test at any position of the incoming diagonal, by
inspecting only the current window from j through j+s. -/
theorem diagonal_excess_iff (a : Nat → Nat) (j s : Nat)
    (binary : ∀ i, i < s → a (j + i) ≤ 1) (terminal : a (j + s) ≤ 2) :
    1 < evolve a s j ↔ a (j + s) = 2 ∧ ∀ i, i < s → a (j + i) = 0 := by
  let b := fun i => a (j + i)
  have shift (t c : Nat) : evolve b t c = evolve a t (j + c) := by
    induction t generalizing c with
    | zero => rfl
    | succ t ih => simp only [evolve, ih, Nat.add_assoc]
  simpa only [b, shift s 0, Nat.add_zero] using handoff_exact b s binary terminal

end GilbreathFrontier
